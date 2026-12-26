import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../domain/models/models.dart';

class SeedData {
  static String hashPassword(String username, String password) {
    final bytes = utf8.encode('rasd-offline-salt:$username:$password');
    return sha256.convert(bytes).toString();
  }

  static SchoolProfile defaultProfile() {
    return const SchoolProfile(
      schoolName: 'مدرسة طلخا الثانوية بنين',
      directorate: 'مديرية التربية والتعليم بالدقهلية',
      administration: 'إدارة طلخا التعليمية',
      academicYear: '2026 / 2027',
      termName: 'الفصل الدراسي الأول',
      principalName: 'أ. مجدي عبد الحميد',
      controlHeadName: 'أ. سامي عبد العال',
      lastYearPassRateLabel: '+2.1',
    );
  }

  static List<AppUser> defaultUsers() {
    return [
      AppUser(
        id: 'u_admin',
        username: 's.abdelaal@talkha-sec.edu.eg',
        fullName: 'سامي عبد العال',
        role: UserRole.admin,
        passwordHash: hashPassword('s.abdelaal@talkha-sec.edu.eg', '123456'),
      ),
      AppUser(
        id: 'u_approver',
        username: 'principal@talkha-sec.edu.eg',
        fullName: 'مجدي عبد الحميد',
        role: UserRole.approver,
        passwordHash: hashPassword('principal@talkha-sec.edu.eg', '123456'),
      ),
      AppUser(
        id: 'u_reviewer',
        username: 'reviewer@talkha-sec.edu.eg',
        fullName: 'أحمد الجندي',
        role: UserRole.reviewer,
        passwordHash: hashPassword('reviewer@talkha-sec.edu.eg', '123456'),
      ),
      AppUser(
        id: 'u_entry',
        username: 'entry@talkha-sec.edu.eg',
        fullName: 'منى الشرقاوي',
        role: UserRole.entry,
        passwordHash: hashPassword('entry@talkha-sec.edu.eg', '123456'),
      ),
    ];
  }

  static RuleSetVersion defaultRuleSet() {
    return RuleSetVersion(
      id: 'rules_2026_t1',
      label: 'لائحة العام الدراسي 2026/2027 - الترم الأول',
      passRatio: 0.50,
      minExamPaperRatio: 0.25,
      enforceQuarterMarkRule: true,
      maxFailedForSecondRound: 2,
      targetPassRate: 90.0,
      gradeBands: const [
        GradeBand(name: 'ممتاز', minPercentage: 85),
        GradeBand(name: 'جيد جدا', minPercentage: 75),
        GradeBand(name: 'جيد', minPercentage: 65),
        GradeBand(name: 'مقبول', minPercentage: 50),
        GradeBand(name: 'ضعيف', minPercentage: 0),
      ],
      elements: const [
        GradeElement(id: 'el_exam', name: 'امتحان الترم', maxScore: 30, weightPercent: 30),
        GradeElement(id: 'el_m1', name: 'الشهر الأول', maxScore: 15, weightPercent: 15),
        GradeElement(id: 'el_m2', name: 'الشهر الثاني', maxScore: 15, weightPercent: 15),
        GradeElement(id: 'el_beh', name: 'السلوك', maxScore: 10, weightPercent: 10),
        GradeElement(id: 'el_hw', name: 'الكراسة والواجب', maxScore: 15, weightPercent: 15),
        GradeElement(id: 'el_wk', name: 'التقييم الأسبوعي', maxScore: 15, weightPercent: 15),
      ],
      createdAt: DateTime(2026, 9, 15),
    );
  }

