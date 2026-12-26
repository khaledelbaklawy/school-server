import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../domain/models/models.dart';
import '../../state/auth_cubit.dart';
import '../../state/control_cubit.dart';
import '../../state/theme_cubit.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _tabIndex = 0;
  final _tabs = const ['المواد والدرجات', 'الصلاحيات', 'بيانات المدرسة', 'العام الدراسي والمظهر'];

  late TextEditingController _schoolCtrl;
  late TextEditingController _adminCtrl;
  late TextEditingController _dirCtrl;
  late TextEditingController _principalCtrl;
  late TextEditingController _controlHeadCtrl;
  bool _initialized = false;

  void _initControllers(SchoolProfile p) {
    if (_initialized) return;
    _schoolCtrl = TextEditingController(text: p.schoolName);
    _adminCtrl = TextEditingController(text: p.administration);
    _dirCtrl = TextEditingController(text: p.directorate);
    _principalCtrl = TextEditingController(text: p.principalName);
    _controlHeadCtrl = TextEditingController(text: p.controlHeadName);
    _initialized = true;
  }

  @override
  void dispose() {
    if (_initialized) {
      _schoolCtrl.dispose();
      _adminCtrl.dispose();
      _dirCtrl.dispose();
      _principalCtrl.dispose();
      _controlHeadCtrl.dispose();
    }
    super.dispose();
  }

  void _showAddSubjectDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final shortCtrl = TextEditingController();
    final maxCtrl = TextEditingController(text: '20');
    final passCtrl = TextEditingController(text: '10');
    bool includeInTotal = true;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('إضافة مادة جديدة'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم المادة')),
                const SizedBox(height: 12),
                TextField(controller: shortCtrl, decoration: const InputDecoration(labelText: 'الاسم المختصر للجدول')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: maxCtrl, decoration: const InputDecoration(labelText: 'الدرجة العظمى'))),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: passCtrl, decoration: const InputDecoration(labelText: 'درجة النجاح'))),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تضاف للمجموع الكلي'),
                  value: includeInTotal,
                  activeThumbColor: AppColors.primary,
                  onChanged: (v) => setLocal(() => includeInTotal = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final actor = context.read<AuthCubit>().state.currentUser?.fullName ?? 'النظام';
                context.read<ControlCubit>().addSubject(
                      name: nameCtrl.text.trim(),
                      shortName: shortCtrl.text.trim().isEmpty ? nameCtrl.text.trim() : shortCtrl.text.trim(),
                      maxScore: double.tryParse(normalizeDigits(maxCtrl.text)) ?? 20,
                      passScore: double.tryParse(normalizeDigits(passCtrl.text)) ?? 10,
                      includeInTotal: includeInTotal,
                      actorName: actor,
                    );
                Navigator.pop(dialogCtx);
              },
              child: const Text('إضافة المادة'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        _initControllers(state.profile);
        final cubit = context.read<ControlCubit>();
        final user = context.watch<AuthCubit>().state.currentUser;
        final canEdit = (user?.role.canEditSettings ?? false) && !state.isApproved;
        final maxTotal = state.subjects
            .where((s) => s.isEnabled && s.includeInTotal)
            .fold<double>(0.0, (a, b) => a + b.maxScore);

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
                          'الإعدادات',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: context.textPrimary),
                        ),
                        Text(
                          'المواد والدرجات والصلاحيات والمظهر • ${state.profile.academicYear}',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      cubit.updateProfile(
                        state.profile.copyWith(
                          schoolName: _schoolCtrl.text.trim(),
                          administration: _adminCtrl.text.trim(),
                          directorate: _dirCtrl.text.trim(),
                          principalName: _principalCtrl.text.trim(),
                          controlHeadName: _controlHeadCtrl.text.trim(),
                        ),
                        user?.fullName ?? 'النظام',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تم حفظ التغييرات وتسجيلها في سجل التغييرات.'),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                    },
                    icon: const Icon(Icons.save_outlined, size: 17),
                    label: const Text('حفظ التغييرات'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tabs bar
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: context.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: context.borderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(_tabs.length, (i) {
                        final selected = _tabIndex == i;
                        return InkWell(
                          onTap: () => setState(() => _tabIndex = i),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? context.surfaceAltColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _tabs[i],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: selected ? context.textPrimary : context.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'آخر تعديل: ${formatArabicDate(state.lastSavedAt)} • ${user?.fullName ?? ''}',
                    style: TextStyle(fontSize: 12, color: context.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              if (_tabIndex == 0 || _tabIndex == 1)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subjects & max scores (58%)
                    Expanded(
                      flex: 58,
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'المواد والدرجات العظمى',
                                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textPrimary),
                                ),
                                OutlinedButton.icon(
                                  onPressed: canEdit ? () => _showAddSubjectDialog(context) : null,
                                  icon: const Icon(Icons.add_rounded, size: 17),
                                  label: const Text('إضافة مادة'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(
                              color: context.surfaceAltColor,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              child: Row(
                                children: [
                                  SizedBox(width: 28, child: _th(context, '#')),
                                  Expanded(flex: 3, child: _th(context, 'المادة')),
                                  SizedBox(width: 68, child: _th(context, 'العظمى', center: true)),
                                  SizedBox(width: 68, child: _th(context, 'النجاح', center: true)),
                                  SizedBox(width: 82, child: _th(context, 'تضاف للمجموع', center: true)),
                                  SizedBox(width: 64, child: _th(context, 'مفعّلة', center: true)),
                                ],
                              ),
                            ),
                            for (int i = 0; i < state.subjects.length; i++)
                              Builder(builder: (_) {
                                final s = state.subjects[i];
                                return Column(
                                  children: [
                                    const Divider(height: 1),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      child: Row(
                                        children: [
                                          SizedBox(width: 28, child: Text('${i + 1}', style: TextStyle(color: context.textSecondary, fontSize: 12))),
                                          Expanded(
                                            flex: 3,
                                            child: Text(s.name, style: TextStyle(fontWeight: FontWeight.w600, color: context.textPrimary, fontSize: 13)),
                                          ),
                                          SizedBox(
                                            width: 68,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(vertical: 5),
                                              decoration: BoxDecoration(
                                                border: Border.all(color: context.borderColor),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                formatNum(s.maxScore),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary, fontSize: 12.5),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 68,
                                            child: Container(
                                              margin: const EdgeInsets.symmetric(horizontal: 4),
                                              padding: const EdgeInsets.symmetric(vertical: 5),
                                              decoration: BoxDecoration(
                                                border: Border.all(color: context.borderColor),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                formatNum(s.passScore),
                                                textAlign: TextAlign.center,
                                                style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary, fontSize: 12.5),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 82,
                                            child: Switch(
                                              value: s.includeInTotal,
                                              activeThumbColor: AppColors.primary,
                                              onChanged: canEdit
                                                  ? (v) => cubit.updateSubject(
                                                        s.copyWith(includeInTotal: v),
                                                        user?.fullName ?? 'النظام',
                                                      )
                                                  : null,
                                            ),
                                          ),
                                          SizedBox(
                                            width: 64,
                                            child: Switch(
                                              value: s.isEnabled,
                                              activeThumbColor: AppColors.primary,
                                              onChanged: canEdit
                                                  ? (v) => cubit.updateSubject(
                                                        s.copyWith(isEnabled: v),
                                                        user?.fullName ?? 'النظام',
                                                      )
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${state.subjects.length} مواد • المجموع الكلي ${formatNum(maxTotal)} درجة',
                                  style: TextStyle(fontSize: 12.5, color: context.textSecondary, fontWeight: FontWeight.w600),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: context.surfaceAltColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'العام الدراسي ${state.profile.academicYear}',
                                    style: TextStyle(fontSize: 11.5, color: context.textPrimary, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Roles matrix & School info (42%)
                    Expanded(
                      flex: 42,
                      child: Column(
                        children: [
                          SectionCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('صلاحيات المستخدمين', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textPrimary)),
                                    Text('4 أدوار', style: TextStyle(fontSize: 12, color: context.textSecondary)),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                _roleRow(context, 'مدير الكنترول', 'كل الصلاحيات', [true, true, true, true, true]),
                                _roleRow(context, 'مدير المدرسة', 'اعتماد فقط', [false, false, true, true, false]),
                                _roleRow(context, 'مراجع', 'مراجعة ومطابقة', [false, false, false, true, false]),
                                _roleRow(context, 'مدخل بيانات', 'رصد فقط', [true, false, false, false, false]),
                                _roleRow(context, 'معلم المادة', 'ورقي فقط (لا يدخل)', [false, false, false, false, false]),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: context.surfaceAltColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'بعد اعتماد درجات مادة، لا يمكن تعديلها إلا بصلاحية مدير الكنترول مع فتح نسخة جديدة، ويُسجّل كل تعديل باسم المستخدم ووقته.',
                                    style: TextStyle(fontSize: 11.5, color: context.textSecondary, height: 1.5),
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
                                Text('بيانات المدرسة', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textPrimary)),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(child: TextField(controller: _schoolCtrl, decoration: const InputDecoration(labelText: 'اسم المدرسة', isDense: true))),
                                    const SizedBox(width: 10),
                                    Expanded(child: TextField(controller: _adminCtrl, decoration: const InputDecoration(labelText: 'الإدارة التعليمية', isDense: true))),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(child: TextField(controller: _principalCtrl, decoration: const InputDecoration(labelText: 'مدير المدرسة', isDense: true))),
                                    const SizedBox(width: 10),
                                    Expanded(child: TextField(controller: _controlHeadCtrl, decoration: const InputDecoration(labelText: 'مدير الكنترول', isDense: true))),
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

              if (_tabIndex == 2)
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('بيانات المدرسة الرسمية للطباعة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary)),
                      const SizedBox(height: 16),
                      TextField(controller: _dirCtrl, decoration: const InputDecoration(labelText: 'المديرية التعليمية')),
                      const SizedBox(height: 12),
                      TextField(controller: _adminCtrl, decoration: const InputDecoration(labelText: 'الإدارة التعليمية')),
                      const SizedBox(height: 12),
                      TextField(controller: _schoolCtrl, decoration: const InputDecoration(labelText: 'اسم المدرسة')),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: _principalCtrl, decoration: const InputDecoration(labelText: 'مدير المدرسة'))),
                          const SizedBox(width: 12),
                          Expanded(child: TextField(controller: _controlHeadCtrl, decoration: const InputDecoration(labelText: 'رئيس/مدير الكنترول'))),
                        ],
                      ),
                    ],
                  ),
                ),

              if (_tabIndex == 3)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Theme (Dark / White - Sun mode) selector!
                    Expanded(
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('المظهر (وضع النهار / الوضع الداكن)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary)),
                            const SizedBox(height: 6),
                            Text('اختر الوضع الأنسب لإضاءة غرفة الكنترول.', style: TextStyle(fontSize: 12.5, color: context.textSecondary)),
                            const SizedBox(height: 18),
                            BlocBuilder<ThemeCubit, ThemeMode>(
                              builder: (context, mode) {
                                final isDark = mode == ThemeMode.dark;
                                return Row(
                                  children: [
                                    Expanded(
                                      child: _themeOptionCard(
                                        context,
                                        title: 'وضع النهار (فاتح)',
                                        subtitle: 'خلفية بيضاء واضحة للطباعة والمراجعة النهارية',
                                        icon: Icons.wb_sunny_rounded,
                                        iconColor: const Color(0xFFF59E0B),
                                        selected: !isDark,
                                        onTap: () => context.read<ThemeCubit>().setMode(ThemeMode.light),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _themeOptionCard(
                                        context,
                                        title: 'الوضع الداكن (أسود)',
                                        subtitle: 'مريح للعين أثناء ساعات الرصد الطويلة',
                                        icon: Icons.dark_mode_rounded,
                                        iconColor: const Color(0xFF60A5FA),
                                        selected: isDark,
                                        onTap: () => context.read<ThemeCubit>().setMode(ThemeMode.dark),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Elements weighting snapshot
                    Expanded(
                      child: SectionCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('عناصر الدرجة الستة وأوزانها', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary)),
                            const SizedBox(height: 6),
                            Text(
                              'المعادلة: (الدرجة الخام ÷ الدرجة العظمى للعنصر) × وزن العنصر',
                              style: TextStyle(fontSize: 12, color: context.textSecondary),
                            ),
                            const SizedBox(height: 14),
                            for (final el in state.rules.elements)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(el.name, style: TextStyle(fontWeight: FontWeight.w600, color: context.textPrimary)),
                                    ),
                                    Text('العظمى: ${formatNum(el.maxScore)}', style: TextStyle(color: context.textSecondary, fontSize: 12.5)),
                                    const SizedBox(width: 16),
                                    StatusBadge(
                                      label: '${formatNum(el.weightPercent)}%',
                                      color: AppColors.primary,
                                      background: context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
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
            ],
          ),
        );
      },
    );
  }

  Widget _themeOptionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? (context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight)
              : context.surfaceAltColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : context.borderColor,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: iconColor, size: 28),
                if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 20),
              ],
            ),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: context.textPrimary)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(fontSize: 11.5, color: context.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _th(BuildContext context, String label, {bool center = false}) {
    return Text(
      label,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: context.textSecondary),
    );
  }

  Widget _roleRow(BuildContext context, String role, String sub, List<bool> perms) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(role, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: context.textPrimary)),
                Text(sub, style: TextStyle(fontSize: 11, color: context.textSecondary)),
              ],
            ),
          ),
          for (final p in perms)
            Expanded(
              child: Center(
                child: Icon(
                  p ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                  size: 18,
                  color: p ? AppColors.primary : context.borderColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
