import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../state/auth_cubit.dart';
import '../../state/control_cubit.dart';
import '../widgets/theme_toggle_button.dart';
import 'dashboard_screen.dart';
import 'grade_entry_screen.dart';
import 'operations_screens.dart';
import 'printing_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';
import 'students_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  String _sectionTitle(AppSection s) => switch (s) {
        AppSection.dashboard => 'لوحة التحكم',
        AppSection.students => 'الطلاب والفصول',
        AppSection.grades => 'رصد الدرجات',
        AppSection.receipts => 'استلام الأوراق',
        AppSection.reconciliation => 'المطابقة',
        AppSection.statistics => 'الإحصاءات',
        AppSection.printing => 'الطباعة والشهادات',
        AppSection.approval => 'الاعتماد الرسمي',
        AppSection.settings => 'الإعدادات',
      };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final cubit = context.read<ControlCubit>();
        final user = context.watch<AuthCubit>().state.currentUser;
        final stats = state.statistics;
        final hasAlerts = stats.outOfRangeCount > 0 || stats.incompleteCount > 0;

        return Scaffold(
          body: Row(
            children: [
              // Right sidebar in RTL
              Container(
                width: 248,
                color: context.sidebarColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand logo
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 16),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(Icons.bar_chart_rounded, color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'رصد',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                                ),
                                Text(
                                  'نظام كنترول المدارس',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Academic year card
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.sidebarBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.school_outlined, size: 15, color: Color(0xFF94A3B8)),
                              SizedBox(width: 6),
                              Text('العام الدراسي', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.profile.academicYear,
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            state.profile.termName,
                            style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Nav groups
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          _groupLabel('الرئيسية'),
                          _navItem(context, AppSection.dashboard, Icons.grid_view_rounded, 'لوحة التحكم', state.activeSection),
                          _navItem(context, AppSection.students, Icons.people_outline_rounded, 'الطلاب والفصول', state.activeSection),
                          _navItem(context, AppSection.grades, Icons.table_chart_outlined, 'رصد الدرجات', state.activeSection),
                          _navItem(context, AppSection.receipts, Icons.assignment_turned_in_outlined, 'استلام الأوراق', state.activeSection),
                          _navItem(context, AppSection.reconciliation, Icons.fact_check_outlined, 'المطابقة', state.activeSection),
                          const SizedBox(height: 10),
                          _groupLabel('النتائج'),
                          _navItem(context, AppSection.statistics, Icons.bar_chart_rounded, 'الإحصاءات', state.activeSection),
                          _navItem(context, AppSection.printing, Icons.print_outlined, 'الطباعة والشهادات', state.activeSection),
                          _navItem(context, AppSection.approval, Icons.verified_outlined, 'الاعتماد الرسمي', state.activeSection),
                          const SizedBox(height: 10),
                          _groupLabel('النظام'),
                          _navItem(context, AppSection.settings, Icons.settings_outlined, 'الإعدادات', state.activeSection),
                        ],
                      ),
                    ),

                    // Bottom user profile + logout
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        border: Border(top: BorderSide(color: AppColors.sidebarBorder)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              user?.initials ?? 'س ع',
                              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.fullName ?? 'سامي عبد العال',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  user?.role.label ?? 'مدير الكنترول',
                                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => context.read<AuthCubit>().logout(),
                            tooltip: 'تسجيل الخروج',
                            icon: const Icon(Icons.logout_rounded, color: Color(0xFF94A3B8), size: 19),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Main content area
              Expanded(
                child: Column(
                  children: [
                    // Top bar
                    Container(
                      height: 68,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      decoration: BoxDecoration(
                        color: context.surfaceColor,
                        border: Border(bottom: BorderSide(color: context.borderColor)),
                      ),
                      child: Row(
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _sectionTitle(state.activeSection),
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w700,
                                  color: context.textPrimary,
                                ),
                              ),
                              Text(
                                'الرئيسية / ${_sectionTitle(state.activeSection)}',
                                style: TextStyle(fontSize: 11.5, color: context.textSecondary),
                              ),
                            ],
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 260,
                            height: 40,
                            child: TextField(
                              onChanged: (v) => cubit.setGlobalSearch(v),
                              onSubmitted: (v) {
                                cubit.setGlobalSearch(v);
                                cubit.navigate(AppSection.students);
                              },
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.search_rounded, size: 18),
                                hintText: 'ابحث بالاسم أو رقم الجلوس',
                                contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              state.profile.termName,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Sun / Moon Theme Toggle (requested by user)
                          const ThemeToggleButton(),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => cubit.navigate(AppSection.reconciliation),
                            tooltip: hasAlerts ? 'توجد ملاحظات تحتاج مراجعة' : 'لا توجد تنبيهات',
                            icon: Badge(
                              isLabelVisible: hasAlerts,
                              backgroundColor: AppColors.danger,
                              child: Icon(Icons.notifications_none_rounded, color: context.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Active screen body
                    Expanded(
                      child: switch (state.activeSection) {
                        AppSection.dashboard => const DashboardScreen(),
                        AppSection.students => const StudentsScreen(),
                        AppSection.grades => const GradeEntryScreen(),
                        AppSection.receipts => const ReceiptsScreen(),
                        AppSection.reconciliation => const ReconciliationScreen(),
                        AppSection.statistics => const StatisticsScreen(),
                        AppSection.printing => const PrintingScreen(),
                        AppSection.approval => const ApprovalScreen(),
                        AppSection.settings => const SettingsScreen(),
                      },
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

  Widget _groupLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF64748B),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    AppSection section,
    IconData icon,
    String label,
    AppSection active,
  ) {
    final isSelected = section == active;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: () => context.read<ControlCubit>().navigate(section),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.sidebarItemActive : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isSelected
                ? Border.all(color: AppColors.primary.withValues(alpha: 0.35))
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? AppColors.primaryLight : const Color(0xFF94A3B8),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