  static List<SchoolClass> defaultClasses() {
    return const [
      SchoolClass(id: 'c_1_1', code: '1/1', gradeLevel: 'الأول الثانوي', expectedCount: 45, advisorName: 'أ. منى الشرقاوي'),
      SchoolClass(id: 'c_1_2', code: '1/2', gradeLevel: 'الأول الثانوي', expectedCount: 43, advisorName: 'أ. محمود سلامة'),
      SchoolClass(id: 'c_1_3', code: '1/3', gradeLevel: 'الأول الثانوي', expectedCount: 44, advisorName: 'أ. هالة إبراهيم'),
      SchoolClass(id: 'c_2_1', code: '2/1', gradeLevel: 'الثاني الثانوي', expectedCount: 38, advisorName: 'أ. طارق خليل'),
      SchoolClass(id: 'c_2_2', code: '2/2', gradeLevel: 'الثاني الثانوي', expectedCount: 40, advisorName: 'أ. سامح عوض'),
      SchoolClass(id: 'c_3_1', code: '3/1', gradeLevel: 'الثالث الثانوي', expectedCount: 36, advisorName: 'أ. خالد الدسوقي'),
      SchoolClass(id: 'c_3_2', code: '3/2', gradeLevel: 'الثالث الثانوي', expectedCount: 34, advisorName: 'أ. أحمد الجندي'),
    ];
  }

  static List<Subject> defaultSubjects() {
    return const [
      Subject(id: 's_ar', name: 'اللغة العربية', shortName: 'عربي', maxScore: 40, passScore: 20, includeInTotal: true, teacherName: 'أ. منى الشرقاوي'),
      Subject(id: 's_en', name: 'اللغة الأجنبية الأولى', shortName: 'إنجليزي', maxScore: 40, passScore: 20, includeInTotal: true, teacherName: 'أ. هشام فاروق'),
      Subject(id: 's_fr', name: 'اللغة الأجنبية الثانية', shortName: 'فرنسي', maxScore: 20, passScore: 10, includeInTotal: true, teacherName: 'أ. سلوى كمال'),
      Subject(id: 's_math', name: 'الرياضيات', shortName: 'رياضيات', maxScore: 40, passScore: 20, includeInTotal: true, teacherName: 'أ. سامح عوض'),
      Subject(id: 's_sci', name: 'العلوم المتكاملة', shortName: 'علوم', maxScore: 40, passScore: 20, includeInTotal: true, teacherName: 'أ. أيمن نصار'),
      Subject(id: 's_soc', name: 'الدراسات الاجتماعية', shortName: 'اجتماعيات', maxScore: 20, passScore: 10, includeInTotal: true, teacherName: 'أ. أحمد الجندي'),
      Subject(id: 's_phi', name: 'الفلسفة والمنطق', shortName: 'فلسفة', maxScore: 20, passScore: 10, includeInTotal: true, teacherName: 'أ. نادية رشدي'),
      Subject(id: 's_rel', name: 'التربية الدينية', shortName: 'دين', maxScore: 20, passScore: 10, includeInTotal: false, teacherName: 'أ. عبد الله سعد'),
      Subject(id: 's_cs', name: 'الحاسب الآلي', shortName: 'حاسب', maxScore: 20, passScore: 10, includeInTotal: false, teacherName: 'أ. كريم فؤاد'),
    ];
  }

