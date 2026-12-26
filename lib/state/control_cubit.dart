import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/seed_data.dart';
import '../domain/models/models.dart';
import '../engine/calculation_engine.dart';

enum AppSection {
  dashboard,
  students,
  grades,
  receipts,
  reconciliation,
  statistics,
  printing,
  approval,
  settings,
}

class _UndoAction {
  final String studentId;
  final String subjectId;
  final MarkEntry? previousEntry;

  const _UndoAction({
    required this.studentId,
    required this.subjectId,
    required this.previousEntry,
  });
}

class ControlState extends Equatable {
  final SchoolProfile profile;
  final RuleSetVersion rules;
  final ExamSessionStatus sessionStatus;
  final int approvalVersion;
  final List<SchoolClass> classes;
  final List<Subject> subjects;
  final List<Student> students;
  final Map<String, Map<String, MarkEntry>> marks;
  final List<SheetReceipt> receipts;
  final List<ApprovalRecord> approvals;
  final List<AuditLogEntry> auditLogs;
  final List<StudentComputedResult> computedResults;
  final SchoolStatistics statistics;
  final AppSection activeSection;
  final String selectedClassId;
  final String? selectedStudentId;
  final String globalSearch;
  final DateTime lastSavedAt;
  final bool canUndo;

  const ControlState({
    required this.profile,
    required this.rules,
    required this.sessionStatus,
    required this.approvalVersion,
    required this.classes,
    required this.subjects,
    required this.students,
    required this.marks,
    required this.receipts,
    required this.approvals,
    required this.auditLogs,
    required this.computedResults,
    required this.statistics,
    required this.activeSection,
    required this.selectedClassId,
    this.selectedStudentId,
    this.globalSearch = '',
    required this.lastSavedAt,
    this.canUndo = false,
  });

  bool get isApproved =>
      sessionStatus == ExamSessionStatus.approved ||
      sessionStatus == ExamSessionStatus.closed;

  StudentComputedResult? get selectedStudentResult {
    if (selectedStudentId == null) return null;
    return computedResults.where((r) => r.student.id == selectedStudentId).firstOrNull;
  }

  SchoolClass? classById(String id) => classes.where((c) => c.id == id).firstOrNull;
  Subject? subjectById(String id) => subjects.where((s) => s.id == id).firstOrNull;

  ControlState copyWith({
    SchoolProfile? profile,
    RuleSetVersion? rules,
    ExamSessionStatus? sessionStatus,
    int? approvalVersion,
    List<SchoolClass>? classes,
    List<Subject>? subjects,
    List<Student>? students,
    Map<String, Map<String, MarkEntry>>? marks,
    List<SheetReceipt>? receipts,
    List<ApprovalRecord>? approvals,
    List<AuditLogEntry>? auditLogs,
    List<StudentComputedResult>? computedResults,
    SchoolStatistics? statistics,
    AppSection? activeSection,
    String? selectedClassId,
    String? selectedStudentId,
    bool clearSelectedStudent = false,
    String? globalSearch,
    DateTime? lastSavedAt,
    bool? canUndo,
  }) {
    return ControlState(
      profile: profile ?? this.profile,
      rules: rules ?? this.rules,
      sessionStatus: sessionStatus ?? this.sessionStatus,
      approvalVersion: approvalVersion ?? this.approvalVersion,
      classes: classes ?? this.classes,
      subjects: subjects ?? this.subjects,
      students: students ?? this.students,
      marks: marks ?? this.marks,
      receipts: receipts ?? this.receipts,
      approvals: approvals ?? this.approvals,
      auditLogs: auditLogs ?? this.auditLogs,
      computedResults: computedResults ?? this.computedResults,
      statistics: statistics ?? this.statistics,
      activeSection: activeSection ?? this.activeSection,
      selectedClassId: selectedClassId ?? this.selectedClassId,
      selectedStudentId:
          clearSelectedStudent ? null : (selectedStudentId ?? this.selectedStudentId),
      globalSearch: globalSearch ?? this.globalSearch,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
      canUndo: canUndo ?? this.canUndo,
    );
  }

  @override
  List<Object?> get props => [
        profile,
        rules,
        sessionStatus,
        approvalVersion,
        classes,
        subjects,
        students,
        marks,
        receipts,
        approvals,
        auditLogs,
        computedResults,
        statistics,
        activeSection,
        selectedClassId,
        selectedStudentId,
        globalSearch,
        lastSavedAt,
        canUndo,
      ];
}

class ControlCubit extends Cubit<ControlState> {
  final CalculationEngine _engine;
  final List<_UndoAction> _undoStack = [];

  ControlCubit({CalculationEngine engine = const CalculationEngine()})
      : _engine = engine,
        super(_initialState(engine));

