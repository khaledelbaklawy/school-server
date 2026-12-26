import '../domain/models/models.dart';

/// Result for a single subject of a student.
class SubjectResult {
  final Subject subject;
  final double? score;
  final double percentage;
  final double lostMarks;
  final bool isOutOfRange;
  final bool isMissing;
  final bool isPassed;

  const SubjectResult({
    required this.subject,
    required this.score,
    required this.percentage,
    required this.lostMarks,
    required this.isOutOfRange,
    required this.isMissing,
    required this.isPassed,
  });
}

/// Complete computed result for a single student.
class StudentComputedResult {
  final Student student;
  final List<SubjectResult> subjectResults;
  final double totalScore;
  final double maxTotalScore;
  final double percentage;
  final String gradeLabel;
  final ResultStatus status;
  final List<Subject> secondRoundSubjects;
  final List<Subject> missingSubjects;
  final List<Subject> outOfRangeSubjects;
  final int classRank;
  final int schoolRank;

  const StudentComputedResult({
    required this.student,
    required this.subjectResults,
    required this.totalScore,
    required this.maxTotalScore,
    required this.percentage,
    required this.gradeLabel,
    required this.status,
    required this.secondRoundSubjects,
    required this.missingSubjects,
    required this.outOfRangeSubjects,
    this.classRank = 0,
    this.schoolRank = 0,
  });

  bool get isComplete => missingSubjects.isEmpty && outOfRangeSubjects.isEmpty;

  StudentComputedResult copyWithRank({int? classRank, int? schoolRank}) {
    return StudentComputedResult(
      student: student,
      subjectResults: subjectResults,
      totalScore: totalScore,
      maxTotalScore: maxTotalScore,
      percentage: percentage,
      gradeLabel: gradeLabel,
      status: status,
      secondRoundSubjects: secondRoundSubjects,
      missingSubjects: missingSubjects,
      outOfRangeSubjects: outOfRangeSubjects,
      classRank: classRank ?? this.classRank,
      schoolRank: schoolRank ?? this.schoolRank,
    );
  }
}

class SchoolStatistics {
  final int totalStudents;
  final int completedStudents;
  final int passedCount;
  final int secondRoundCount;
  final int failedCount;
  final int outOfRangeCount;
  final int incompleteCount;
  final double overallPassRate;
  final Map<String, int> gradeDistribution;
  final Map<String, double> classPassRates;
  final Map<String, int> classCompletedCounts;
  final Map<String, int> classTotalCounts;
  final Map<String, double> subjectPassRates;
  final Map<String, int> totalBuckets;
  final List<StudentComputedResult> topStudents;

  const SchoolStatistics({
    required this.totalStudents,
    required this.completedStudents,
    required this.passedCount,
    required this.secondRoundCount,
    required this.failedCount,
    required this.outOfRangeCount,
    required this.incompleteCount,
    required this.overallPassRate,
    required this.gradeDistribution,
    required this.classPassRates,
    required this.classCompletedCounts,
    required this.classTotalCounts,
    required this.subjectPassRates,
    required this.totalBuckets,
    required this.topStudents,
  });
}

/// Pure Dart calculation engine with zero Flutter dependencies.
/// Implements every formula from the specification once, in one place.
class CalculationEngine {
  const CalculationEngine();

  /// Weighted score formula from the specification:
  /// (rawScore / element.maxScore) * element.weightPercent
  /// Missing score counts as 0.0 and should be flagged by caller.
  double weightedElementScore({
    required double? rawScore,
    required GradeElement element,
  }) {
    if (rawScore == null || element.maxScore <= 0) return 0.0;
    return (rawScore / element.maxScore) * element.weightPercent;
  }

  /// Calculates a subject's weighted percentage total across the 6 grade elements.
  ({double total, bool hasMissing}) calculateWeightedSubjectTotal({
    required Map<String, double?> rawElementScores,
    required List<GradeElement> elements,
  }) {
    double total = 0.0;
    bool hasMissing = false;
    for (final el in elements) {
      final raw = rawElementScores[el.id];
      if (raw == null) {
        hasMissing = true;
      } else {
        total += weightedElementScore(rawScore: raw, element: el);
      }
    }
    return (total: total, hasMissing: hasMissing);
  }

  /// Resolves the grade band label from the active RuleSetVersion (no hardcoded thresholds).
  String resolveGradeLabel(double percentage, RuleSetVersion rules) {
    final sorted = [...rules.gradeBands]
      ..sort((a, b) => b.minPercentage.compareTo(a.minPercentage));
    for (final band in sorted) {
      if (percentage >= band.minPercentage) {
        return band.name;
      }
    }
    return sorted.isNotEmpty ? sorted.last.name : 'ضعيف';
  }