  static ({List<Student> students, Map<String, Map<String, MarkEntry>> marks})
      generateStudentsAndMarks({
    required List<SchoolClass> classes,
    required List<Subject> subjects,
  }) {
    final rng = Random(2026);
    final now = DateTime(2026, 12, 22, 12, 34);
    final students = <Student>[];
    final marks = <String, Map<String, MarkEntry>>{};

    // Featured realistic students in class 1/1 matching the UI mockups
    final featured11 = [
      (
        name: 'محمد عبد الرحمن حسن',
        seat: '1',
        birth: '2009/03/14',
        guardian: 'عبد الرحمن حسن',
        scores: {'s_ar': 36.0, 's_en': 33.0, 's_fr': 15.0, 's_math': 38.0, 's_sci': 35.0, 's_soc': 17.0, 's_phi': 15.0, 's_rel': 18.0, 's_cs': 17.0},
      ),
      (
        name: 'أحمد محمود السيد',
        seat: '2',
        birth: '2009/05/20',
        guardian: 'محمود السيد',
        scores: {'s_ar': 31.0, 's_en': 28.0, 's_fr': 13.0, 's_math': 34.0, 's_sci': 30.0, 's_soc': 15.0, 's_phi': 13.0, 's_rel': 16.0, 's_cs': 15.0},
      ),
      (
        name: 'عمر خالد إبراهيم',
        seat: '3',
        birth: '2009/01/08',
        guardian: 'خالد إبراهيم',
        scores: {'s_ar': 33.0, 's_en': 30.0, 's_fr': 14.0, 's_math': 29.0, 's_sci': 32.0, 's_soc': 16.0, 's_phi': 14.0, 's_rel': 17.0, 's_cs': 16.0},
      ),
      (
        name: 'يوسف طارق عبد الله',
        seat: '4',
        birth: '2009/07/11',
        guardian: 'طارق عبد الله',
        scores: {'s_ar': 28.0, 's_en': 25.0, 's_fr': 11.0, 's_math': 22.0, 's_sci': 24.0, 's_soc': 12.0, 's_phi': 11.0, 's_rel': 14.0, 's_cs': 13.0},
      ),
      (
        name: 'مصطفى سامي فتحي',
        seat: '5',
        birth: '2009/09/02',
        guardian: 'سامي فتحي',
        // Intentional out-of-range score (45/40) to demonstrate live validation & approval blocker
        scores: {'s_ar': 35.0, 's_en': 36.0, 's_fr': 45.0, 's_math': 37.0, 's_sci': 34.0, 's_soc': 18.0, 's_phi': 17.0, 's_rel': 19.0, 's_cs': 18.0},
      ),
      (
        name: 'كريم وليد رمضان',
        seat: '6',
        birth: '2009/04/19',
        guardian: 'وليد رمضان',
        scores: {'s_ar': 24.0, 's_en': 21.0, 's_fr': 9.0, 's_math': 18.0, 's_sci': 20.0, 's_soc': 10.0, 's_phi': 12.0, 's_rel': 13.0, 's_cs': 12.0},
      ),
      (
        name: 'عبد الرحمن أشرف منصور',
        seat: '7',
        birth: '2009/02/25',
        guardian: 'أشرف منصور',
        scores: {'s_ar': 30.0, 's_en': 27.0, 's_fr': 12.0, 's_math': 31.0, 's_sci': 28.0, 's_soc': 14.0, 's_phi': 15.0, 's_rel': 16.0, 's_cs': 15.0},
      ),
      (
        name: 'زياد هشام النجار',
        seat: '8',
        birth: '2009/06/17',
        guardian: 'هشام النجار',
        scores: {'s_ar': 22.0, 's_en': 18.0, 's_fr': 8.0, 's_math': 16.0, 's_sci': 19.0, 's_soc': 9.0, 's_phi': 8.0, 's_rel': 11.0, 's_cs': 10.0},
      ),
      (
        name: 'إسلام عادل شعبان',
        seat: '9',
        birth: '2009/11/03',
        guardian: 'عادل شعبان',
        // Missing social studies to demonstrate incomplete state
        scores: {'s_ar': 29.0, 's_en': 31.0, 's_fr': 13.0, 's_math': 26.0, 's_sci': 27.0, 's_phi': 14.0, 's_rel': 15.0, 's_cs': 14.0},
      ),
      (
        name: 'طاهر محمد الدسوقي',
        seat: '10',
        birth: '2009/08/12',
        guardian: 'محمد الدسوقي',
        scores: {'s_ar': 34.0, 's_en': 29.0, 's_fr': 14.0, 's_math': 33.0, 's_sci': 31.0, 's_soc': 17.0, 's_phi': 16.0, 's_rel': 17.0, 's_cs': 16.0},
      ),
      (
        name: 'أنس إبراهيم الغزالي',
        seat: '11',
        birth: '2009/10/29',
        guardian: 'إبراهيم الغزالي',
        scores: {'s_ar': 26.0, 's_en': 23.0, 's_fr': 10.0, 's_math': 27.0, 's_sci': 25.0, 's_soc': 12.0, 's_phi': 13.0, 's_rel': 14.0, 's_cs': 13.0},
      ),
      (
        name: 'حسام الدين عبد الفتاح',
        seat: '12',
        birth: '2009/03/22',
        guardian: 'عبد الفتاح علي',
        scores: {'s_ar': 32.0, 's_en': 34.0, 's_fr': 16.0, 's_math': 30.0, 's_sci': 33.0, 's_soc': 15.0, 's_phi': 16.0, 's_rel': 18.0, 's_cs': 17.0},
      ),
    ];

    const firstNames = [
      'أحمد', 'محمد', 'يوسف', 'عمر', 'كريم', 'علي', 'حسن', 'حسين',
      'مصطفى', 'طارق', 'إبراهيم', 'خالد', 'محمود', 'أدهم', 'نور الدين',
      'سيف', 'رامي', 'مازن', 'حمزة', 'بلال', 'زياد', 'مروان', 'تامر', 'ياسر',
    ];
    const fatherNames = [
      'محمد', 'أحمد', 'علي', 'سعيد', 'كمال', 'صلاح', 'جمال', 'نبيل',
      'سليمان', 'شادي', 'مصطفى', 'فتحي', 'رمضان', 'منصور', 'عوض', 'سعد',
    ];
    const familyNames = [
      'السيد', 'حسن', 'إبراهيم', 'عبد الرحمن', 'النجار', 'الدسوقي',
      'الغزالي', 'الشافعي', 'عثمان', 'الجندي', 'فؤاد', 'رضوان', 'خليل', 'زكي',
    ];

    int globalCounter = 1;
    for (final cls in classes) {
      // Keep dataset snappy (16-24 students per class = 136 total or realistic sample)
      // Actually PDF wants fast performance with hundreds of students; let's do exact expectedCount = 280!
      for (int i = 0; i < cls.expectedCount; i++) {
        final id = 'st_${globalCounter.toString().padLeft(3, '0')}';
        if (cls.id == 'c_1_1' && i < featured11.length) {
          final f = featured11[i];
          students.add(
            Student(
              id: id,
              seatNumber: f.seat,
              fullName: f.name,
              classId: cls.id,
              birthDate: f.birth,
              guardianName: f.guardian,
              phone: '010${(10000000 + globalCounter * 12345).toString().substring(0, 8)}',
              absenceDays: i == 0 ? 2 : rng.nextInt(4),
              behaviorRating: i == 7 ? 'جيد' : 'ممتاز',
            ),
          );
          marks[id] = {
            for (final e in f.scores.entries)
              e.key: MarkEntry(
                studentId: id,
                subjectId: e.key,
                rawScore: e.value,
                receiptSerial: 'SH-2026-001',
                enteredBy: 'أ. منى الشرقاوي',
                updatedAt: now,
              ),
          };
        } else {
          final fn = firstNames[rng.nextInt(firstNames.length)];
          final mn = fatherNames[rng.nextInt(fatherNames.length)];
          final ln = familyNames[rng.nextInt(familyNames.length)];
          final birthYear = cls.id.startsWith('c_1')
              ? 2009
              : (cls.id.startsWith('c_2') ? 2008 : 2007);
          final student = Student(
            id: id,
            seatNumber: '${(cls.id == 'c_1_1' ? i + 1 : globalCounter)}',
            fullName: '$fn $mn $ln',
            classId: cls.id,
            birthDate: '$birthYear/${(1 + rng.nextInt(12)).toString().padLeft(2, '0')}/${(1 + rng.nextInt(28)).toString().padLeft(2, '0')}',
            guardianName: '$mn $ln',
            phone: '010${(10000000 + rng.nextInt(89999999))}',
            absenceDays: rng.nextInt(5),
            behaviorRating: rng.nextDouble() > 0.2 ? 'ممتاز' : 'جيد جدا',
          );
          students.add(student);

          // Leave a few unentered in 3/2 and 2/2 to match realistic live progress
          final leaveMissing = (cls.id == 'c_3_2' && i >= cls.expectedCount - 6) ||
              (cls.id == 'c_2_2' && i >= cls.expectedCount - 4);
          final stMarks = <String, MarkEntry>{};
          final isLowPerformer = rng.nextDouble() < 0.08;
          final isSecondRoundStudent = !isLowPerformer && rng.nextDouble() < 0.07;

          for (final subj in subjects) {
            if (leaveMissing && subj.id == 's_soc') continue;
            double ratio;
            if (isLowPerformer) {
              ratio = 0.35 + rng.nextDouble() * 0.28;
            } else if (isSecondRoundStudent && (subj.id == 's_math' || subj.id == 's_fr')) {
              ratio = 0.35 + rng.nextDouble() * 0.12;
            } else {
              ratio = 0.62 + rng.nextDouble() * 0.34;
            }
            final score = (subj.maxScore * ratio).roundToDouble().clamp(0.0, subj.maxScore);
            stMarks[subj.id] = MarkEntry(
              studentId: id,
              subjectId: subj.id,
              rawScore: score,
              receiptSerial: 'SH-2026-00${1 + (globalCounter % 5)}',
              enteredBy: cls.advisorName,
              updatedAt: now.subtract(Duration(minutes: rng.nextInt(240))),
            );
          }
          marks[id] = stMarks;
        }
        globalCounter++;
      }
    }

    return (students: students, marks: marks);
  }

