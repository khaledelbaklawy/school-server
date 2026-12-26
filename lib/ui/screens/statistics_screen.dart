import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../state/control_cubit.dart';
import '../widgets/common_widgets.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final stats = state.statistics;
        final cubit = context.read<ControlCubit>();
        final rankedClasses = [...state.classes]..sort(
            (a, b) => (stats.classPassRates[b.id] ?? 0)
                .compareTo(stats.classPassRates[a.id] ?? 0),
          );
        final includedSubjects =
            state.subjects.where((s) => s.isEnabled && s.includeInTotal).toList();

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
                          'ملخص المدرسة والإحصاءات',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          'نتيجة عامة لكل الفصول • ${state.profile.termName} • ${state.profile.academicYear} • ${stats.completedStudents} من ${stats.totalStudents} طالبًا تم رصدهم',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => cubit.navigate(AppSection.grades),
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: const Text('تصدير Excel'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => cubit.navigate(AppSection.printing),
                    icon: const Icon(Icons.print_outlined, size: 17),
                    label: const Text('طباعة الملخص'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 5 KPI Strip
              Row(
                children: [
                  Expanded(
                    child: _statTile(context, 'إجمالي الطلاب', '${stats.totalStudents}', '${state.classes.length} فصول • 3 صفوف', context.textPrimary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statTile(context, 'الناجحون', '${stats.passedCount}', 'من ${stats.completedStudents} تم رصدهم', AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statTile(context, 'دور ثانٍ', '${stats.secondRoundCount}', 'مادة إلى ${state.rules.maxFailedForSecondRound} مواد', AppColors.secondRound),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statTile(context, 'راسب', '${stats.failedCount}', 'أكثر من ${state.rules.maxFailedForSecondRound} مواد', AppColors.danger),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statTile(context, 'نسبة النجاح', '${stats.overallPassRate.toStringAsFixed(1)}%', '${state.profile.lastYearPassRateLabel} عن العام الماضي', AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Row 1: Grade distribution donut + Subject pass rates
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'توزيع التقديرات',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                              Text(
                                '${stats.completedStudents} طالبًا • بالنسب',
                                style: TextStyle(fontSize: 12, color: context.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              SizedBox(
                                width: 150,
                                height: 150,
                                child: CustomPaint(
                                  painter: _DonutChartPainter(
                                    values: stats.gradeDistribution.values.toList(),
                                    colors: const [
                                      AppColors.primary,
                                      AppColors.info,
                                      AppColors.warning,
                                      AppColors.secondRound,
                                      AppColors.danger,
                                    ],
                                    trackColor: context.surfaceAltColor,
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${stats.overallPassRate.toStringAsFixed(1)}%',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.w700,
                                            color: context.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          'نسبة النجاح',
                                          style: TextStyle(fontSize: 11, color: context.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  children: List.generate(stats.gradeDistribution.length, (i) {
                                    final e = stats.gradeDistribution.entries.elementAt(i);
                                    const colors = [
                                      AppColors.primary,
                                      AppColors.info,
                                      AppColors.warning,
                                      AppColors.secondRound,
                                      AppColors.danger,
                                    ];
                                    final pct = stats.completedStudents == 0
                                        ? 0
                                        : ((e.value / stats.completedStudents) * 100).round();
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 5),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: colors[i % colors.length],
                                              borderRadius: BorderRadius.circular(3),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(e.key, style: TextStyle(fontSize: 13, color: context.textPrimary)),
                                          ),
                                          Text(
                                            '${e.value}',
                                            style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary),
                                          ),
                                          const SizedBox(width: 10),
                                          SizedBox(
                                            width: 36,
                                            child: Text(
                                              '$pct%',
                                              textAlign: TextAlign.end,
                                              style: TextStyle(fontSize: 12, color: context.textSecondary),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'نسبة النجاح لكل مادة',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                              Text(
                                'الهدف ${state.rules.targetPassRate.round()}%',
                                style: TextStyle(fontSize: 12, color: context.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          for (final s in includedSubjects)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 68,
                                    child: Text(s.shortName, style: TextStyle(fontSize: 12.5, color: context.textPrimary, fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(5),
                                      child: LinearProgressIndicator(
                                        value: ((stats.subjectPassRates[s.id] ?? 0) / 100).clamp(0.0, 1.0),
                                        minHeight: 8,
                                        backgroundColor: context.surfaceAltColor,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  SizedBox(
                                    width: 48,
                                    child: Text(
                                      '${(stats.subjectPassRates[s.id] ?? 0).toStringAsFixed(1)}%',
                                      textAlign: TextAlign.end,
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.textPrimary),
                                    ),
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
              const SizedBox(height: 16),

              // Row 2: Total buckets + Class ranking
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'توزيع المجاميع',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                              Text(
                                'عدد الطلاب في كل شريحة',
                                style: TextStyle(fontSize: 12, color: context.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 160,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: stats.totalBuckets.entries.map((e) {
                                final maxB = stats.totalBuckets.values.fold<int>(1, (a, b) => b > a ? b : a);
                                final h = (e.value / maxB) * 105.0;
                                return Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${e.value}',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.textPrimary),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        width: 34,
                                        height: h < 6 ? 6 : h,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        e.key,
                                        style: TextStyle(fontSize: 10.5, color: context.textSecondary),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'ترتيب الفصول',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                              Text(
                                'حسب نسبة النجاح',
                                style: TextStyle(fontSize: 12, color: context.textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          for (int i = 0; i < rankedClasses.length; i++)
                            Builder(builder: (_) {
                              final c = rankedClasses[i];
                              final rate = stats.classPassRates[c.id] ?? 0;
                              final count = stats.classCompletedCounts[c.id] ?? 0;
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 5),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: i < 3
                                            ? (context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight)
                                            : context.surfaceAltColor,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${i + 1}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: i < 3 ? AppColors.primary : context.textSecondary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    SizedBox(
                                      width: 34,
                                      child: Text(c.code, style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary)),
                                    ),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(5),
                                        child: LinearProgressIndicator(
                                          value: (rate / 100).clamp(0.0, 1.0),
                                          minHeight: 8,
                                          backgroundColor: context.surfaceAltColor,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    SizedBox(
                                      width: 48,
                                      child: Text(
                                        '${rate.toStringAsFixed(1)}%',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.textPrimary),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 52,
                                      child: Text(
                                        '$count طالب',
                                        textAlign: TextAlign.end,
                                        style: TextStyle(fontSize: 11, color: context.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Top 5 students strip
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'أوائل المدرسة',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary),
                        ),
                        Text(
                          'ترتيب مباشر من الدرجات المرصودة',
                          style: TextStyle(fontSize: 12, color: context.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: List.generate(stats.topStudents.length, (i) {
                        final r = stats.topStudents[i];
                        final cls = state.classById(r.student.classId);
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(end: i == stats.topStudents.length - 1 ? 0 : 12),
                            child: InkWell(
                              onTap: () => cubit.openStudentResult(r.student.id),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: context.surfaceAltColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: context.borderColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            '${r.schoolRank}',
                                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            r.student.fullName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: context.textPrimary),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(cls?.code ?? '', style: TextStyle(fontSize: 11.5, color: context.textSecondary)),
                                        Text(
                                          '${formatNum(r.totalScore)}  •  ${r.percentage.toStringAsFixed(1)}%',
                                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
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

  Widget _statTile(BuildContext context, String label, String value, String sub, Color valueColor) {
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: context.textSecondary, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: valueColor, height: 1.1)),
          const SizedBox(height: 6),
          Text(sub, style: TextStyle(fontSize: 11.5, color: context.textSecondary)),
        ],
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<int> values;
  final List<Color> colors;
  final Color trackColor;

  _DonutChartPainter({
    required this.values,
    required this.colors,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 12;
    const strokeWidth = 18.0;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final total = values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;

    double startAngle = -pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweep = (values[i] / total) * 2 * pi;
      if (sweep <= 0) continue;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt
        ..color = colors[i % colors.length];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) => true;
}
