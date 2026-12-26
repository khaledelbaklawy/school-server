import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/models/models.dart';
import '../../state/auth_cubit.dart';
import '../../state/control_cubit.dart';
import '../widgets/common_widgets.dart';
import 'student_result_screen.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _searchCtrl = TextEditingController();
  ResultStatus? _statusFilter;
  int _page = 0;
  static const int _pageSize = 10;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddStudentDialog(BuildContext context, ControlState state) {
    final nameCtrl = TextEditingController();
    final seatCtrl = TextEditingController();
    final birthCtrl = TextEditingController(text: '2009/05/12');
    final guardianCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String selectedClassId = state.selectedClassId;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('إضافة طالب جديد'),
              content: SizedBox(
                width: 440,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'الاسم رباعي'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: seatCtrl,
                            decoration: const InputDecoration(labelText: 'رقم الجلوس'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedClassId,
                            decoration: const InputDecoration(labelText: 'الفصل'),
                            items: state.classes
                                .map((c) => DropdownMenuItem(value: c.id, child: Text('فصل ${c.code}')))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setLocal(() => selectedClassId = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: guardianCtrl,
                      decoration: const InputDecoration(labelText: 'اسم ولي الأمر'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: birthCtrl,
                            decoration: const InputDecoration(labelText: 'تاريخ الميلاد'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: phoneCtrl,
                            decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty || seatCtrl.text.trim().isEmpty) return;
                    final actor = context.read<AuthCubit>().state.currentUser?.fullName ?? 'النظام';
                    context.read<ControlCubit>().addStudent(
                          fullName: nameCtrl.text.trim(),
                          seatNumber: normalizeDigits(seatCtrl.text.trim()),
                          classId: selectedClassId,
                          birthDate: birthCtrl.text.trim(),
                          guardianName: guardianCtrl.text.trim(),
                          phone: normalizeDigits(phoneCtrl.text.trim()),
                          actorName: actor,
                        );
                    Navigator.pop(dialogCtx);
                  },
                  child: const Text('حفظ الطالب'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEmisImportPreview(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('معاينة استيراد ملف EMIS (Excel)'),
        content: const SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'قبل حفظ بيانات الطلاب من ملف الوزارة (Excel)، يعرض النظام معاينة كاملة للصفوف:',
                style: TextStyle(fontSize: 13.5),
              ),
              SizedBox(height: 12),
              Text('• الصفوف الصالحة: جاهزة للحفظ بدون تكرار.'),
              Text('• الصفوف المكررة: تُميّز تلقائيًا برقم الجلوس أو الاسم.'),
              Text('• الصفوف الناقصة: تُستبعد مع توضيح السبب قبل التأكيد.'),
              SizedBox(height: 14),
              Text(
                'ملاحظة: بمجرد إرسال نموذج ملف EMIS الفعلي الخاص بالمدرسة، يتم ربط أسماء الأعمدة تلقائيًا.',
                style: TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('فهمت'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        if (state.selectedStudentId != null) {
          return StudentResultScreen(studentId: state.selectedStudentId!);
        }

        final cubit = context.read<ControlCubit>();
        final stats = state.statistics;
        final rawQuery = _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text : state.globalSearch;
        final query = normalizeDigits(rawQuery.trim()).toLowerCase();

        final filtered = state.computedResults.where((r) {
          if (query.isEmpty && r.student.classId != state.selectedClassId) {
            return false;
          }
          if (_statusFilter != null && r.status != _statusFilter) {
            return false;
          }
          if (query.isNotEmpty) {
            final nameMatch = r.student.fullName.toLowerCase().contains(query);
            final seatMatch = normalizeDigits(r.student.seatNumber).contains(query);
            return nameMatch || seatMatch;
          }
          return true;
        }).toList();

        final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 999);
        final safePage = _page.clamp(0, totalPages - 1);
        final pageItems = filtered.skip(safePage * _pageSize).take(_pageSize).toList();
        final selectedCls = state.classById(state.selectedClassId);

        return SingleChildScrollView(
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
                          'الطلاب والفصول',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          '${state.students.length} طالبًا موزعين على ${state.classes.length} فصول • ${state.profile.academicYear} • ${state.profile.termName}',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _showEmisImportPreview(context),
                    icon: const Icon(Icons.upload_file_rounded, size: 17),
                    label: const Text('استيراد من Excel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => _showAddStudentDialog(context, state),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('إضافة طالب'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Class cards strip matching mockup
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: state.classes.map((cls) {
                    final done = stats.classCompletedCounts[cls.id] ?? 0;
                    final total = stats.classTotalCounts[cls.id] ?? cls.expectedCount;
                    final pct = total == 0 ? 0 : ((done / total) * 100).round();
                    final isSelected = cls.id == state.selectedClassId;
                    final isDone = done >= total && total > 0;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: InkWell(
                        onTap: () {
                          setState(() => _page = 0);
                          cubit.selectClass(cls.id);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: 168,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.surfaceColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? AppColors.primary : context.borderColor,
                              width: isSelected ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    cls.code,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isDone
                                          ? (context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight)
                                          : (context.isDark ? AppColors.infoSoftDark : AppColors.infoSoftLight),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      isDone ? 'مكتمل' : 'جارٍ',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDone ? AppColors.primary : AppColors.info,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${cls.gradeLevel} • $total طالب',
                                style: TextStyle(fontSize: 11, color: context.textSecondary),
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: total == 0 ? 0 : (done / total).clamp(0.0, 1.0),
                                  minHeight: 5,
                                  backgroundColor: context.surfaceAltColor,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$done من $total',
                                    style: TextStyle(fontSize: 11, color: context.textSecondary),
                                  ),
                                  Text(
                                    '$pct%',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Table card
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    // Filters bar
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 280,
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: (_) => setState(() => _page = 0),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.search_rounded, size: 18),
                                hintText: 'ابحث باسم الطالب أو رقم الجلوس (عربي/إنجليزي)',
                                isDense: true,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          DropdownButton<ResultStatus?>(
                            value: _statusFilter,
                            underline: const SizedBox.shrink(),
                            hint: const Text('الحالة: الكل'),
                            items: [
                              const DropdownMenuItem(value: null, child: Text('الحالة: الكل')),
                              ...ResultStatus.values.map(
                                (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                              ),
                            ],
                            onChanged: (v) => setState(() {
                              _statusFilter = v;
                              _page = 0;
                            }),
                          ),
                          const Spacer(),
                          Text(
                            'عرض ${pageItems.length} من ${filtered.length} طالبًا ${query.isEmpty ? "في فصل ${selectedCls?.code ?? ''}" : ""}',
                            style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    // Table Header
                    Container(
                      color: context.surfaceAltColor,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                      child: Row(
                        children: [
                          Expanded(flex: 4, child: _th(context, 'اسم الطالب')),
                          SizedBox(width: 72, child: _th(context, 'الفصل', center: true)),
                          SizedBox(width: 90, child: _th(context, 'رقم الجلوس', center: true)),
                          SizedBox(width: 100, child: _th(context, 'المجموع', center: true)),
                          SizedBox(width: 95, child: _th(context, 'الحالة', center: true)),
                          SizedBox(width: 80, child: _th(context, 'النسبة', center: true)),
                          const SizedBox(width: 100),
                        ],
                      ),
                    ),
                    if (pageItems.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          'لا توجد نتائج مطابقة للبحث الحالي.',
                          style: TextStyle(color: context.textSecondary),
                        ),
                      ),
                    for (final r in pageItems) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 17,
                                    backgroundColor: context.surfaceAltColor,
                                    child: Text(
                                      studentInitials(r.student.fullName),
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: context.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        r.student.fullName,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'رقم جلوس ${r.student.seatNumber}',
                                        style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              child: Text(
                                state.classById(r.student.classId)?.code ?? '',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: context.textSecondary, fontSize: 13),
                              ),
                            ),
                            SizedBox(
                              width: 90,
                              child: Text(
                                r.student.seatNumber,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: Text(
                                r.isComplete
                                    ? '${formatNum(r.totalScore)} / ${formatNum(r.maxTotalScore)}'
                                    : '—',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                            ),
                            SizedBox(
                              width: 95,
                              child: Center(child: StatusBadge.fromResult(context, r.status)),
                            ),
                            SizedBox(
                              width: 80,
                              child: Text(
                                r.isComplete ? '${r.percentage.toStringAsFixed(1)}%' : '—',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                            ),
                            SizedBox(
                              width: 100,
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: TextButton(
                                  onPressed: () => cubit.openStudentResult(r.student.id),
                                  child: const Text(
                                    'عرض النتيجة',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Pagination bar
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'صفحة ${safePage + 1} من $totalPages',
                            style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: safePage > 0 ? () => setState(() => _page = safePage - 1) : null,
                                icon: const Icon(Icons.chevron_right_rounded),
                              ),
                              IconButton(
                                onPressed: safePage < totalPages - 1
                                    ? () => setState(() => _page = safePage + 1)
                                    : null,
                                icon: const Icon(Icons.chevron_left_rounded),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.textSecondary),
    );
  }
}
