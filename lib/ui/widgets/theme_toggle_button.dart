import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../state/theme_cubit.dart';

/// Prominent Sun/Moon (Dark/White) toggle requested by the user.
class ThemeToggleButton extends StatelessWidget {
  final bool compact;

  const ThemeToggleButton({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        final isDark = mode == ThemeMode.dark;
        return Tooltip(
          message: isDark ? 'التبديل إلى وضع النهار (فاتح)' : 'التبديل إلى الوضع الداكن',
          child: InkWell(
            onTap: () => context.read<ThemeCubit>().toggle(),
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDark ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded,
                    size: 18,
                    color: isDark ? const Color(0xFFFBBF24) : const Color(0xFF475569),
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(
                      isDark ? 'وضع النهار' : 'الوضع الداكن',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