  static ControlState _initialState(CalculationEngine engine) {
    final profile = SeedData.defaultProfile();
    final rules = SeedData.defaultRuleSet();
    final classes = SeedData.defaultClasses();
    final subjects = SeedData.defaultSubjects();
    final generated = SeedData.generateStudentsAndMarks(classes: classes, subjects: subjects);
    final results = engine.computeAllWithRanks(
      students: generated.students,
      subjects: subjects,
      marksByStudentId: generated.marks,
      rules: rules,
    );
    final stats = engine.computeStatistics(
      results: results,
      classes: classes,
      subjects: subjects,
      rules: rules,
    );
    return ControlState(
      profile: profile,
      rules: rules,
      sessionStatus: ExamSessionStatus.entry,
      approvalVersion: 0,
      classes: classes,
      subjects: subjects,
      students: generated.students,
      marks: generated.marks,
      receipts: SeedData.defaultReceipts(),
      approvals: const [],
      auditLogs: SeedData.defaultAuditLogs(),
      computedResults: results,
      statistics: stats,
      activeSection: AppSection.dashboard,
      selectedClassId: classes.first.id,
      lastSavedAt: DateTime(2026, 12, 22, 12, 34),
      canUndo: false,
    );
  }

  void navigate(AppSection section, {String? classId, String? studentId}) {
    emit(
      state.copyWith(
        activeSection: section,
        selectedClassId: classId ?? state.selectedClassId,
        selectedStudentId: studentId,
        clearSelectedStudent: studentId == null,
      ),
    );
  }

  void openStudentResult(String studentId) {
    final st = state.students.where((s) => s.id == studentId).firstOrNull;
    emit(
      state.copyWith(
        activeSection: AppSection.students,
        selectedClassId: st?.classId ?? state.selectedClassId,
        selectedStudentId: studentId,
      ),
    );
  }

  void selectClass(String classId) {
    emit(state.copyWith(selectedClassId: classId));
  }

  void setGlobalSearch(String query) {
    emit(state.copyWith(globalSearch: query));
  }

  void _recomputeAndEmit({
    List<Student>? students,
    List<Subject>? subjects,
    Map<String, Map<String, MarkEntry>>? marks,
    RuleSetVersion? rules,
    SchoolProfile? profile,
    List<SheetReceipt>? receipts,
    List<ApprovalRecord>? approvals,
    List<AuditLogEntry>? auditLogs,
    ExamSessionStatus? sessionStatus,
    int? approvalVersion,
  }) {
    final newStudents = students ?? state.students;
    final newSubjects = subjects ?? state.subjects;
    final newMarks = marks ?? state.marks;
    final newRules = rules ?? state.rules;
    final results = _engine.computeAllWithRanks(
      students: newStudents,
      subjects: newSubjects,
      marksByStudentId: newMarks,
      rules: newRules,
    );
    final stats = _engine.computeStatistics(
      results: results,
      classes: state.classes,
      subjects: newSubjects,
      rules: newRules,
    );
    emit(
      state.copyWith(
        profile: profile,
        rules: newRules,
        students: newStudents,
        subjects: newSubjects,
        marks: newMarks,
        receipts: receipts,
        approvals: approvals,
        auditLogs: auditLogs,
        sessionStatus: sessionStatus,
        approvalVersion: approvalVersion,
        computedResults: results,
        statistics: stats,
        lastSavedAt: DateTime.now(),
        canUndo: _undoStack.isNotEmpty,
      ),
    );
  }

  void updateMark({
    required String studentId,
    required String subjectId,
    required double? newScore,
    required String actorName,
  }) {
    if (state.isApproved) return;
    final newMarks = {
      for (final e in state.marks.entries) e.key: Map<String, MarkEntry>.from(e.value),
    };
    final studentMap = newMarks.putIfAbsent(studentId, () => {});
    final prev = studentMap[subjectId];

    if (prev?.rawScore == newScore) return;

    _undoStack.add(
      _UndoAction(studentId: studentId, subjectId: subjectId, previousEntry: prev),
    );

    if (newScore == null) {
      studentMap.remove(subjectId);
    } else {
      studentMap[subjectId] = MarkEntry(
        studentId: studentId,
        subjectId: subjectId,
        rawScore: newScore,
        receiptSerial: prev?.receiptSerial ?? 'SH-MANUAL',
        enteredBy: actorName,
        updatedAt: DateTime.now(),
      );
    }

    final student = state.students.where((s) => s.id == studentId).firstOrNull;
    final subject = state.subjects.where((s) => s.id == subjectId).firstOrNull;
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'تعديل درجة',
      details: '${student?.fullName ?? studentId} - ${subject?.shortName ?? subjectId}',
      oldValue: prev?.rawScore?.toString() ?? 'فارغ',
      newValue: newScore?.toString() ?? 'فارغ',
      timestamp: DateTime.now(),
    );

