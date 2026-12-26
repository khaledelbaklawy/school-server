import 'dart:io';

import 'package:excel/excel.dart' hide Border, TextSpan;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/models/models.dart';
import '../../engine/calculation_engine.dart';
import '../../state/auth_cubit.dart';
import '../../state/control_cubit.dart';
import '../widgets/common_widgets.dart';

class GradeEntryScreen extends StatefulWidget {
  const GradeEntryScreen({super.key});

  @override
  State<GradeEntryScreen> createState() => _GradeEntryScreenState();
}

class _GradeEntryScreenState extends State<GradeEntryScreen> {
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};
  final ScrollController _vScroll = ScrollController();

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focusNodes.values) {
      f.dispose();
    }
    _vScroll.dispose();
    super.dispose();
  }

  String _cellKey(String studentId, String subjectId) => '${studentId}__$subjectId';

  TextEditingController _getController(String studentId, String subjectId, double? score) {
    final key = _cellKey(studentId, subjectId);
    final desired = score == null ? '' : formatNum(score);
    final existing = _controllers[key];
    if (existing != null) {
      if (!(_focusNodes[key]?.hasFocus ?? false) && existing.text != desired) {
        existing.text = desired;
      }
      return existing;
    }
    final ctrl = TextEditingController(text: desired);
    _controllers[key] = ctrl;
    return ctrl;
  }

  FocusNode _getFocus(String studentId, String subjectId) {
    final key = _cellKey(studentId, subjectId);
    return _focusNodes.putIfAbsent(key, () => FocusNode());
  }

  void _commitCell({
    required BuildContext context,
    required String studentId,
    required Subject subject,
    required String rawText,
    required bool canEdit,
  }) {
    if (!canEdit) return;
    final actor = context.read<AuthCubit>().state.currentUser?.fullName ?? 'النظام';
    final cleaned = normalizeDigits(rawText.trim());
    if (cleaned.isEmpty) {
      context.read<ControlCubit>().updateMark(
            studentId: studentId,
            subjectId: subject.id,
            newScore: null,
            actorName: actor,
          );
      return;
    }
    final val = double.tryParse(cleaned);
    if (val == null) return;
    context.read<ControlCubit>().updateMark(
          studentId: studentId,
          subjectId: subject.id,
          newScore: val,
          actorName: actor,
        );
  }

  Future<void> _exportClassExcel(
    BuildContext context,
    ControlState state,
    SchoolClass cls,
    List<StudentComputedResult> rows,
    List<Subject> subjects,
  ) async {
    try {
      final excel = Excel.createExcel();
      final sheet = excel['فصل ${cls.code}'];
      excel.delete('Sheet1');
      final header = [
        TextCellValue('م'),
        TextCellValue('رقم الجلوس'),
        TextCellValue('اسم الطالب'),
        ...subjects.map((s) => TextCellValue('${s.name} (${formatNum(s.maxScore)})')),
        TextCellValue('المجموع'),
        TextCellValue('النسبة %'),
        TextCellValue('التقدير'),
        TextCellValue('الحالة'),
      ];
      sheet.appendRow(header);

      for (int i = 0; i < rows.length; i++) {
        final r = rows[i];
        sheet.appendRow([
          IntCellValue(i + 1),
          TextCellValue(r.student.seatNumber),
          TextCellValue(r.student.fullName),
          ...subjects.map((s) {
            final sr = r.subjectResults.where((x) => x.subject.id == s.id).firstOrNull;
            return sr?.score == null ? TextCellValue('') : DoubleCellValue(sr!.score!);
          }),
          DoubleCellValue(r.totalScore),
          TextCellValue('${r.percentage.toStringAsFixed(1)}%'),
          TextCellValue(r.gradeLabel),
          TextCellValue(r.status.label),
        ]);
      }

      final bytes = excel.save();
      if (bytes == null) return;
      final outPath = '${Directory.current.path}/export_class_${cls.code.replaceAll('/', '_')}.xlsx';
      await File(outPath).writeAsBytes(bytes);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم تصدير ملف Excel بنجاح: $outPath'),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تصدير Excel: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final cubit = context.read<ControlCubit>();
        final user = context.watch<AuthCubit>().state.currentUser;
        final canEdit = (user?.role.canEditGrades ?? false) && !state.isApproved;
        final cls = state.classById(state.selectedClassId) ?? state.classes.first;
        final subjects = state.subjects.where((s) => s.isEnabled).toList();
        final rows = state.computedResults
            .where((r) => r.student.classId == cls.id)
            .toList();

        // Find first invalid cell in current class for red alert banner
        ({Student student, Subject subject, double value})? firstError;
        for (final r in rows) {
          for (final sr in r.subjectResults) {
            if (sr.isOutOfRange && sr.score != null) {
              firstError = (student: r.student, subject: sr.subject, value: sr.score!);
              break;
            }
          }
          if (firstError != null) break;
        }

        final completedInClass = rows.where((r) => r.isComplete).length;
        final pct = rows.isEmpty ? 0 : ((completedInClass / rows.length) * 100).round();
        final maxTotal = subjects
            .where((s) => s.includeInTotal)
            .fold<double>(0.0, (a, b) => a + b.maxScore);
        final isDark = context.isDark;

        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'رصد الدرجات',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          '${cls.gradeLevel} • فصل ${cls.code} • ${state.isApproved ? "معتمد ومجمد (قراءة فقط)" : "إدخال مباشر بالكيبورد مع حساب فوري"}',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (state.canUndo && canEdit) ...[
                    OutlinedButton.icon(
                      onPressed: () => cubit.undoLastMark(user?.fullName ?? 'النظام'),
                      icon: const Icon(Icons.undo_rounded, size: 17),
                      label: const Text('تراجع'),
                    ),
                    const SizedBox(width: 8),
                  ],
                  OutlinedButton.icon(
                    onPressed: () => _exportClassExcel(context, state, cls, rows, subjects),
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: const Text('تصدير Excel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => cubit.navigate(AppSection.approval),
                    icon: const Icon(Icons.verified_outlined, size: 17),
                    label: const Text('اعتماد الدرجات'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Main Grid Card
              Expanded(
                child: SectionCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Toolbar inside card
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                cls.code,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'فصل ${cls.code} — ${cls.gradeLevel}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: context.textPrimary,
                                  ),
                                ),
                                Text(
                                  '${rows.length} طالبًا • ${subjects.length} مواد • رائدة الفصل: ${cls.advisorName}',
                                  style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: context.surfaceAltColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: context.borderColor),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.keyboard_outlined, size: 15, color: context.textSecondary),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Enter السطر التالي  •  Tab العمود التالي',
                                    style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            DropdownButton<String>(
                              value: cls.id,
                              underline: const SizedBox.shrink(),
                              items: state.classes
                                  .map((c) => DropdownMenuItem(value: c.id, child: Text('فصل ${c.code}')))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) cubit.selectClass(v);
                              },
                            ),
                          ],
                        ),
                      ),

                      // Out-of-range error banner matching mockup
                      if (firstError != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.dangerSoftDark : AppColors.dangerSoftLight,
                            border: Border.symmetric(
                              horizontal: BorderSide(color: AppColors.danger.withValues(alpha: 0.35)),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'درجة أكبر من العظمى: ${firstError.student.fullName} — ${firstError.subject.name} ${formatNum(firstError.value)} من ${formatNum(firstError.subject.maxScore)}. صحّحها قبل الاعتماد.',
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  final node = _getFocus(
                                    firstError!.student.id,
                                    firstError.subject.id,
                                  );
                                  node.requestFocus();
                                },
                                child: const Text(
                                  'اذهب إلى الخلية',
                                  style: TextStyle(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Scrollable grid header + rows
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: 1180,
                            child: Column(
                              children: [
                                // Header row
                                Container(
                                  color: context.surfaceAltColor,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      SizedBox(width: 38, child: _th(context, 'م', center: true)),
                                      SizedBox(width: 185, child: _th(context, 'اسم الطالب')),
                                      for (final s in subjects)
                                        SizedBox(
                                          width: 68,
                                          child: Column(
                                            children: [
                                              Text(
                                                s.shortName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: context.textPrimary,
                                                ),
                                              ),
                                              Text(
                                                '/${formatNum(s.maxScore)}',
                                                style: TextStyle(fontSize: 10.5, color: context.textSecondary),
                                              ),
                                            ],
                                          ),
                                        ),
                                      SizedBox(width: 68, child: _th(context, 'المجموع\n/${formatNum(maxTotal)}', center: true)),
                                      SizedBox(width: 62, child: _th(context, 'النسبة\n%', center: true)),
                                      SizedBox(width: 84, child: _th(context, 'التقدير', center: true)),
                                      SizedBox(width: 84, child: _th(context, 'الحالة', center: true)),
                                    ],
                                  ),
                                ),
                                const Divider(height: 1),
                                // Rows
                                Expanded(
                                  child: ListView.separated(
                                    controller: _vScroll,
                                    itemCount: rows.length,
                                    separatorBuilder: (_, _) => const Divider(height: 1),
                                    itemBuilder: (context, rowIdx) {
                                      final r = rows[rowIdx];
                                      final hasRowError = r.outOfRangeSubjects.isNotEmpty;
                                      return Container(
                                        decoration: BoxDecoration(
                                          color: hasRowError
                                              ? (isDark
                                                  ? AppColors.dangerSoftDark.withValues(alpha: 0.45)
                                                  : AppColors.dangerSoftLight.withValues(alpha: 0.45))
                                              : null,
                                          border: hasRowError
                                              ? const BorderDirectional(
                                                  start: BorderSide(color: AppColors.danger, width: 3),
                                                )
                                              : null,
                                        ),
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 38,
                                              child: Text(
                                                '${rowIdx + 1}',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(color: context.textSecondary, fontSize: 12),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 185,
                                              child: InkWell(
                                                onTap: () => cubit.openStudentResult(r.student.id),
                                                child: Text(
                                                  r.student.fullName,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: context.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            for (int colIdx = 0; colIdx < subjects.length; colIdx++)
                                              Builder(
                                                builder: (ctx) {
                                                  final s = subjects[colIdx];
                                                  final sr = r.subjectResults
                                                      .where((x) => x.subject.id == s.id)
                                                      .firstOrNull;
                                                  final ctrl = _getController(r.student.id, s.id, sr?.score);
                                                  final node = _getFocus(r.student.id, s.id);
                                                  final isErr = sr?.isOutOfRange ?? false;
                                                  final isMissing = sr?.isMissing ?? true;
                                                  return SizedBox(
                                                    width: 68,
                                                    height: 36,
                                                    child: Padding(
                                                      padding: const EdgeInsets.symmetric(horizontal: 3),
                                                      child: TextField(
                                                        controller: ctrl,
                                                        focusNode: node,
                                                        enabled: canEdit,
                                                        textAlign: TextAlign.center,
                                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                        inputFormatters: [
                                                          FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩.]')),
                                                        ],
                                                        style: TextStyle(
                                                          fontSize: 13,
                                                          fontWeight: isErr ? FontWeight.w700 : FontWeight.w600,
                                                          color: isErr ? AppColors.danger : context.textPrimary,
                                                        ),
                                                        decoration: InputDecoration(
                                                          isDense: true,
                                                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                                          filled: true,
                                                          fillColor: isErr
                                                              ? (isDark ? AppColors.dangerSoftDark : AppColors.dangerSoftLight)
                                                              : (isMissing
                                                                  ? (isDark ? const Color(0xFF2B2410) : const Color(0xFFFFFBEB))
                                                                  : Colors.transparent),
                                                          border: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(6),
                                                            borderSide: BorderSide(
                                                              color: isErr ? AppColors.danger : Colors.transparent,
                                                            ),
                                                          ),
                                                          enabledBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(6),
                                                            borderSide: BorderSide(
                                                              color: isErr
                                                                  ? AppColors.danger
                                                                  : (isMissing
                                                                      ? AppColors.warning.withValues(alpha: 0.4)
                                                                      : Colors.transparent),
                                                            ),
                                                          ),
                                                          focusedBorder: OutlineInputBorder(
                                                            borderRadius: BorderRadius.circular(6),
                                                            borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
                                                          ),
                                                          hintText: '—',
                                                        ),
                                                        onSubmitted: (txt) {
                                                          _commitCell(
                                                            context: context,
                                                            studentId: r.student.id,
                                                            subject: s,
                                                            rawText: txt,
                                                            canEdit: canEdit,
                                                          );
                                                          if (rowIdx + 1 < rows.length) {
                                                            _getFocus(rows[rowIdx + 1].student.id, s.id).requestFocus();
                                                          }
                                                        },
                                                        onEditingComplete: () {
                                                          _commitCell(
                                                            context: context,
                                                            studentId: r.student.id,
                                                            subject: s,
                                                            rawText: ctrl.text,
                                                            canEdit: canEdit,
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            SizedBox(
                                              width: 68,
                                              child: Text(
                                                r.isComplete ? formatNum(r.totalScore) : '—',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: r.isComplete ? AppColors.primary : context.textSecondary,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 62,
                                              child: Text(
                                                r.isComplete ? '${r.percentage.toStringAsFixed(1)}%' : '—',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: context.textPrimary),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 84,
                                              child: Center(
                                                child: r.isComplete
                                                    ? StatusBadge.fromGrade(context, r.gradeLabel)
                                                    : Text('—', style: TextStyle(color: context.textSecondary)),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 84,
                                              child: Center(child: StatusBadge.fromResult(context, r.status)),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      // Footer progress & save bar
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        child: Row(
                          children: [
                            Text(
                              'تم رصد $completedInClass من ${rows.length} طالبًا',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textPrimary),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 120,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: rows.isEmpty ? 0 : (completedInClass / rows.length).clamp(0.0, 1.0),
                                  minHeight: 6,
                                  backgroundColor: context.surfaceAltColor,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '$pct%',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.textPrimary),
                            ),
                            const SizedBox(width: 18),
                            const Icon(Icons.check_rounded, size: 16, color: AppColors.primary),
                            const SizedBox(width: 4),
                            Text(
                              'آخر حفظ تلقائي ${formatArabicTime(state.lastSavedAt)}',
                              style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            OutlinedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('تم حفظ المسودة محليًا بنجاح.')),
                                );
                              },
                              child: const Text('حفظ مسودة'),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: () => cubit.navigate(AppSection.approval),
                              icon: const Icon(Icons.print_outlined, size: 17),
                              label: const Text('اعتماد وطباعة'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _th(BuildContext context, String label, {bool center = false}) {
    return Text(
      label,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.textSecondary),
    );
  }
}