  static List<SheetReceipt> defaultReceipts() {
    return [
      SheetReceipt(
        serialNumber: 'SH-2026-001',
        subjectId: 's_ar',
        classId: 'c_1_1',
        teacherName: 'أ. منى الشرقاوي',
        receivedDate: DateTime(2026, 12, 20),
        expectedCount: 45,
        attachmentName: 'arabic_1_1_signed.pdf',
        receivedBy: 'سامي عبد العال',
      ),
      SheetReceipt(
        serialNumber: 'SH-2026-002',
        subjectId: 's_math',
        classId: 'c_1_1',
        teacherName: 'أ. سامح عوض',
        receivedDate: DateTime(2026, 12, 21),
        expectedCount: 45,
        attachmentName: 'math_1_1_signed.jpg',
        receivedBy: 'سامي عبد العال',
      ),
      SheetReceipt(
        serialNumber: 'SH-2026-003',
        subjectId: 's_en',
        classId: 'c_1_2',
        teacherName: 'أ. هشام فاروق',
        receivedDate: DateTime(2026, 12, 21),
        expectedCount: 43,
        attachmentName: 'english_1_2_signed.pdf',
        receivedBy: 'سامي عبد العال',
      ),
      SheetReceipt(
        serialNumber: 'SH-2026-004',
        subjectId: 's_soc',
        classId: 'c_3_2',
        teacherName: 'أ. أحمد الجندي',
        receivedDate: DateTime(2026, 12, 22),
        expectedCount: 34,
        attachmentName: 'social_3_2_signed.jpg',
        receivedBy: 'منى الشرقاوي',
      ),
    ];
  }

  static List<AuditLogEntry> defaultAuditLogs() {
    return [
      AuditLogEntry(
        id: 'log_1',
        actorName: 'أ. منى الشرقاوي',
        action: 'رصد درجات',
        details: 'رصد 12 طالبا في فصل 1/1',
        timestamp: DateTime(2026, 12, 22, 10, 22),
      ),
      AuditLogEntry(
        id: 'log_2',
        actorName: 'أ. أحمد الجندي',
        action: 'طباعة شهادات',
        details: 'طباعة 34 شهادة للصف الثالث',
        timestamp: DateTime(2026, 12, 21, 14, 10),
      ),
      AuditLogEntry(
        id: 'log_3',
        actorName: 'أ. سامي عبد العال',
        action: 'مراجعة الكنترول',
        details: 'مراجعة كشف فصل 1/2 واعتماد المطابقة',
        timestamp: DateTime(2026, 12, 21, 11, 02),
      ),
    ];
  }
}