  /// Computes a student's complete result from active subjects, marks, and rule snapshot.
  StudentComputedResult computeStudent({
    required Student student,
    required List<Subject> subjects,
    required Map<String, MarkEntry> studentMarksBySubjectId,
    required RuleSetVersion rules,
  }) {
    final activeSubjects = subjects.where((s) => s.isEnabled).toList();
    final subjectResults = <SubjectResult>[];
    final secondRoundSubjects = <Subject>[];
    final missingSubjects = <Subject>[];
    final outOfRangeSubjects = <Subject>[];

    double totalScore = 0.0;
    double maxTotalScore = 0.0;

    for (final subject in activeSubjects) {
      final entry = studentMarksBySubjectId[subject.id];
      final score = entry?.rawScore;
      final isMissing = score == null;
      final isOutOfRange = score != null && (score < 0 || score > subject.maxScore);
      final percentage = (score != null && subject.maxScore > 0)
          ? (score / subject.maxScore) * 100.0
          : 0.0;
      final lostMarks = score != null ? (subject.maxScore - score) : subject.maxScore;

      bool isPassed = false;
      if (!isMissing && !isOutOfRange) {
        final meetsPassScore = score >= subject.passScore;
        final meetsQuarterRule = !rules.enforceQuarterMarkRule ||
            score >= (subject.maxScore * rules.minExamPaperRatio);
        isPassed = meetsPassScore && meetsQuarterRule;
      }

      if (isMissing) {
        missingSubjects.add(subject);
      } else if (isOutOfRange) {
        outOfRangeSubjects.add(subject);
      } else if (!isPassed) {
        secondRoundSubjects.add(subject);
      }

      if (subject.includeInTotal) {
        maxTotalScore += subject.maxScore;
        if (score != null && !isOutOfRange) {
          totalScore += score;
        }
      }

      subjectResults.add(
        SubjectResult(
          subject: subject,
          score: score,
          percentage: percentage,
          lostMarks: lostMarks < 0 ? 0 : lostMarks,
          isOutOfRange: isOutOfRange,
          isMissing: isMissing,
          isPassed: isPassed,
        ),
      );
    }

    final totalPct = maxTotalScore > 0 ? (totalScore / maxTotalScore) * 100.0 : 0.0;
    final gradeLabel = resolveGradeLabel(totalPct, rules);

    final ResultStatus status;
    if (missingSubjects.isNotEmpty || outOfRangeSubjects.isNotEmpty) {
      status = ResultStatus.incomplete;
    } else if (secondRoundSubjects.isEmpty && totalPct >= (rules.passRatio * 100)) {
      status = ResultStatus.passed;
    } else if (secondRoundSubjects.length <= rules.maxFailedForSecondRound) {
      status = ResultStatus.secondRound;
    } else {
      status = ResultStatus.failed;
    }

    return StudentComputedResult(
      student: student,
      subjectResults: subjectResults,
      totalScore: totalScore,
      maxTotalScore: maxTotalScore,
      percentage: totalPct,
      gradeLabel: gradeLabel,
      status: status,
      secondRoundSubjects: secondRoundSubjects,
      missingSubjects: missingSubjects,
      outOfRangeSubjects: outOfRangeSubjects,
    );
  }

  /// Computes all student results with competition ranking (ties share same rank).
  List<StudentComputedResult> computeAllWithRanks({
    required List<Student> students,
    required List<Subject> subjects,
    required Map<String, Map<String, MarkEntry>> marksByStudentId,
    required RuleSetVersion rules,
  }) {
    final results = students
        .map(
          (st) => computeStudent(
            student: st,
            subjects: subjects,
            studentMarksBySubjectId: marksByStudentId[st.id] ?? const {},
            rules: rules,
          ),
        )
        .toList();

    // School-wide ranking (only completed results get ranked)
    final rankedSchool = results.where((r) => r.isComplete).toList()
      ..sort((a, b) => b.totalScore.compareTo(a.totalScore));
    final schoolRankMap = _assignRanksWithTies(rankedSchool);

    // Per-class ranking
    final classRankMap = <String, int>{};
    final classIds = results.map((r) => r.student.classId).toSet();
    for (final cid in classIds) {
      final inClass = results
          .where((r) => r.student.classId == cid && r.isComplete)
          .toList()
        ..sort((a, b) => b.totalScore.compareTo(a.totalScore));
      classRankMap.addAll(_assignRanksWithTies(inClass));
    }

    return results
        .map(
          (r) => r.copyWithRank(
            classRank: classRankMap[r.student.id] ?? 0,
            schoolRank: schoolRankMap[r.student.id] ?? 0,
          ),
        )
        .toList();
  }

  Map<String, int> _assignRanksWithTies(List<StudentComputedResult> sortedDesc) {
    final map = <String, int>{};
    int currentRank = 0;
    double? previousScore;
    for (int i = 0; i < sortedDesc.length; i++) {
      final score = sortedDesc[i].totalScore;
      if (previousScore == null || score != previousScore) {
        currentRank = i + 1;
        previousScore = score;
      }
      map[sortedDesc[i].student.id] = currentRank;
    }
    return map;
  }

