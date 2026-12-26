import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/models/models.dart';
import '../../state/control_cubit.dart';
import '../widgets/common_widgets.dart';

class StudentResultScreen extends StatelessWidget {
  final String studentId;

  const StudentResultScreen({super.key, required this.studentId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final cubit = context.read<ControlCubit>();
        final result = state.computedResults
            .where((r) => r.student.id == studentId)
            .firstOrNull;
        if (result == null) {
          return Center(
            child: TextButton(
              onPressed: () => cubit.navigate(AppSection.students),
              child: const Text('العودة لقائمة الطلاب'),
            ),
          );
        }
        final st = result.student;
        final cls = state.classById(st.classId);
        final isDark = context.isDark;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: () => cubit.navigate(AppSection.students, classId: st.classId),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    tooltip: 'رجوع لقائمة الطلاب',
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نتيجة الطالب',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          'فصل ${cls?.code ?? ''} • ${state.profile.termName} • ${state.profile.academicYear}',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => cubit.navigate(AppSection.grades, classId: st.classId),
                    icon: const Icon(Icons.table_chart_outlined, size: 17),
                    label: const Text('كشف الفصل'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => cubit.navigate(AppSection.printing, studentId: st.id),
                    icon: const Icon(Icons.print_outlined, size: 17),
                    label: const Text('طباعة الشهادة'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Identity & Top KPIs banner
              SectionCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        studentInitials(st.fullName),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            st.fullName,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: context.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 16,
                            runSpacing: 4,
                            children: [
                              _metaText(context, 'رقم الجلوس', st.seatNumber),
                              _metaText(context, 'الفصل', cls?.code ?? ''),
                              _metaText(context, 'الصف', cls?.gradeLevel ?? ''),
                              _metaText(context, 'تاريخ الميلاد', st.birthDate),
                              _metaText(context, 'ولي الأمر', st.guardianName),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _summaryPill(
                      context,
                      'المجموع',
                      '${formatNum(result.totalScore)}/${formatNum(result.maxTotalScore)}',
                      context.surfaceAltColor,
                      context.textPrimary,
                    ),
                    const SizedBox(width: 10),
                    _summaryPill(
                      context,
                      'النسبة',
                      '${result.percentage.toStringAsFixed(1)}%',
                      isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                      AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    _summaryPill(
                      context,
                      'التقدير',
                      result.gradeLabel,
                      context.surfaceAltColor,
                      context.textPrimary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Main content row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Subjects table (68%)
                  Expanded(
                    flex: 68,
                    child: Column(
                      children: [
                        SectionCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'بيان درجات ${state.profile.termName}',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  StatusBadge.fromResult(context, result.status),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: context.surfaceAltColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(flex: 4, child: _th(context, 'المادة')),
                                    Expanded(child: _th(context, 'العظمى', center: true)),
                                    Expanded(child: _th(context, 'النجاح', center: true)),
                                    Expanded(child: _th(context, 'الدرجة', center: true)),
                                    Expanded(child: _th(context, 'الفاقد', center: true)),
                                    Expanded(child: _th(context, 'النسبة', center: true)),
                                    SizedBox(width: 88, child: _th(context, 'الحالة', center: true)),
                                  ],
                                ),
                              ),
                              for (final sr in result.subjectResults) ...[
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        flex: 4,
                                        child: Wrap(
                                          spacing: 8,
                                          crossAxisAlignment: WrapCrossAlignment.center,
                                          children: [
                                            Text(
                                              sr.subject.name,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w600,
                                                color: context.textPrimary,
                                              ),
                                            ),
                                            if (!sr.subject.includeInTotal)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: context.surfaceAltColor,
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(color: context.borderColor),
                                                ),
                                                child: Text(
                                                  'لا تضاف للمجموع',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: context.textSecondary,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          formatNum(sr.subject.maxScore),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: context.textSecondary, fontSize: 13),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          formatNum(sr.subject.passScore),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: context.textSecondary, fontSize: 13),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          sr.score == null ? '—' : formatNum(sr.score!),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: sr.isOutOfRange
                                                ? AppColors.danger
                                                : context.textPrimary,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          sr.score == null ? '—' : formatNum(sr.lostMarks),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(color: context.textSecondary, fontSize: 13),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          sr.score == null ? '—' : '${sr.percentage.round()}%',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: context.textPrimary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 88,
                                        child: Center(
                                          child: StatusBadge.fromResult(
                                            context,
                                            sr.isMissing || sr.isOutOfRange
                                                ? ResultStatus.incomplete
                                                : (sr.isPassed ? ResultStatus.passed : ResultStatus.secondRound),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: context.surfaceAltColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: context.borderColor),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.verified_user_outlined, size: 18, color: context.textSecondary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'ملاحظة الكنترول: التربية الدينية والحاسب الآلي مواد نجاح ورسوب ولا تضافان إلى المجموع الكلي. كل تعديل يُسجّل في سجل التغييرات باسم المستخدم ووقت التعديل.',
                                  style: TextStyle(fontSize: 12.5, color: context.textSecondary, height: 1.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Right summary card (32%)
                  Expanded(
                    flex: 32,
                    child: Column(
                      children: [
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'المجموع الكلي المحصل',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          formatNum(result.totalScore),
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 32,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'من ${formatNum(result.maxTotalScore)}',
                                          style: TextStyle(color: context.textSecondary, fontSize: 14),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              _kvRow(context, 'النسبة المئوية', '${result.percentage.toStringAsFixed(1)}%'),
                              _kvRow(context, 'التقدير العام', result.gradeLabel),
                              _kvRow(
                                context,
                                'ترتيب الطالب في الفصل',
                                result.classRank > 0
                                    ? '${result.classRank} من ${cls?.expectedCount ?? 0}'
                                    : 'غير مكتمل',
                              ),
                              _kvRow(
                                context,
                                'ترتيب الطالب في المدرسة',
                                result.schoolRank > 0
                                    ? '${result.schoolRank} من ${state.statistics.completedStudents}'
                                    : 'غير مكتمل',
                              ),
                              _kvRow(
                                context,
                                'مواد دور ثانٍ',
                                result.secondRoundSubjects.isEmpty
                                    ? 'لا يوجد'
                                    : result.secondRoundSubjects.map((s) => s.shortName).join('، '),
                              ),
                              _kvRow(context, 'أيام الغياب', '${st.absenceDays} يوم'),
                              _kvRow(context, 'السلوك والمواظبة', st.behaviorRating),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => cubit.navigate(AppSection.printing, studentId: st.id),
                                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                                      label: const Text('تصدير PDF'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => cubit.navigate(AppSection.printing, studentId: st.id),
                                      icon: const Icon(Icons.print_outlined, size: 16),
                                      label: const Text('طباعة البيان'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'سجل التعديلات',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              for (final log in state.auditLogs.take(3))
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        log.action,
                                        style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                                      ),
                                      Text(
                                        '${log.actorName} • ${formatArabicTime(log.timestamp)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: context.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _metaText(BuildContext context, String label, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 12.5),
        children: [
          TextSpan(text: '$label: ', style: TextStyle(color: context.textSecondary)),
          TextSpan(text: value, style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _summaryPill(
    BuildContext context,
    String title,
    String value,
    Color bg,
    Color valueColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.borderColor),
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 11.5, color: context.textSecondary)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: valueColor),
          ),
        ],
      ),
    );
  }

  Widget _th(BuildContext context, String label, {bool center = false}) {
    return Text(
      label,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.textSecondary),
    );
  }

  Widget _kvRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: context.textSecondary)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
