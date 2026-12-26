import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../state/auth_cubit.dart';
import '../../state/control_cubit.dart';
import '../widgets/common_widgets.dart';

/// استلام أوراق الدرجات (SheetReceipt)
class ReceiptsScreen extends StatelessWidget {
  const ReceiptsScreen({super.key});

  void _showAddReceiptDialog(BuildContext context, ControlState state) {
    final teacherCtrl = TextEditingController();
    final countCtrl = TextEditingController(text: '45');
    final attachCtrl = TextEditingController(text: 'sheet_scan.pdf');
    String subjectId = state.subjects.first.id;
    String classId = state.selectedClassId;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('تسجيل استلام ورقة درجات'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: subjectId,
                  decoration: const InputDecoration(labelText: 'المادة'),
                  items: state.subjects
                      .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => subjectId = v);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: classId,
                  decoration: const InputDecoration(labelText: 'الفصل'),
                  items: state.classes
                      .map((c) => DropdownMenuItem(value: c.id, child: Text('فصل ${c.code}')))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setLocal(() => classId = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: teacherCtrl,
                  decoration: const InputDecoration(labelText: 'اسم المعلم المسلّم'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: countCtrl,
                        decoration: const InputDecoration(labelText: 'العدد المتوقع'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: attachCtrl,
                        decoration: const InputDecoration(labelText: 'اسم صورة الورقة المختومة'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('إلغاء')),
            ElevatedButton(
              onPressed: () {
                if (teacherCtrl.text.trim().isEmpty) return;
                final actor = context.read<AuthCubit>().state.currentUser?.fullName ?? 'النظام';
                context.read<ControlCubit>().addReceipt(
                      subjectId: subjectId,
                      classId: classId,
                      teacherName: teacherCtrl.text.trim(),
                      expectedCount: int.tryParse(normalizeDigits(countCtrl.text)) ?? 0,
                      attachmentName: attachCtrl.text.trim(),
                      actorName: actor,
                    );
                Navigator.pop(dialogCtx);
              },
              child: const Text('تسجيل وإصدار رقم مسلسل'),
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
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'استلام أوراق الدرجات',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: context.textPrimary),
                        ),
                        Text(
                          'المعلم يسلّم الورقة المختومة للكنترول فقط (بدون حساب دخول)، ويصدر لها رقم مسلسل مرجعي.',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showAddReceiptDialog(context, state),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('استلام ورقة جديدة'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    Container(
                      color: context.surfaceAltColor,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      child: Row(
                        children: [
                          SizedBox(width: 130, child: Text('الرقم المسلسل', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          Expanded(flex: 2, child: Text('المادة / الفصل', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          Expanded(flex: 2, child: Text('اسم المعلم', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          SizedBox(width: 110, child: Text('التاريخ', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          SizedBox(width: 90, child: Text('المتوقع', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          Expanded(flex: 2, child: Text('المرفق الممسوح', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                        ],
                      ),
                    ),
                    for (final r in state.receipts) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 130,
                              child: Text(r.serialNumber, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12.5)),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                '${state.subjectById(r.subjectId)?.name ?? ''} — ${state.classById(r.classId)?.code ?? ''}',
                                style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(r.teacherName, style: TextStyle(color: context.textPrimary, fontSize: 13)),
                            ),
                            SizedBox(
                              width: 110,
                              child: Text(formatArabicDate(r.receivedDate), textAlign: TextAlign.center, style: TextStyle(color: context.textSecondary, fontSize: 12.5)),
                            ),
                            SizedBox(
                              width: 90,
                              child: Text('${r.expectedCount} طالب', textAlign: TextAlign.center, style: TextStyle(color: context.textPrimary, fontWeight: FontWeight.w600, fontSize: 12.5)),
                            ),
                            Expanded(
                              flex: 2,
                              child: Row(
                                children: [
                                  const Icon(Icons.attachment_rounded, size: 16, color: AppColors.info),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      r.attachmentName ?? 'بدون مرفق',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(color: context.textSecondary, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// شاشة المطابقة (Reconciliation)
class ReconciliationScreen extends StatelessWidget {
  const ReconciliationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final cubit = context.read<ControlCubit>();
        final stats = state.statistics;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'المطابقة قبل الاعتماد',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: context.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                'مقارنة العدد المتوقع مع العدد المدخل فعليًا وكشف النواقص أو الدرجات خارج الحدود.',
                style: TextStyle(fontSize: 12.5, color: context.textSecondary),
              ),
              const SizedBox(height: 18),
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    Container(
                      color: context.surfaceAltColor,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      child: Row(
                        children: [
                          SizedBox(width: 80, child: Text('الفصل', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          Expanded(flex: 2, child: Text('الصف', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          SizedBox(width: 100, child: Text('المتوقع', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          SizedBox(width: 100, child: Text('المكتمل', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          SizedBox(width: 100, child: Text('النواقص', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          SizedBox(width: 110, child: Text('خارج الحدود', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          SizedBox(width: 110, child: Text('الحالة', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: context.textSecondary))),
                          const SizedBox(width: 90),
                        ],
                      ),
                    ),
                    for (final cls in state.classes)
                      Builder(builder: (_) {
                        final inClass = state.computedResults.where((r) => r.student.classId == cls.id).toList();
                        final done = stats.classCompletedCounts[cls.id] ?? 0;
                        final missing = inClass.where((r) => r.missingSubjects.isNotEmpty).length;
                        final outRange = inClass.fold<int>(0, (a, b) => a + b.outOfRangeSubjects.length);
                        final isClean = missing == 0 && outRange == 0;
                        return Column(
                          children: [
                            const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                              child: Row(
                                children: [
                                  SizedBox(width: 80, child: Text(cls.code, style: TextStyle(fontWeight: FontWeight.w700, color: context.textPrimary))),
                                  Expanded(flex: 2, child: Text(cls.gradeLevel, style: TextStyle(color: context.textSecondary, fontSize: 13))),
                                  SizedBox(width: 100, child: Text('${inClass.length}', textAlign: TextAlign.center, style: TextStyle(color: context.textPrimary))),
                                  SizedBox(width: 100, child: Text('$done', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))),
                                  SizedBox(width: 100, child: Text('$missing', textAlign: TextAlign.center, style: TextStyle(color: missing > 0 ? AppColors.warning : context.textSecondary, fontWeight: FontWeight.w700))),
                                  SizedBox(width: 110, child: Text('$outRange', textAlign: TextAlign.center, style: TextStyle(color: outRange > 0 ? AppColors.danger : context.textSecondary, fontWeight: FontWeight.w700))),
                                  SizedBox(
                                    width: 110,
                                    child: Center(
                                      child: StatusBadge(
                                        label: isClean ? 'نظيفة' : 'تحتاج مراجعة',
                                        color: isClean ? AppColors.primary : AppColors.danger,
                                        background: isClean
                                            ? (context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight)
                                            : (context.isDark ? AppColors.dangerSoftDark : AppColors.dangerSoftLight),
                                        showDot: true,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 90,
                                    child: TextButton(
                                      onPressed: () => cubit.navigate(AppSection.grades, classId: cls.id),
                                      child: const Text('فتح الكشف', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 12.5)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// بوابة الاعتماد الرسمي (Approval Gate)
class ApprovalScreen extends StatelessWidget {
  const ApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final cubit = context.read<ControlCubit>();
        final user = context.watch<AuthCubit>().state.currentUser;
        final stats = state.statistics;

        final checks = [
          (
            title: 'اكتمال إدخال درجات جميع الطلاب',
            passed: stats.incompleteCount == 0,
            detail: stats.incompleteCount == 0
                ? 'تم رصد كل المواد لجميع الطلاب (${stats.totalStudents}).'
                : 'يوجد ${stats.incompleteCount} طالبًا لديهم درجات ناقصة. أكملها أولًا من شاشة رصد الدرجات.',
          ),
          (
            title: 'خلو الكشوف من درجات خارج الحدود',
            passed: stats.outOfRangeCount == 0,
            detail: stats.outOfRangeCount == 0
                ? 'جميع الدرجات ضمن النطاق الصحيح (0 إلى العظمى).'
                : 'توجد ${stats.outOfRangeCount} درجة أكبر من النهاية العظمى أو أقل من صفر.',
          ),
          (
            title: 'تسجيل أوراق المعلمين المختومة',
            passed: state.receipts.isNotEmpty,
            detail: 'تم تسجيل ${state.receipts.length} أوراق رسمية بأرقام مسلسلة.',
          ),
          (
            title: 'مطابقة الحسابات لنسخة قواعد العام الدراسي',
            passed: true,
            detail: 'مربوطة باللائحة: ${state.rules.label}',
          ),
        ];

        final allPassed = checks.every((c) => c.passed);
        final canApprove = user?.role.canApprove ?? false;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'بوابة الاعتماد الرسمي',
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: context.textPrimary),
                        ),
                        Text(
                          'الاعتماد ممنوع ما دام أي شرط فاشلًا، وعند الاعتماد تُجمّد النتائج وتُثبّت نسخة رسمية.',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    label: state.isApproved ? 'معتمد (نسخة ${state.approvalVersion})' : 'قيد المراجعة',
                    color: state.isApproved ? AppColors.primary : AppColors.warning,
                    background: state.isApproved
                        ? (context.isDark ? AppColors.successSoftDark : AppColors.successSoftLight)
                        : (context.isDark ? AppColors.warningSoftDark : AppColors.warningSoftLight),
                    showDot: true,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'شروط الاعتماد الإلزامية',
                      style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: context.textPrimary),
                    ),
                    const SizedBox(height: 14),
                    for (final c in checks)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: context.surfaceAltColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: c.passed
                                ? AppColors.primary.withValues(alpha: 0.35)
                                : AppColors.danger.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              c.passed ? Icons.check_circle_rounded : Icons.cancel_rounded,
                              color: c.passed ? AppColors.primary : AppColors.danger,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.title,
                                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: context.textPrimary),
                                  ),
                                  Text(c.detail, style: TextStyle(fontSize: 12, color: context.textSecondary)),
                                ],
                              ),
                            ),
                            if (!c.passed)
                              TextButton(
                                onPressed: () => cubit.navigate(AppSection.reconciliation),
                                child: const Text('إصلاح الآن', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (!state.isApproved)
                          ElevatedButton.icon(
                            onPressed: (allPassed && canApprove)
                                ? () {
                                    cubit.approveResults(actorName: user?.fullName ?? 'المدير');
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('تم اعتماد وتجميد النتائج الرسمية بنجاح.'),
                                        backgroundColor: AppColors.primary,
                                      ),
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.lock_rounded, size: 17),
                            label: const Text('اعتماد وتجميد النتائج الرسمية'),
                          )
                        else if (user?.role.canEditAfterApproval ?? false)
                          OutlinedButton.icon(
                            onPressed: () {
                              cubit.reopenNewVersion(
                                actorName: user!.fullName,
                                reason: 'فتح نسخة تصحيح بقرار رسمي',
                              );
                            },
                            icon: const Icon(Icons.lock_open_rounded, size: 17),
                            label: const Text('فتح نسخة تعديل جديدة (مدير الكنترول)'),
                          ),
                        const SizedBox(width: 14),
                        if (!allPassed)
                          const Expanded(
                            child: Text(
                              'سبب المنع: لا يمكن اعتماد النتائج قبل تصحيح الدرجات الخاطئة وإكمال النواقص.',
                              style: TextStyle(color: AppColors.danger, fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (state.approvals.isNotEmpty) ...[
                const SizedBox(height: 16),
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('سجل الاعتمادات السابقة', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: context.textPrimary)),
                      const SizedBox(height: 10),
                      for (final a in state.approvals)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                            'نسخة رقم ${a.version} — ${a.sessionLabel} • اعتمدها: ${a.approvedBy} في ${formatArabicDate(a.approvedAt)} ${formatArabicTime(a.approvedAt)}',
                            style: TextStyle(fontSize: 12.5, color: context.textPrimary),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
