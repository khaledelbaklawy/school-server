import 'package:equatable/equatable.dart';

/// User roles strictly matching the PDF specification:
/// - admin (رئيس/مدير الكنترول)
/// - approver (مدير المدرسة - يعتمد فقط)
/// - reviewer (المراجع - يراجع ويطابق ولا يعتمد)
/// - entry (مدخل بيانات - يرصد الدرجات فقط)
/// Note: Teacher (معلم المادة) NEVER logs into the system.
enum UserRole {
  admin('مدير الكنترول', 'كل الصلاحيات'),
  approver('مدير المدرسة', 'اعتماد النتائج فقط'),
  reviewer('مراجع', 'مراجعة ومطابقة فقط'),
  entry('مدخل بيانات', 'رصد الدرجات فقط');

  final String label;
  final String subtitle;
  const UserRole(this.label, this.subtitle);

  bool get canEditGrades => this == admin || this == entry;
  bool get canEditSettings => this == admin;
  bool get canApprove => this == admin || this == approver;
  bool get canReview => this == admin || this == reviewer;
  bool get canPrint => this == admin || this == reviewer || this == approver;
  bool get canManageUsers => this == admin;
  bool get canEditAfterApproval => this == admin;
}

class AppUser extends Equatable {
  final String id;
  final String username;
  final String fullName;
  final UserRole role;
  final String passwordHash;
  final int failedAttempts;
  final bool isLocked;

