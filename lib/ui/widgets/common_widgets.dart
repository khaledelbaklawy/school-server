import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/models.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;
  final bool showDot;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.background,
    this.showDot = false,
  });

  factory StatusBadge.fromResult(BuildContext context, ResultStatus status) {
    final isDark = context.isDark;
    return switch (status) {
      ResultStatus.passed => StatusBadge(
          label: status.label,
          color: isDark ? AppColors.primaryLight : AppColors.success,
          background: isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
          showDot: true,
        ),
      ResultStatus.secondRound => StatusBadge(
          label: status.label,
          color: AppColors.secondRound,
          background: isDark ? AppColors.secondRoundSoftDark : AppColors.secondRoundSoftLight,
          showDot: true,
        ),
      ResultStatus.failed => StatusBadge(
          label: status.label,
          color: isDark ? const Color(0xFFFB7185) : AppColors.danger,
          background: isDark ? AppColors.dangerSoftDark : AppColors.dangerSoftLight,
          showDot: true,
        ),
      ResultStatus.incomplete => StatusBadge(
          label: status.label,
          color: context.textSecondary,
          background: isDark ? AppColors.darkSurfaceAlt : const Color(0xFFF1F5F9),
          showDot: false,
        ),
    };
  }

  factory StatusBadge.fromGrade(BuildContext context, String grade) {
    final isDark = context.isDark;
    return switch (grade) {
      'ممتاز' => StatusBadge(
          label: grade,
          color: isDark ? AppColors.primaryLight : AppColors.success,
          background: isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
          showDot: true,
        ),
      'جيد جدا' => StatusBadge(
          label: grade,
          color: isDark ? const Color(0xFF60A5FA) : AppColors.info,
          background: isDark ? AppColors.infoSoftDark : AppColors.infoSoftLight,
          showDot: true,
        ),
      'جيد' => StatusBadge(
          label: grade,
          color: AppColors.warning,
          background: isDark ? AppColors.warningSoftDark : AppColors.warningSoftLight,
          showDot: true,
        ),
      'مقبول' => StatusBadge(
          label: grade,
          color: AppColors.secondRound,
          background: isDark ? AppColors.secondRoundSoftDark : AppColors.secondRoundSoftLight,
          showDot: true,
        ),
      _ => StatusBadge(
          label: grade,
          color: isDark ? const Color(0xFFFB7185) : AppColors.danger,
          background: isDark ? AppColors.dangerSoftDark : AppColors.dangerSoftLight,
          showDot: true,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: context.surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.borderColor),
      ),
      child: child,
    );
  }
}
