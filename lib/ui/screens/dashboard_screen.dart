import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../state/control_cubit.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final stats = state.statistics;
        final cubit = context.read<ControlCubit>();
        final completionPct = stats.totalStudents == 0
            ? 0
            : ((stats.completedStudents / stats.totalStudents) * 100).round();

        final sortedClasses = [...state.classes]..sort(
            (a, b) => (stats.classPassRates[b.id] ?? 0)
                .compareTo(stats.classPassRates[a.id] ?? 0),
          );

        final issueCount = (stats.outOfRangeCount > 0 ? 1 : 0) +
            (stats.incompleteCount > 0 ? 1 : 0) +
            (stats.secondRoundCount > 0 ? 1 : 0);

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
                          'نظرة عامة على الكنترول',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${state.profile.schoolName} • ${state.profile.academicYear} • ${state.profile.termName} • آخر تحديث ${formatArabicTime(state.lastSavedAt)}',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => cubit.navigate(AppSection.printing),
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: const Text('تصدير تقرير'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => cubit.navigate(AppSection.grades),
                    icon: const Icon(Icons.check_rounded, size: 17),
                    label: const Text('متابعة الرصد'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 4 KPI Cards (all clickable)
              Row(
                children: [
                  Expanded(
                    child: _KpiCard(
                      title: 'إجمالي الطلاب',
                      value: '${stats.totalStudents}',
                      suffix: 'طالب',
                      subtitle: 'في ${state.classes.length} فصول • 3 صفوف',
                      icon: Icons.people_outline_rounded,
                      iconColor: AppColors.info,
                      iconBg: context.isDark ? AppColors.infoSoftDark : AppColors.infoSoftLight,
                      onTap: () => cubit.navigate(AppSection.students),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _KpiCard(
                      title: 'تم رصد درجاتهم',
                      value: '${stats.completedStudents}',
                      suffix: 'من ${stats.totalStudents}',
                      subtitle: 'مكتمل الرصد',
                      badge: '$completionPct%',
                      badgeColor: AppColors.primary,
                      badgeBg: context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                      icon: Icons.save_outlined,
                      iconColor: AppColors.primary,
                      iconBg: context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                      onTap: () => cubit.navigate(AppSection.grades),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _KpiCard(
                      title: 'نسبة النجاح العامة',
                      value: '${stats.overallPassRate.toStringAsFixed(1)}%',
                      subtitle: 'عن العام الماضي',
                      badge: state.profile.lastYearPassRateLabel,
                      badgeColor: AppColors.primary,
                      badgeBg: context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                      icon: Icons.bar_chart_rounded,
                      iconColor: AppColors.primary,
                      iconBg: context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                      onTap: () => cubit.navigate(AppSection.statistics),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _KpiCard(
                      title: 'حالات دور ثانٍ',
                      value: '${stats.secondRoundCount}',
                      suffix: 'حالة',
                      subtitle: 'تحتاج مراجعة قبل الاعتماد',
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppColors.secondRound,
                      iconBg: context.isDark
                          ? AppColors.secondRoundSoftDark
                          : AppColors.secondRoundSoftLight,
                      onTap: () => cubit.navigate(AppSection.approval),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Main 2-column body
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Charts column (65%)
                  Expanded(
                    flex: 65,
                    child: Column(
                      children: [
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'نسبة النجاح لكل فصل',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'الهدف ${state.rules.targetPassRate.round()}% • مرتّبة تنازليًا',
                                    style: TextStyle(fontSize: 12, color: context.textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              for (final cls in sortedClasses)
                                _ClassProgressBar(
                                  label: cls.code,
                                  rate: stats.classPassRates[cls.id] ?? 0,
                                  target: state.rules.targetPassRate,
                                  onTap: () => cubit.navigate(AppSection.grades, classId: cls.id),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'توزيع التقديرات',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${stats.completedStudents} طالبًا تم رصدهم',
                                    style: TextStyle(fontSize: 12, color: context.textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              _GradeBarChart(distribution: stats.gradeDistribution),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Quick actions, alerts & audit log column (35%)
                  Expanded(
                    flex: 35,
                    child: Column(
                      children: [
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'مهام سريعة',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _QuickActionBtn(
                                      icon: Icons.keyboard_alt_outlined,
                                      label: 'رصد درجات فصل',
                                      onTap: () => cubit.navigate(AppSection.grades),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _QuickActionBtn(
                                      icon: Icons.analytics_outlined,
                                      label: 'ملخص المدرسة',
                                      onTap: () => cubit.navigate(AppSection.statistics),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: _QuickActionBtn(
                                      icon: Icons.print_outlined,
                                      label: 'طباعة النتائج',
                                      onTap: () => cubit.navigate(AppSection.printing),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _QuickActionBtn(
                                      icon: Icons.tune_rounded,
                                      label: 'إعداد المواد',
                                      onTap: () => cubit.navigate(AppSection.settings),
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'تحتاج مراجعة',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  StatusBadge(
                                    label: '$issueCount بنود',
                                    color: AppColors.warning,
                                    background: context.isDark
                                        ? AppColors.warningSoftDark
                                        : AppColors.warningSoftLight,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              if (stats.outOfRangeCount > 0)
                                _ReviewItem(
                                  icon: Icons.warning_amber_rounded,
                                  iconColor: AppColors.danger,
                                  iconBg: context.isDark
                                      ? AppColors.dangerSoftDark
                                      : AppColors.dangerSoftLight,
                                  title: '${stats.outOfRangeCount} درجة أكبر من العظمى',
                                  subtitle: 'فصل 1/1 • تحتاج تصحيح قبل الاعتماد',
                                  onReview: () => cubit.navigate(AppSection.grades, classId: 'c_1_1'),
                                ),
                              if (stats.incompleteCount > 0)
                                _ReviewItem(
                                  icon: Icons.schedule_rounded,
                                  iconColor: AppColors.warning,
                                  iconBg: context.isDark
                                      ? AppColors.warningSoftDark
                                      : AppColors.warningSoftLight,
                                  title: '${stats.incompleteCount} طالبًا بدون رصد مكتمل',
                                  subtitle: 'راجع المطابقة وكشوف الفصول',
                                  onReview: () => cubit.navigate(AppSection.reconciliation),
                                ),
                              if (stats.secondRoundCount > 0)
                                _ReviewItem(
                                  icon: Icons.description_outlined,
                                  iconColor: AppColors.secondRound,
                                  iconBg: context.isDark
                                      ? AppColors.secondRoundSoftDark
                                      : AppColors.secondRoundSoftLight,
                                  title: '${stats.secondRoundCount} حالة دور ثانٍ',
                                  subtitle: 'تحتاج مراجعة واعتماد قبل الطباعة',
                                  onReview: () => cubit.navigate(AppSection.approval),
                                ),
                              if (issueCount == 0)
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
                                      const SizedBox(width: 8),
                                      Text(
                                        'كل البيانات جاهزة للاعتماد الرسمي.',
                                        style: TextStyle(color: context.textPrimary, fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'آخر التحديثات',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: context.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'اليوم',
                                    style: TextStyle(fontSize: 12, color: context.textSecondary),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              for (final log in state.auditLogs.take(3))
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 7),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: context.surfaceAltColor,
                                          borderRadius: BorderRadius.circular(9),
                                          border: Border.all(color: context.borderColor),
                                        ),
                                        child: Icon(
                                          Icons.history_rounded,
                                          size: 16,
                                          color: context.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              log.details,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: context.textPrimary,
                                              ),
                                            ),
                                            Text(
                                              '${log.actorName} • ${formatArabicTime(log.timestamp)}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: context.textSecondary,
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
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String? suffix;
  final String subtitle;
  final String? badge;
  final Color? badgeColor;
  final Color? badgeBg;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback onTap;

  const _KpiCard({
    required this.title,
    required this.value,
    this.suffix,
    required this.subtitle,
    this.badge,
    this.badgeColor,
    this.badgeBg,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SectionCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: context.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                    height: 1.1,
                  ),
                ),
                if (suffix != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    suffix!,
                    style: TextStyle(fontSize: 13, color: context.textSecondary),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (badge != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badge!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassProgressBar extends StatelessWidget {
  final String label;
  final double rate;
  final double target;
  final VoidCallback onTap;

  const _ClassProgressBar({
    required this.label,
    required this.rate,
    required this.target,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (rate / 100.0).clamp(0.0, 1.0);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final targetX = (constraints.maxWidth * (target / 100)).clamp(0.0, constraints.maxWidth);
                  return Stack(
                    children: [
                      Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: context.surfaceAltColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: pct,
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: rate >= target ? AppColors.primary : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        start: targetX,
                        top: 0,
                        bottom: 0,
                        child: Container(
                          width: 1.5,
                          color: context.textSecondary.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 48,
              child: Text(
                '${rate.toStringAsFixed(1)}%',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradeBarChart extends StatelessWidget {
  final Map<String, int> distribution;

  const _GradeBarChart({required this.distribution});

  @override
  Widget build(BuildContext context) {
    final entries = distribution.entries.toList();
    final maxVal = entries.fold<int>(1, (m, e) => e.value > m ? e.value : m);
    final colors = [
      AppColors.primary,
      AppColors.info,
      AppColors.warning,
      AppColors.secondRound,
      AppColors.danger,
    ];

    return SizedBox(
      height: 170,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(entries.length, (i) {
          final e = entries[i];
          final h = (e.value / maxVal) * 110.0;
          final color = colors[i % colors.length];
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '${e.value}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 38,
                  height: h < 6 ? 6 : h,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  e.key,
                  style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _QuickActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: context.surfaceAltColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: context.borderColor),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: context.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onReview;

  const _ReviewItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: context.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 11, color: context.textSecondary),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onReview,
            child: const Text(
              'مراجعة',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