  const AppUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
    required this.passwordHash,
    this.failedAttempts = 0,
    this.isLocked = false,
  });

  String get initials {
    final parts = fullName.replaceAll('أ.', '').trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]} ${parts[1][0]}';
    }
    return fullName.isNotEmpty ? fullName[0] : 'م';
  }

  AppUser copyWith({
    int? failedAttempts,
    bool? isLocked,
    String? passwordHash,
    UserRole? role,
    String? fullName,
  }) {
    return AppUser(
      id: id,
      username: username,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      passwordHash: passwordHash ?? this.passwordHash,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  @override
  List<Object?> get props => [id, username, fullName, role, passwordHash, failedAttempts, isLocked];
}

enum StudentStatus {
  newStudent('مستجد'),
  repeating('باقٍ للإعادة'),
  transferred('منقول'),
  dismissed('مفصول');

  final String label;
  const StudentStatus(this.label);
}

enum ResultStatus {
  passed('ناجح'),
  secondRound('دور ثانٍ'),
  failed('راسب'),
  incomplete('غير مكتمل');

  final String label;
  const ResultStatus(this.label);
}

enum ExamSessionStatus {
  draft('مسودة'),
  entry('إدخال'),
  review('مراجعة'),
  approved('معتمد'),
  closed('مغلق');

  final String label;
  const ExamSessionStatus(this.label);
}

/// Configurable grade band threshold (no magic numbers in code).
class GradeBand extends Equatable {
  final String name;
  final double minPercentage;

  const GradeBand({required this.name, required this.minPercentage});

  @override
  List<Object?> get props => [name, minPercentage];
}

/// The 6 grading elements defined in the specification.
class GradeElement extends Equatable {
  final String id;
  final String name;
  final double maxScore;
  final double weightPercent;

  const GradeElement({
    required this.id,
    required this.name,
    required this.maxScore,
    required this.weightPercent,
  });

  GradeElement copyWith({double? maxScore, double? weightPercent}) {
    return GradeElement(
      id: id,
      name: name,
      maxScore: maxScore ?? this.maxScore,
      weightPercent: weightPercent ?? this.weightPercent,
    );
  }

  @override
  List<Object?> get props => [id, name, maxScore, weightPercent];
}

/// Snapshot of rules bound to a SchoolYear / ExamSession so past years never change.
class RuleSetVersion extends Equatable {
  final String id;
  final String label;
  final double passRatio; // e.g., 0.50 (50%) or configurable
  final double minExamPaperRatio; // quarter-mark rule (0.25)
  final bool enforceQuarterMarkRule;
  final int maxFailedForSecondRound; // e.g., 2 subjects -> دور ثانٍ
  final double targetPassRate; // e.g., 90.0 for dashboard comparison line
  final List<GradeBand> gradeBands;
  final List<GradeElement> elements;
  final DateTime createdAt;

  const RuleSetVersion({
    required this.id,
    required this.label,
    required this.passRatio,
    required this.minExamPaperRatio,
    required this.enforceQuarterMarkRule,
    required this.maxFailedForSecondRound,
    required this.targetPassRate,
    required this.gradeBands,
    required this.elements,
    required this.createdAt,
  });

  RuleSetVersion copyWith({
    double? passRatio,
    double? minExamPaperRatio,
    bool? enforceQuarterMarkRule,
    int? maxFailedForSecondRound,
    double? targetPassRate,
    List<GradeBand>? gradeBands,
    List<GradeElement>? elements,
  }) {
    return RuleSetVersion(
      id: id,
      label: label,
      passRatio: passRatio ?? this.passRatio,
      minExamPaperRatio: minExamPaperRatio ?? this.minExamPaperRatio,
      enforceQuarterMarkRule: enforceQuarterMarkRule ?? this.enforceQuarterMarkRule,
      maxFailedForSecondRound: maxFailedForSecondRound ?? this.maxFailedForSecondRound,
      targetPassRate: targetPassRate ?? this.targetPassRate,
      gradeBands: gradeBands ?? this.gradeBands,
      elements: elements ?? this.elements,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        label,
        passRatio,
        minExamPaperRatio,
        enforceQuarterMarkRule,
        maxFailedForSecondRound,
        targetPassRate,
        gradeBands,
        elements,
        createdAt,
      ];
}

class SchoolProfile extends Equatable {
  final String schoolName;
  final String directorate;
  final String administration;
  final String academicYear;
  final String termName;
  final String principalName;
  final String controlHeadName;
  final String lastYearPassRateLabel;

  const SchoolProfile({
    required this.schoolName,
    required this.directorate,
    required this.administration,
    required this.academicYear,
    required this.termName,
    required this.principalName,
    required this.controlHeadName,
    this.lastYearPassRateLabel = '+2.1',
  });

  SchoolProfile copyWith({
    String? schoolName,
    String? directorate,
    String? administration,
    String? academicYear,
    String? termName,
    String? principalName,
    String? controlHeadName,
  }) {
    return SchoolProfile(
      schoolName: schoolName ?? this.schoolName,
      directorate: directorate ?? this.directorate,
      administration: administration ?? this.administration,
      academicYear: academicYear ?? this.academicYear,
      termName: termName ?? this.termName,
      principalName: principalName ?? this.principalName,
      controlHeadName: controlHeadName ?? this.controlHeadName,
      lastYearPassRateLabel: lastYearPassRateLabel,
    );
  }

  @override
  List<Object?> get props => [
        schoolName,
        directorate,
        administration,
        academicYear,
        termName,
        principalName,
        controlHeadName,
        lastYearPassRateLabel,
      ];
}

class SchoolClass extends Equatable {
  final String id;
  final String code; // e.g., "1/1"
  final String gradeLevel; // e.g., "الأول الثانوي"
  final int expectedCount;
  final String advisorName;

  const SchoolClass({
    required this.id,
    required this.code,
    required this.gradeLevel,
    required this.expectedCount,
    required this.advisorName,
  });

  @override
  List<Object?> get props => [id, code, gradeLevel, expectedCount, advisorName];
}

class Student extends Equatable {
  final String id;
  final String seatNumber;
  final String fullName;
  final String classId;
  final String birthDate;
  final String guardianName;
  final String phone;
  final StudentStatus status;
  final int absenceDays;
  final String behaviorRating;

  const Student({
    required this.id,
    required this.seatNumber,
    required this.fullName,
    required this.classId,
    required this.birthDate,
    required this.guardianName,
    required this.phone,
    this.status = StudentStatus.newStudent,
    this.absenceDays = 0,
    this.behaviorRating = 'ممتاز',
  });

  Student copyWith({
    String? seatNumber,
    String? fullName,
    String? classId,
    String? birthDate,
    String? guardianName,
    String? phone,
    StudentStatus? status,
    int? absenceDays,
    String? behaviorRating,
  }) {
    return Student(
      id: id,
      seatNumber: seatNumber ?? this.seatNumber,
      fullName: fullName ?? this.fullName,
      classId: classId ?? this.classId,
      birthDate: birthDate ?? this.birthDate,
      guardianName: guardianName ?? this.guardianName,
      phone: phone ?? this.phone,
      status: status ?? this.status,
      absenceDays: absenceDays ?? this.absenceDays,
      behaviorRating: behaviorRating ?? this.behaviorRating,
    );
  }

  @override
  List<Object?> get props => [
        id,
        seatNumber,
        fullName,
        classId,
        birthDate,
        guardianName,
        phone,
        status,
        absenceDays,
        behaviorRating,
      ];
}

class Subject extends Equatable {
  final String id;
  final String name;
  final String shortName;
  final double maxScore;
  final double passScore;
  final bool includeInTotal;
  final bool isEnabled;
  final String teacherName;

  const Subject({
    required this.id,
    required this.name,
    required this.shortName,
    required this.maxScore,
    required this.passScore,
    this.includeInTotal = true,
    this.isEnabled = true,
    this.teacherName = '',
  });

  Subject copyWith({
    String? name,
    String? shortName,
    double? maxScore,
    double? passScore,
    bool? includeInTotal,
    bool? isEnabled,
    String? teacherName,
  }) {
    return Subject(
      id: id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      maxScore: maxScore ?? this.maxScore,
      passScore: passScore ?? this.passScore,
      includeInTotal: includeInTotal ?? this.includeInTotal,
      isEnabled: isEnabled ?? this.isEnabled,
      teacherName: teacherName ?? this.teacherName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        shortName,
        maxScore,
        passScore,
        includeInTotal,
        isEnabled,
        teacherName,
      ];
}

class MarkEntry extends Equatable {
  final String studentId;
  final String subjectId;
  final double? rawScore;
  final double? weightedScore;
  final Map<String, double?> elementScores;
  final String? receiptSerial;
  final String enteredBy;
  final DateTime updatedAt;

  const MarkEntry({
    required this.studentId,
    required this.subjectId,
    required this.rawScore,
    this.weightedScore,
    this.elementScores = const {},
    this.receiptSerial,
    required this.enteredBy,
    required this.updatedAt,
  });

  MarkEntry copyWith({
    double? rawScore,
    bool clearRawScore = false,
    double? weightedScore,
    Map<String, double?>? elementScores,
    String? receiptSerial,
    String? enteredBy,
    DateTime? updatedAt,
  }) {
    return MarkEntry(
      studentId: studentId,
      subjectId: subjectId,
      rawScore: clearRawScore ? null : (rawScore ?? this.rawScore),
      weightedScore: clearRawScore ? null : (weightedScore ?? this.weightedScore),
      elementScores: elementScores ?? this.elementScores,
      receiptSerial: receiptSerial ?? this.receiptSerial,
      enteredBy: enteredBy ?? this.enteredBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        studentId,
        subjectId,
        rawScore,
        weightedScore,
        elementScores,
        receiptSerial,
        enteredBy,
        updatedAt,
      ];
}

class SheetReceipt extends Equatable {
  final String serialNumber; // e.g., "SH-2026-001"
  final String subjectId;
  final String classId;
  final String teacherName;
  final DateTime receivedDate;
  final int expectedCount;
  final String? attachmentName;
  final String receivedBy;

  const SheetReceipt({
    required this.serialNumber,
    required this.subjectId,
    required this.classId,
    required this.teacherName,
    required this.receivedDate,
    required this.expectedCount,
    this.attachmentName,
    required this.receivedBy,
  });

  @override
  List<Object?> get props => [
        serialNumber,
        subjectId,
        classId,
        teacherName,
        receivedDate,
        expectedCount,
        attachmentName,
        receivedBy,
      ];
}

class ApprovalRecord extends Equatable {
  final int version;
  final String sessionLabel;
  final String approvedBy;
  final DateTime approvedAt;
  final String note;

  const ApprovalRecord({
    required this.version,
    required this.sessionLabel,
    required this.approvedBy,
    required this.approvedAt,
    this.note = '',
  });

  @override
  List<Object?> get props => [version, sessionLabel, approvedBy, approvedAt, note];
}

class AuditLogEntry extends Equatable {
  final String id;
  final String actorName;
  final String action;
  final String details;
  final String? oldValue;
  final String? newValue;
  final DateTime timestamp;

  const AuditLogEntry({
    required this.id,
    required this.actorName,
    required this.action,
    required this.details,
    this.oldValue,
    this.newValue,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, actorName, action, details, oldValue, newValue, timestamp];
}