    _recomputeAndEmit(
      marks: newMarks,
      auditLogs: [log, ...state.auditLogs],
    );
  }

  void undoLastMark(String actorName) {
    if (_undoStack.isEmpty || state.isApproved) return;
    final last = _undoStack.removeLast();
    final newMarks = {
      for (final e in state.marks.entries) e.key: Map<String, MarkEntry>.from(e.value),
    };
    final studentMap = newMarks.putIfAbsent(last.studentId, () => {});
    if (last.previousEntry == null) {
      studentMap.remove(last.subjectId);
    } else {
      studentMap[last.subjectId] = last.previousEntry!;
    }
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'تراجع عن تعديل',
      details: 'استعادة الدرجة السابقة',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(marks: newMarks, auditLogs: [log, ...state.auditLogs]);
  }

  void addStudent({
    required String fullName,
    required String seatNumber,
    required String classId,
    required String birthDate,
    required String guardianName,
    required String phone,
    required String actorName,
  }) {
    final student = Student(
      id: 'st_${DateTime.now().millisecondsSinceEpoch}',
      seatNumber: seatNumber,
      fullName: fullName,
      classId: classId,
      birthDate: birthDate,
      guardianName: guardianName,
      phone: phone,
    );
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'إضافة طالب',
      details: 'إضافة الطالب $fullName (رقم جلوس $seatNumber)',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(
      students: [student, ...state.students],
      auditLogs: [log, ...state.auditLogs],
    );
  }

  void addSubject({
    required String name,
    required String shortName,
    required double maxScore,
    required double passScore,
    required bool includeInTotal,
    required String actorName,
  }) {
    if (state.isApproved) return;
    final subj = Subject(
      id: 's_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      shortName: shortName,
      maxScore: maxScore,
      passScore: passScore,
      includeInTotal: includeInTotal,
    );
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'إضافة مادة',
      details: 'إضافة مادة $name (عظمى $maxScore)',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(
      subjects: [...state.subjects, subj],
      auditLogs: [log, ...state.auditLogs],
    );
  }

  void updateSubject(Subject updated, String actorName) {
    if (state.isApproved) return;
    final list = state.subjects.map((s) => s.id == updated.id ? updated : s).toList();
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'تعديل مادة',
      details: 'تحديث إعدادات ${updated.name}',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(subjects: list, auditLogs: [log, ...state.auditLogs]);
  }

  void updateProfile(SchoolProfile profile, String actorName) {
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'تعديل بيانات المدرسة',
      details: profile.schoolName,
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(profile: profile, auditLogs: [log, ...state.auditLogs]);
  }

  void updateRules(RuleSetVersion rules, String actorName) {
    if (state.isApproved) return;
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'تعديل القواعد',
      details: 'تحديث لائحة التقديرات/النجاح/الدور الثاني',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(rules: rules, auditLogs: [log, ...state.auditLogs]);
  }

  void addReceipt({
    required String subjectId,
    required String classId,
    required String teacherName,
    required int expectedCount,
    required String attachmentName,
    required String actorName,
  }) {
    final nextNo = (state.receipts.length + 1).toString().padLeft(3, '0');
    final serial = 'SH-2026-$nextNo';
    final receipt = SheetReceipt(
      serialNumber: serial,
      subjectId: subjectId,
      classId: classId,
      teacherName: teacherName,
      receivedDate: DateTime.now(),
      expectedCount: expectedCount,
      attachmentName: attachmentName.isEmpty ? null : attachmentName,
      receivedBy: actorName,
    );
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'استلام ورقة درجات',
      details: 'إيصال $serial — $teacherName',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(
      receipts: [receipt, ...state.receipts],
      auditLogs: [log, ...state.auditLogs],
    );
  }

  bool approveResults({required String actorName, String note = ''}) {
    final stats = state.statistics;
    if (stats.outOfRangeCount > 0 || stats.incompleteCount > 0) {
      return false;
    }
    final nextVersion = state.approvalVersion + 1;
    final record = ApprovalRecord(
      version: nextVersion,
      sessionLabel: '${state.profile.academicYear} - ${state.profile.termName}',
      approvedBy: actorName,
      approvedAt: DateTime.now(),
      note: note,
    );
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'اعتماد رسمي',
      details: 'تجميد النتائج — نسخة رقم $nextVersion',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(
      sessionStatus: ExamSessionStatus.approved,
      approvalVersion: nextVersion,
      approvals: [record, ...state.approvals],
      auditLogs: [log, ...state.auditLogs],
    );
    return true;
  }

  void reopenNewVersion({required String actorName, required String reason}) {
    final log = AuditLogEntry(
      id: 'log_${DateTime.now().microsecondsSinceEpoch}',
      actorName: actorName,
      action: 'فتح نسخة تعديل بعد الاعتماد',
      details: 'السبب: $reason (بعد النسخة ${state.approvalVersion})',
      timestamp: DateTime.now(),
    );
    _recomputeAndEmit(
      sessionStatus: ExamSessionStatus.review,
      auditLogs: [log, ...state.auditLogs],
    );
  }
}
