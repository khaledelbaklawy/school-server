import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/arabic_utils.dart';
import '../../engine/calculation_engine.dart';
import '../../state/control_cubit.dart';
import '../widgets/common_widgets.dart';

class PrintingScreen extends StatefulWidget {
  const PrintingScreen({super.key});

  @override
  State<PrintingScreen> createState() => _PrintingScreenState();
}

class _PrintingScreenState extends State<PrintingScreen> {
  String _docType = 'بيان درجات';
  bool _showSignatures = true;
  bool _showStamp = true;
  bool _showAbsence = false;
  int _copies = 1;
  String? _selectedStudentId;

  String _qrSignature(ControlState state, StudentComputedResult r) {
    final payload =
        '${state.profile.schoolName}|${state.profile.academicYear}|v${state.approvalVersion}|${r.student.seatNumber}|${formatNum(r.totalScore)}';
    final digest = sha256.convert(utf8.encode(payload)).toString().substring(0, 12);
    return 'RASD|$payload|$digest';
  }

  Future<void> _printOfficialPdf(
    BuildContext context,
    ControlState state,
    StudentComputedResult result,
  ) async {
    final cls = state.classById(result.student.classId);
    final regularData = await rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf');
    final fontRegular = pw.Font.ttf(regularData);
    final fontBold = pw.Font.ttf(boldData);

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: fontRegular, bold: fontBold),
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context ctx) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(18),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey700, width: 1.5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('رقم البيان: 2026 / أ / ${result.student.seatNumber.padLeft(4, '0')}', style: const pw.TextStyle(fontSize: 9)),
                    pw.Text('صفحة 1 من 1', style: const pw.TextStyle(fontSize: 9)),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Center(child: pw.Text('بسم الله الرحمن الرحيم', style: const pw.TextStyle(fontSize: 11))),
                pw.Center(child: pw.Text('جمهورية مصر العربية - وزارة التربية والتعليم', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold))),
                pw.Center(child: pw.Text('${state.profile.directorate} — ${state.profile.administration}', style: const pw.TextStyle(fontSize: 10))),
                pw.Center(child: pw.Text(state.profile.schoolName, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold))),
                pw.SizedBox(height: 10),
                pw.Center(
                  child: pw.Text(
                    '$_docType ${state.profile.termName}',
                    style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.SizedBox(height: 14),
                pw.Divider(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('اسم الطالب: ${result.student.fullName}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                    pw.Text('رقم الجلوس: ${result.student.seatNumber}', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.SizedBox(height: 6),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('الصف: ${cls?.gradeLevel ?? ''}  |  الفصل: ${cls?.code ?? ''}', style: const pw.TextStyle(fontSize: 10)),
                    pw.Text('تاريخ الميلاد: ${result.student.birthDate}', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.SizedBox(height: 14),
                pw.TableHelper.fromTextArray(
                  headers: ['المادة', 'العظمى', 'النجاح', 'الدرجة المحصلة'],
                  data: [
                    ...result.subjectResults.map((sr) => [
                          sr.subject.includeInTotal ? sr.subject.name : '${sr.subject.name} (لا تضاف)',
                          formatNum(sr.subject.maxScore),
                          formatNum(sr.subject.passScore),
                          sr.score == null ? '—' : formatNum(sr.score!),
                        ]),
                    [
                      'المجموع الكلي',
                      formatNum(result.maxTotalScore),
                      formatNum(result.maxTotalScore * state.rules.passRatio),
                      formatNum(result.totalScore),
                    ],
                  ],
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                  cellStyle: const pw.TextStyle(fontSize: 10),
                  cellAlignment: pw.Alignment.center,
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
                ),
                pw.SizedBox(height: 14),
                pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('النتيجة: ${result.status.label}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
                      pw.Text(
                        'المجموع ${formatNum(result.totalScore)} من ${formatNum(result.maxTotalScore)} • النسبة ${result.percentage.toStringAsFixed(1)}% • التقدير ${result.gradeLabel}',
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                if (_showAbsence) ...[
                  pw.SizedBox(height: 8),
                  pw.Text('أيام الغياب: ${result.student.absenceDays} يوم • السلوك: ${result.student.behaviorRating}', style: const pw.TextStyle(fontSize: 10)),
                ],
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    if (_showSignatures) ...[
                      pw.Column(children: [
                        pw.Text(cls?.advisorName ?? 'رائدة الفصل', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                        pw.Text('رائدة الفصل', style: const pw.TextStyle(fontSize: 9)),
                      ]),
                      pw.Column(children: [
                        pw.Text(state.profile.controlHeadName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                        pw.Text('مدير الكنترول', style: const pw.TextStyle(fontSize: 9)),
                      ]),
                      pw.Column(children: [
                        pw.Text(state.profile.principalName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                        pw.Text('مدير المدرسة', style: const pw.TextStyle(fontSize: 9)),
                      ]),
                    ],
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: _qrSignature(state, result),
                      width: 56,
                      height: 56,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ControlCubit, ControlState>(
      builder: (context, state) {
        final cubit = context.read<ControlCubit>();
        final classStudents = state.computedResults
            .where((r) => r.student.classId == state.selectedClassId)
            .toList();
        final activeId = _selectedStudentId ??
            state.selectedStudentId ??
            (classStudents.isNotEmpty ? classStudents.first.student.id : null);
        final activeResult = classStudents.where((r) => r.student.id == activeId).firstOrNull ??
            (classStudents.isNotEmpty ? classStudents.first : state.computedResults.first);
        final cls = state.classById(activeResult.student.classId);
        final qrData = _qrSignature(state, activeResult);

        return Padding(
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
                          'الطباعة والشهادات',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: context.textPrimary,
                          ),
                        ),
                        Text(
                          '$_docType رسمي جاهز للطباعة • مقاس A4 • مزوّد برمز QR للتحقق الرقمي',
                          style: TextStyle(fontSize: 12.5, color: context.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _printOfficialPdf(context, state, activeResult),
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: const Text('تصدير PDF'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => _printOfficialPdf(context, state, activeResult),
                    icon: const Icon(Icons.print_outlined, size: 17),
                    label: const Text('طباعة'),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Settings sidebar (30%)
                    SizedBox(
                      width: 320,
                      child: SectionCard(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'إعدادات الطباعة',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: context.textPrimary),
                              ),
                              const SizedBox(height: 18),
                              _labeledDropdown<String>(
                                context,
                                'نوع المستند',
                                _docType,
                                const ['بيان درجات', 'شهادة طالب', 'كشف فصل', 'بطاقة رقم جلوس'],
                                (v) => setState(() => _docType = v),
                              ),
                              const SizedBox(height: 14),
                              _labeledDropdown<String>(
                                context,
                                'الفصل',
                                state.selectedClassId,
                                state.classes.map((c) => c.id).toList(),
                                (v) {
                                  cubit.selectClass(v);
                                  setState(() => _selectedStudentId = null);
                                },
                                labelBuilder: (id) => 'فصل ${state.classById(id)?.code ?? id}',
                              ),
                              const SizedBox(height: 14),
                              _labeledDropdown<String>(
                                context,
                                'الطالب',
                                activeResult.student.id,
                                classStudents.map((r) => r.student.id).toList(),
                                (v) => setState(() => _selectedStudentId = v),
                                labelBuilder: (id) =>
                                    classStudents.where((r) => r.student.id == id).firstOrNull?.student.fullName ?? id,
                              ),
                              const SizedBox(height: 14),
                              _labeledDropdown<int>(
                                context,
                                'عدد النسخ',
                                _copies,
                                const [1, 2, 3, 5],
                                (v) => setState(() => _copies = v),
                                labelBuilder: (n) => '$n',
                              ),
                              const Divider(height: 28),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('إظهار التوقيعات', style: TextStyle(fontSize: 13.5, color: context.textPrimary)),
                                value: _showSignatures,
                                activeThumbColor: AppColors.primary,
                                onChanged: (v) => setState(() => _showSignatures = v),
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('إظهار ختم المدرسة', style: TextStyle(fontSize: 13.5, color: context.textPrimary)),
                                value: _showStamp,
                                activeThumbColor: AppColors.primary,
                                onChanged: (v) => setState(() => _showStamp = v),
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text('إظهار أيام الغياب', style: TextStyle(fontSize: 13.5, color: context.textPrimary)),
                                value: _showAbsence,
                                activeThumbColor: AppColors.primary,
                                onChanged: (v) => setState(() => _showAbsence = v),
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton.icon(
                                onPressed: () => _printOfficialPdf(context, state, activeResult),
                                icon: const Icon(Icons.print_outlined, size: 18),
                                label: const Text('طباعة المستند'),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton(
                                onPressed: () => _printOfficialPdf(context, state, activeResult),
                                child: Text('طباعة الفصل كامل (${classStudents.length})'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),

                    // A4 paper live preview (always crisp white paper!)
                    Expanded(
                      child: SingleChildScrollView(
                        child: Center(
                          child: Container(
                            width: 680,
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCBD5E1)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'رقم البيان: 2026 / أ / ${activeResult.student.seatNumber.padLeft(4, '0')}',
                                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                    ),
                                    const Text(
                                      'صفحة 1 من 1',
                                      style: TextStyle(color: Color(0xFF64748B), fontSize: 11),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                const Text('بسم الله الرحمن الرحيم', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF0F172A), fontSize: 13)),
                                const Text('جمهورية مصر العربية', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 13)),
                                const Text('وزارة التربية والتعليم', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF334155), fontSize: 12)),
                                Text('${state.profile.directorate} — ${state.profile.administration}', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF334155), fontSize: 12)),
                                Text(state.profile.schoolName, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 15)),
                                const SizedBox(height: 14),
                                Text(
                                  '$_docType ${state.profile.termName}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 20),
                                ),
                                const Divider(height: 28, color: Color(0xFFCBD5E1)),
                                Row(
                                  children: [
                                    Expanded(child: _paperMeta('اسم الطالب', activeResult.student.fullName)),
                                    Expanded(child: _paperMeta('رقم الجلوس', activeResult.student.seatNumber)),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(child: _paperMeta('الصف', cls?.gradeLevel ?? '')),
                                    Expanded(child: _paperMeta('الفصل', cls?.code ?? '')),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(child: _paperMeta('العام الدراسي', state.profile.academicYear)),
                                    Expanded(child: _paperMeta('تاريخ الميلاد', activeResult.student.birthDate)),
                                  ],
                                ),
                                const SizedBox(height: 18),
                                // Official marks table
                                Table(
                                  border: TableBorder.all(color: const Color(0xFF94A3B8)),
                                  columnWidths: const {
                                    0: FlexColumnWidth(3),
                                    1: FlexColumnWidth(1.3),
                                    2: FlexColumnWidth(1.3),
                                    3: FlexColumnWidth(1.5),
                                  },
                                  children: [
                                    TableRow(
                                      decoration: const BoxDecoration(color: Color(0xFFF1F5F9)),
                                      children: [
                                        _paperCell('المادة', bold: true),
                                        _paperCell('الدرجة العظمى', bold: true),
                                        _paperCell('درجة النجاح', bold: true),
                                        _paperCell('الدرجة المحصلة', bold: true),
                                      ],
                                    ),
                                    for (final sr in activeResult.subjectResults)
                                      TableRow(
                                        children: [
                                          _paperCell(sr.subject.name, alignStart: true, muted: !sr.subject.includeInTotal),
                                          _paperCell(formatNum(sr.subject.maxScore), muted: !sr.subject.includeInTotal),
                                          _paperCell(formatNum(sr.subject.passScore), muted: !sr.subject.includeInTotal),
                                          _paperCell(
                                            sr.score == null ? '—' : formatNum(sr.score!),
                                            bold: true,
                                            muted: !sr.subject.includeInTotal,
                                          ),
                                        ],
                                      ),
                                    TableRow(
                                      decoration: const BoxDecoration(color: Color(0xFFF8FAFC)),
                                      children: [
                                        _paperCell('المجموع الكلي', bold: true, alignStart: true),
                                        _paperCell(formatNum(activeResult.maxTotalScore), bold: true),
                                        _paperCell(formatNum(activeResult.maxTotalScore * state.rules.passRatio), bold: true),
                                        _paperCell(formatNum(activeResult.totalScore), bold: true),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    border: Border.all(color: const Color(0xFFCBD5E1)),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        'النتيجة  ${activeResult.status.label}',
                                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13.5),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'المجموع ${formatNum(activeResult.totalScore)} من ${formatNum(activeResult.maxTotalScore)} • النسبة ${activeResult.percentage.toStringAsFixed(1)}% • التقدير ${activeResult.gradeLabel} • ترتيب ${activeResult.classRank > 0 ? activeResult.classRank : "-"}',
                                        style: const TextStyle(color: Color(0xFF334155), fontSize: 11.5),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_showAbsence) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'أيام الغياب: ${activeResult.student.absenceDays} يوم • السلوك والمواظبة: ${activeResult.student.behaviorRating}',
                                    style: const TextStyle(color: Color(0xFF334155), fontSize: 12),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                const Text(
                                  'التربية الدينية والحاسب الآلي لا تضافان إلى المجموع — هذه الشهادة لا تُعتمد إلا بختم المدرسة وتوقيع مدير الكنترول',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Color(0xFF64748B), fontSize: 10.5),
                                ),
                                const SizedBox(height: 22),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    if (_showSignatures) ...[
                                      _sigBlock(cls?.advisorName ?? 'رائدة الفصل', 'رائدة الفصل'),
                                      _sigBlock(state.profile.controlHeadName, 'مدير الكنترول'),
                                      _sigBlock(state.profile.principalName, 'مدير المدرسة'),
                                    ],
                                    if (_showStamp)
                                      Container(
                                        width: 82,
                                        height: 82,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: AppColors.primary.withValues(alpha: 0.65), width: 1.8),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'ختم المدرسة\n${state.profile.schoolName}',
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(color: AppColors.primary, fontSize: 8.5, fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                    Column(
                                      children: [
                                        QrImageView(
                                          data: qrData,
                                          size: 68,
                                          backgroundColor: Colors.white,
                                        ),
                                        const Text(
                                          'تحقق رقمي QR',
                                          style: TextStyle(color: Color(0xFF64748B), fontSize: 8.5),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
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

  Widget _labeledDropdown<T>(
    BuildContext context,
    String label,
    T value,
    List<T> items,
    ValueChanged<T> onChanged, {
    String Function(T)? labelBuilder,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: TextStyle(fontSize: 13, color: context.textSecondary, fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: DropdownButtonFormField<T>(
            initialValue: value,
            isExpanded: true,
            decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
            items: items
                .map((e) => DropdownMenuItem<T>(
                      value: e,
                      child: Text(
                        labelBuilder != null ? labelBuilder(e) : e.toString(),
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ),
      ],
    );
  }

  Widget _paperMeta(String label, String value) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: AppTheme.fontFamily, fontSize: 12.5),
        children: [
          TextSpan(text: '$label: ', style: const TextStyle(color: Color(0xFF64748B))),
          TextSpan(text: value, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _paperCell(String text, {bool bold = false, bool alignStart = false, bool muted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        text,
        textAlign: alignStart ? TextAlign.start : TextAlign.center,
        style: TextStyle(
          color: muted ? const Color(0xFF64748B) : const Color(0xFF0F172A),
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _sigBlock(String name, String role) {
    return Column(
      children: [
        Text(name, style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 12)),
        const SizedBox(height: 4),
        Container(width: 90, height: 1, color: const Color(0xFF94A3B8)),
        const SizedBox(height: 4),
        Text(role, style: const TextStyle(color: Color(0xFF64748B), fontSize: 10.5)),
      ],
    );
  }
}