  SchoolStatistics computeStatistics({
    required List<StudentComputedResult> results,
    required List<SchoolClass> classes,
    required List<Subject> subjects,
    required RuleSetVersion rules,
  }) {
    final completed = results.where((r) => r.isComplete).toList();
    final passedCount = completed.where((r) => r.status == ResultStatus.passed).length;
    final secondRoundCount = completed.where((r) => r.status == ResultStatus.secondRound).length;
    final failedCount = completed.where((r) => r.status == ResultStatus.failed).length;
    final incompleteCount = results.where((r) => r.missingSubjects.isNotEmpty).length;
    final outOfRangeCount = results.fold<int>(0, (acc, r) => acc + r.outOfRangeSubjects.length);

    final overallPassRate =
        completed.isEmpty ? 0.0 : (passedCount / completed.length) * 100.0;

    final gradeDistribution = <String, int>{
      for (final b in rules.gradeBands) b.name: 0,
    };
    for (final r in completed) {
      gradeDistribution[r.gradeLabel] = (gradeDistribution[r.gradeLabel] ?? 0) + 1;
    }

    final classPassRates = <String, double>{};
    final classCompletedCounts = <String, int>{};
    final classTotalCounts = <String, int>{};
    for (final c in classes) {
      final inClass = results.where((r) => r.student.classId == c.id).toList();
      final inClassDone = inClass.where((r) => r.isComplete).toList();
      final inClassPass = inClassDone.where((r) => r.status == ResultStatus.passed).length;
      classTotalCounts[c.id] = inClass.length;
      classCompletedCounts[c.id] = inClassDone.length;
      classPassRates[c.id] =
          inClassDone.isEmpty ? 0.0 : (inClassPass / inClassDone.length) * 100.0;
    }

    final subjectPassRates = <String, double>{};
    for (final s in subjects.where((s) => s.isEnabled && s.includeInTotal)) {
      int valid = 0;
      int passed = 0;
      for (final r in results) {
        final sr = r.subjectResults.where((x) => x.subject.id == s.id).firstOrNull;
        if (sr != null && !sr.isMissing && !sr.isOutOfRange) {
          valid++;
          if (sr.isPassed) passed++;
        }
      }
      subjectPassRates[s.id] = valid == 0 ? 0.0 : (passed / valid) * 100.0;
    }

    // Score distribution buckets relative to maxTotalScore
    final maxTotal = subjects
        .where((s) => s.isEnabled && s.includeInTotal)
        .fold<double>(0.0, (a, b) => a + b.maxScore);
    final b1 = (maxTotal * 0.9).round();
    final b2 = (maxTotal * 0.8).round();
    final b3 = (maxTotal * 0.7).round();
    final b4 = (maxTotal * 0.6).round();
    final b5 = (maxTotal * 0.5).round();
    final totalBuckets = <String, int>{
      '$b1-${maxTotal.round()}': 0,
      '$b2-$b1': 0,
      '$b3-$b2': 0,
      '$b4-$b3': 0,
      '$b5-$b4': 0,
      '<$b5': 0,
    };
    for (final r in completed) {
      final t = r.totalScore;
      if (t >= b1) {
        totalBuckets['$b1-${maxTotal.round()}'] = totalBuckets['$b1-${maxTotal.round()}']! + 1;
      } else if (t >= b2) {
        totalBuckets['$b2-$b1'] = totalBuckets['$b2-$b1']! + 1;
      } else if (t >= b3) {
        totalBuckets['$b3-$b2'] = totalBuckets['$b3-$b2']! + 1;
      } else if (t >= b4) {
        totalBuckets['$b4-$b3'] = totalBuckets['$b4-$b3']! + 1;
      } else if (t >= b5) {
        totalBuckets['$b5-$b4'] = totalBuckets['$b5-$b4']! + 1;
      } else {
        totalBuckets['<$b5'] = totalBuckets['<$b5']! + 1;
      }
    }

    final topStudents = [...completed]..sort((a, b) => b.totalScore.compareTo(a.totalScore));

    return SchoolStatistics(
      totalStudents: results.length,
      completedStudents: completed.length,
      passedCount: passedCount,
      secondRoundCount: secondRoundCount,
      failedCount: failedCount,
      outOfRangeCount: outOfRangeCount,
      incompleteCount: incompleteCount,
      overallPassRate: overallPassRate,
      gradeDistribution: gradeDistribution,
      classPassRates: classPassRates,
      classCompletedCounts: classCompletedCounts,
      classTotalCounts: classTotalCounts,
      subjectPassRates: subjectPassRates,
      totalBuckets: totalBuckets,
      topStudents: topStudents.take(5).toList(),
    );
  }
}
