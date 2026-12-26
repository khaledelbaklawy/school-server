import 'package:flutter_test/flutter_test.dart';
import 'package:rasd_control/data/seed_data.dart';
import 'package:rasd_control/domain/models/models.dart';
import 'package:rasd_control/engine/calculation_engine.dart';

void main() {
  const engine = CalculationEngine();
  final rules = SeedData.defaultRuleSet();
  final subjects = SeedData.defaultSubjects();

  group('CalculationEngine', () {
    test('calculates weighted element score accurately even when max != weight', () {
      const element = GradeElement(
        id: 'el_exam',
        name: 'امتحان الترم',
        maxScore: 20,
        weightPercent: 30,
      );
      expect(engine.weightedElementScore(rawScore: 10, element: element), 15.0);
      expect(engine.weightedElementScore(rawScore: 20, element: element), 30.0);
      expect(engine.weightedElementScore(rawScore: null, element: element), 0.0);
    });

    test('excludes non-total subjects (religion & CS) from grand total (220)', () {
      const student = Student(
        id: 's1',
        seatNumber: '1',
        fullName: 'محمد عبد الرحمن حسن',
        classId: 'c_1_1',
        birthDate: '2009/03/14',
        guardianName: 'عبد الرحمن حسن',
        phone: '01000000000',
      );
      final now = DateTime(2026, 12, 22);
      final marks = {
        for (final entry in {
          's_ar': 36.0,
          's_en': 33.0,
          's_fr': 15.0,
          's_math': 38.0,
          's_sci': 35.0,
          's_soc': 17.0,
          's_phi': 15.0,
          's_rel': 18.0,
          's_cs': 17.0,
        }.entries)
          entry.key: MarkEntry(
            studentId: 's1',
            subjectId: entry.key,
            rawScore: entry.value,
            enteredBy: 'test',
            updatedAt: now,
          ),
      };

      final result = engine.computeStudent(
        student: student,
        subjects: subjects,
        studentMarksBySubjectId: marks,
        rules: rules,
      );

      expect(result.maxTotalScore, 220.0);
      expect(result.totalScore, 189.0);
      expect(result.percentage, closeTo(85.9, 0.1));
      expect(result.gradeLabel, 'ممتاز');
      expect(result.status, ResultStatus.passed);
      expect(result.isComplete, isTrue);
    });

    test('detects out-of-range marks and marks student as incomplete', () {
      const student = Student(
        id: 's2',
        seatNumber: '5',
        fullName: 'مصطفى سامي فتحي',
        classId: 'c_1_1',
        birthDate: '2009/09/02',
        guardianName: 'سامي فتحي',
        phone: '01000000001',
      );
      final now = DateTime(2026, 12, 22);
      final marks = {
        for (final s in subjects)
          s.id: MarkEntry(
            studentId: 's2',
            subjectId: s.id,
            rawScore: s.id == 's_fr' ? 45.0 : s.passScore,
            enteredBy: 'test',
            updatedAt: now,
          ),
      };

      final result = engine.computeStudent(
        student: student,
        subjects: subjects,
        studentMarksBySubjectId: marks,
        rules: rules,
      );

      expect(result.outOfRangeSubjects.map((s) => s.id), ['s_fr']);
      expect(result.isComplete, isFalse);
      expect(result.status, ResultStatus.incomplete);
    });

    test('assigns second round for 1-2 failed subjects and failed for 3+', () {
      const stSecond = Student(
        id: 'st_sr',
        seatNumber: '10',
        fullName: 'طالب دور ثان',
        classId: 'c_1_1',
        birthDate: '2009/01/01',
        guardianName: 'ولي أمر',
        phone: '010',
      );
      final now = DateTime(2026, 12, 22);
      final marksSr = {
        for (final s in subjects)
          s.id: MarkEntry(
            studentId: 'st_sr',
            subjectId: s.id,
            rawScore: s.id == 's_math' ? 12.0 : s.passScore + 5,
            enteredBy: 'test',
            updatedAt: now,
          ),
      };
      final resSr = engine.computeStudent(
        student: stSecond,
        subjects: subjects,
        studentMarksBySubjectId: marksSr,
        rules: rules,
      );
      expect(resSr.status, ResultStatus.secondRound);
      expect(resSr.secondRoundSubjects.length, 1);

      final marksFail = {
        for (final s in subjects)
          s.id: MarkEntry(
            studentId: 'st_sr',
            subjectId: s.id,
            rawScore: (s.id == 's_math' || s.id == 's_ar' || s.id == 's_en') ? 5.0 : s.passScore + 5,
            enteredBy: 'test',
            updatedAt: now,
          ),
      };
      final resFail = engine.computeStudent(
        student: stSecond,
        subjects: subjects,
        studentMarksBySubjectId: marksFail,
        rules: rules,
      );
      expect(resFail.status, ResultStatus.failed);
    });

    test('assigns equal ranks for tied totals (1, 1, 3)', () {
      final students = [
        const Student(id: 'a', seatNumber: '1', fullName: 'أ', classId: 'c1', birthDate: '', guardianName: '', phone: ''),
        const Student(id: 'b', seatNumber: '2', fullName: 'ب', classId: 'c1', birthDate: '', guardianName: '', phone: ''),
        const Student(id: 'c', seatNumber: '3', fullName: 'ج', classId: 'c1', birthDate: '', guardianName: '', phone: ''),
      ];
      final now = DateTime(2026, 12, 22);
      final marks = {
        'a': {for (final s in subjects) s.id: MarkEntry(studentId: 'a', subjectId: s.id, rawScore: s.maxScore, enteredBy: 't', updatedAt: now)},
        'b': {for (final s in subjects) s.id: MarkEntry(studentId: 'b', subjectId: s.id, rawScore: s.maxScore, enteredBy: 't', updatedAt: now)},
        'c': {for (final s in subjects) s.id: MarkEntry(studentId: 'c', subjectId: s.id, rawScore: s.passScore, enteredBy: 't', updatedAt: now)},
      };
      final ranked = engine.computeAllWithRanks(
        students: students,
        subjects: subjects,
        marksByStudentId: marks,
        rules: rules,
      );
      expect(ranked.firstWhere((r) => r.student.id == 'a').classRank, 1);
      expect(ranked.firstWhere((r) => r.student.id == 'b').classRank, 1);
      expect(ranked.firstWhere((r) => r.student.id == 'c').classRank, 3);
    });
  });
}
