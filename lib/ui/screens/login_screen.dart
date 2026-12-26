import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../state/auth_cubit.dart';
import '../widgets/theme_toggle_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController(text: 's.abdelaal@talkha-sec.edu.eg');
  final _passController = TextEditingController(text: '123456');
  bool _obscure = true;
  bool _remember = false;

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().login(_userController.text, _passController.text);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Scaffold(
      body: Row(
        children: [
          // Right side in RTL: Branding & live grid preview panel
          Expanded(
            flex: 52,
            child: Container(
              color: context.sidebarColor,
              padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'رصد',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            'نظام كنترول ونتائج المدارس الحكومية',
                            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'كنترول المدرسة كله\nفي شاشة واحدة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'رصد الدرجات بنفس سهولة الجداول، حساب فوري للمجموع والتقدير مع كل رقم تكتبه،\nوكشوف النتيجة والشهادات جاهزة للطباعة بدون إنترنت.',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 14.5,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Preview card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.28),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                CircleAvatar(radius: 4, backgroundColor: AppColors.primary),
                                SizedBox(width: 8),
                                Text(
                                  'رصد درجات — فصل 1/1',
                                  style: TextStyle(
                                    color: AppColors.lightTextPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.successSoftLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'حفظ تلقائي',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22, color: AppColors.lightBorder),
                        _previewRow('محمد عبد الرحمن حسن', '36', '38', '189', 'جيد جدا', AppColors.success, AppColors.successSoftLight),
                        _previewRow('مصطفى سامي فتحي', '35', '37', '194', 'جيد جدا', AppColors.success, AppColors.successSoftLight, highlight: true),
                        _previewRow('كريم وليد رمضان', '24', '18', '114', 'مقبول', AppColors.warning, AppColors.warningSoftLight),
                        _previewRow('أحمد طارق السيد', '33', '29', '161', 'جيد', AppColors.info, AppColors.infoSoftLight),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.dangerSoftLight,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'تنبيه فوري: درجة أكبر من العظمى',
                                style: TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Text(
                              'تم الحفظ 12:34',
                              style: TextStyle(color: AppColors.lightTextSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _featureChip(Icons.check_rounded, 'حساب فوري للمجموع'),
                      _featureChip(Icons.keyboard_rounded, 'إدخال كامل بالكيبورد'),
                      _featureChip(Icons.print_rounded, 'كشوف وشهادات رسمية'),
                      _featureChip(Icons.verified_user_outlined, 'صلاحيات وسجل تعديلات'),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'مديرية التربية والتعليم بالدقهلية  •  إدارة طلخا التعليمية',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          // Left side in RTL: Login form
          Expanded(
            flex: 48,
            child: Container(
              color: isDark ? AppColors.darkBackground : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 32),
              child: Column(
                children: [
                  const Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: ThemeToggleButton(),
                  ),
                  const Spacer(),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, auth) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.successSoftDark : AppColors.successSoftLight,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.shield_outlined, size: 15, color: AppColors.primary),
                                    SizedBox(width: 6),
                                    Text(
                                      'بوابة الكنترول',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'تسجيل الدخول',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'أدخل بيانات حسابك المدرسي للوصول إلى كنترول الفصل الدراسي الأول.',
                              style: TextStyle(fontSize: 13.5, color: context.textSecondary),
                            ),
                            const SizedBox(height: 28),
                            Text(
                              'اسم المستخدم',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _userController,
                              textDirection: TextDirection.ltr,
                              onSubmitted: (_) => _submit(),
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                                hintText: 's.abdelaal@talkha-sec.edu.eg',
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'كلمة المرور',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: context.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _passController,
                              obscureText: _obscure,
                              textDirection: TextDirection.ltr,
                              onSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                  icon: Icon(
                                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Checkbox(
                                  value: _remember,
                                  activeColor: AppColors.primary,
                                  onChanged: (v) => setState(() => _remember = v ?? false),
                                ),
                                Expanded(
                                  child: Text(
                                    'تذكرني على هذا الجهاز',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 13, color: context.textSecondary),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('لاستعادة كلمة المرور، تواصل مع مدير الكنترول أو استخدم مفتاح الاستعادة.'),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'نسيت كلمة المرور؟',
                                    style: TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (auth.errorMessage != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.dangerSoftDark : AppColors.dangerSoftLight,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.4)),
                                ),
                                child: Text(
                                  auth.errorMessage!,
                                  style: const TextStyle(color: AppColors.danger, fontSize: 12.5, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 48,
                              child: ElevatedButton.icon(
                                onPressed: _submit,
                                icon: const Icon(Icons.login_rounded, size: 18),
                                label: const Text('دخول إلى النظام'),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: Divider(color: context.borderColor)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text('أو', style: TextStyle(color: context.textSecondary, fontSize: 12)),
                                ),
                                Expanded(child: Divider(color: context.borderColor)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: () => context.read<AuthCubit>().loginAsReviewerQuick(),
                                icon: const Icon(Icons.description_outlined, size: 18),
                                label: const Text('الدخول بحساب مراجع (عرض فقط)'),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: context.surfaceAltColor,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: context.borderColor),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.verified_user_outlined, size: 16, color: context.textSecondary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'الدخول مسجّل. كل تعديل على الدرجات يُحفظ باسم المستخدم ووقت التعديل، ولا يمكن تعديل مادة بعد اعتمادها إلا بصلاحية مدير الكنترول.',
                                      style: TextStyle(color: context.textSecondary, fontSize: 11.5, height: 1.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '© 2026 رصد — يعمل بدون إنترنت بالكامل • الإصدار 1.0',
                    style: TextStyle(color: context.textSecondary, fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _previewRow(
    String name,
    String ar,
    String math,
    String total,
    String grade,
    Color badgeColor,
    Color badgeBg, {
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              name,
              style: const TextStyle(color: AppColors.lightTextPrimary, fontSize: 12.5, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(ar, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.lightTextPrimary, fontSize: 12.5)),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 2),
              decoration: highlight
                  ? BoxDecoration(
                      border: Border.all(color: AppColors.primary, width: 1.5),
                      borderRadius: BorderRadius.circular(6),
                    )
                  : null,
              child: Text(
                math,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.lightTextPrimary,
                  fontSize: 12.5,
                  fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              total,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.primary, fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
          SizedBox(
            width: 68,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
              child: Text(
                grade,
                textAlign: TextAlign.center,
                style: TextStyle(color: badgeColor, fontSize: 10.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureChip(IconData icon, String label) {
    return Container(
      width: 220,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.primaryLight),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
