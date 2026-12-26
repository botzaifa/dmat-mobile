import 'dart:math';

import '../../models/platform_module.dart';
import '../figure_sequences/figure_sequences_generator.dart';
import '../latin_squares/latin_squares_generator.dart';
import '../math_equations/math_equations_generator.dart';
import '../subject_module/subject_module_generator.dart'
    hide subjectMockDurationMinutes;
import '../subject_module/subject_module_types.dart';
import 'exam_timer.dart';
import 'exam_types.dart';

final _rng = Random();

String _tag() => _rng.nextInt(1 << 28).toRadixString(36);

List<({StudyDifficulty difficulty, int count})> _getDifficultyCounts(
  ExamDifficultyChoice choice,
  int total,
) {
  if (choice != ExamDifficultyChoice.mixed) {
    final diff = choice == ExamDifficultyChoice.easy
        ? StudyDifficulty.easy
        : choice == ExamDifficultyChoice.hard
            ? StudyDifficulty.hard
            : StudyDifficulty.medium;
    return [(difficulty: diff, count: total)];
  }
  final easyCount = (total * 0.3).round();
  final hardCount = (total * 0.3).round();
  final mediumCount = total - easyCount - hardCount;
  return [
    (difficulty: StudyDifficulty.easy, count: easyCount),
    (difficulty: StudyDifficulty.medium, count: mediumCount),
    (difficulty: StudyDifficulty.hard, count: hardCount),
  ];
}

class SeenSignatureCallbacks {
  SeenSignatureCallbacks({
    required this.getSeen,
    required this.recordSeen,
  });

  final Set<String> Function(ExamModuleId moduleId) getSeen;
  final void Function(ExamModuleId moduleId, List<String> signatures)
      recordSeen;
}

List<ExamQuestionItem> _generateSectionItems(
  ExamModuleId moduleId,
  String sectionTitle,
  ExamDifficultyChoice difficultyChoice,
  int count,
  int globalOffset,
  SeenSignatureCallbacks? callbacks,
) {
  final breakdown = _getDifficultyCounts(difficultyChoice, count);
  final items = <ExamQuestionItem>[];
  int sectionIdx = 0;
  final seen = Set<String>.from(callbacks?.getSeen(moduleId) ?? const {});
  final newSigs = <String>[];

  if (moduleId == ExamModuleId.figureSequences) {
    for (final part in breakdown) {
      if (part.count <= 0) continue;
      final generated = generateFigureSessionQuestions(
        part.difficulty,
        seenSignatures: seen,
        count: part.count,
      );
      for (final q in generated) {
        seen.add(q.signature);
        newSigs.add(q.signature);
        items.add(
          ExamQuestionItem(
            kind: ExamModuleId.figureSequences,
            id: 'exam-fs-${globalOffset + sectionIdx}-${q.id}',
            sectionId: ExamModuleId.figureSequences,
            sectionTitle: sectionTitle,
            globalIndex: globalOffset + sectionIdx,
            sectionIndex: sectionIdx,
            correctAnswer: q.answer,
            figurePayload: q,
          ),
        );
        sectionIdx++;
      }
    }
    callbacks?.recordSeen(moduleId, newSigs);
    return items;
  }

  if (moduleId == ExamModuleId.mathematicalEquations) {
    for (final part in breakdown) {
      if (part.count <= 0) continue;
      final generated = generateMathSessionQuestions(
        part.difficulty,
        seenSignatures: seen,
        count: part.count,
      );
      for (final q in generated) {
        seen.add(q.signature);
        newSigs.add(q.signature);
        items.add(
          ExamQuestionItem(
            kind: ExamModuleId.mathematicalEquations,
            id: 'exam-me-${globalOffset + sectionIdx}-${q.id}',
            sectionId: ExamModuleId.mathematicalEquations,
            sectionTitle: sectionTitle,
            globalIndex: globalOffset + sectionIdx,
            sectionIndex: sectionIdx,
            correctAnswer: q.answer,
            mathPayload: q,
          ),
        );
        sectionIdx++;
      }
    }
    callbacks?.recordSeen(moduleId, newSigs);
    return items;
  }

  for (final part in breakdown) {
    if (part.count <= 0) continue;
    final generated = generateLatinSessionPuzzles(
      part.difficulty,
      seenSignatures: seen,
      count: part.count,
    );
    for (final p in generated) {
      seen.add(p.signature);
      newSigs.add(p.signature);
      items.add(
        ExamQuestionItem(
          kind: ExamModuleId.latinSquares,
          id: 'exam-ls-${globalOffset + sectionIdx}-${p.id}',
          sectionId: ExamModuleId.latinSquares,
          sectionTitle: sectionTitle,
          globalIndex: globalOffset + sectionIdx,
          sectionIndex: sectionIdx,
          correctAnswer: p.answer,
          latinPayload: p,
        ),
      );
      sectionIdx++;
    }
  }
  callbacks?.recordSeen(moduleId, newSigs);
  return items;
}

List<ExamQuestionItem> _generateSubjectItems({
  required SubjectTierFilter tier,
  required SubjectDisciplineFilter discipline,
  required String sectionTitle,
  required int count,
  required int globalOffset,
  SeenSignatureCallbacks? callbacks,
}) {
  final seen = Set<String>.from(
    callbacks?.getSeen(ExamModuleId.subjectModule) ?? const {},
  );
  final generated = generateSubjectSessionData(
    tier: tier,
    discipline: discipline,
    targetQuestionCount: count,
    seenSignatures: seen,
  );

  final unitMap = <String, SubjectTaskUnit>{
    for (final u in generated.units) u.id: u,
  };

  final orderedQuestions = tier == SubjectTierFilter.mixed
      ? [
          ...generated.questions.where((q) => q.tier == SubjectTier.basic),
          ...generated.questions.where((q) => q.tier == SubjectTier.advanced),
        ]
      : generated.questions;

  callbacks?.recordSeen(
    ExamModuleId.subjectModule,
    orderedQuestions.map((q) => q.signature).toList(),
  );

  return List<ExamQuestionItem>.generate(orderedQuestions.length, (idx) {
    final q = orderedQuestions[idx];
    return ExamQuestionItem(
      kind: ExamModuleId.subjectModule,
      id: 'exam-sm-${globalOffset + idx}-${q.id}',
      sectionId: ExamModuleId.subjectModule,
      sectionTitle: sectionTitle,
      globalIndex: globalOffset + idx,
      sectionIndex: idx,
      correctAnswer: q.answer,
      subjectPayload: q,
      subjectUnit: unitMap[q.unitId],
    );
  });
}

ActiveExamSession createTimedModuleSession({
  required ExamModuleId moduleId,
  required StudyDifficulty difficulty,
  required int durationMinutes,
  int? questionCount,
  SubjectTierFilter? subjectTier,
  SubjectDisciplineFilter subjectDiscipline = SubjectDisciplineFilter.all,
  int? now,
  SeenSignatureCallbacks? callbacks,
}) {
  final qCount =
      questionCount ?? (moduleId == ExamModuleId.subjectModule ? 15 : 20);
  final ts = now ?? DateTime.now().millisecondsSinceEpoch;
  final title = moduleId.title;

  final questions = moduleId == ExamModuleId.subjectModule
      ? _generateSubjectItems(
          tier: subjectTier ??
              (difficulty == StudyDifficulty.easy
                  ? SubjectTierFilter.basic
                  : difficulty == StudyDifficulty.hard
                      ? SubjectTierFilter.advanced
                      : SubjectTierFilter.mixed),
          discipline: subjectDiscipline,
          sectionTitle: title,
          count: qCount,
          globalOffset: 0,
          callbacks: callbacks,
        )
      : _generateSectionItems(
          moduleId,
          title,
          ExamDifficultyChoiceX.fromStudyDifficulty(difficulty),
          qCount,
          0,
          callbacks,
        );

  final durationMs = max(1, durationMinutes) * 60 * 1000;

  return ActiveExamSession(
    id: 'timed-${moduleId.id}-$ts-${_tag()}',
    mode: ExamMode.timedModule,
    title: '$title · Timed Practice',
    difficulty: ExamDifficultyChoiceX.fromStudyDifficulty(difficulty),
    moduleId: moduleId,
    startedAt: ts,
    durationMs: durationMs,
    deadlineAt: ts + durationMs,
    sections: [
      ExamSectionMeta(
        id: moduleId,
        title: title,
        startIndex: 0,
        count: questions.length,
      ),
    ],
    questions: questions,
    currentIndex: 0,
    answers: const {},
    markedIds: const [],
  );
}

ActiveExamSession createSubjectMockExamSession({
  SubjectTierFilter tier = SubjectTierFilter.mixed,
  SubjectDisciplineFilter discipline = SubjectDisciplineFilter.all,
  int questionCount = subjectMockQuestionCount,
  ExamMode mode = ExamMode.subjectMock,
  String? title,
  int? now,
  SeenSignatureCallbacks? callbacks,
}) {
  final ts = now ?? DateTime.now().millisecondsSinceEpoch;
  const durationMs = subjectMockDurationMinutes * 60 * 1000;
  final sectionTitle = discipline == SubjectDisciplineFilter.all
      ? subjectModuleBlueprint.sections[0].title
      : 'Subject Module · ${discipline.label}';

  final questions = _generateSubjectItems(
    tier: tier,
    discipline: discipline,
    sectionTitle: sectionTitle,
    count: questionCount,
    globalOffset: 0,
    callbacks: callbacks,
  );

  final difficulty = tier == SubjectTierFilter.basic
      ? ExamDifficultyChoice.easy
      : tier == SubjectTierFilter.advanced
          ? ExamDifficultyChoice.hard
          : ExamDifficultyChoice.mixed;

  return ActiveExamSession(
    id: 'mock-subject-$ts-${_tag()}',
    mode: mode,
    title: title ?? subjectModuleBlueprint.title,
    difficulty: difficulty,
    moduleId: ExamModuleId.subjectModule,
    startedAt: ts,
    durationMs: durationMs,
    deadlineAt: ts + durationMs,
    sections: [
      ExamSectionMeta(
        id: ExamModuleId.subjectModule,
        title: sectionTitle,
        startIndex: 0,
        count: questions.length,
      ),
    ],
    questions: questions,
    currentIndex: 0,
    answers: const {},
    markedIds: const [],
  );
}

ActiveExamSession createCoreMockExamSession({
  ExamDifficultyChoice difficulty = ExamDifficultyChoice.mixed,
  ExamMode mode = ExamMode.coreMock,
  String? title,
  int? now,
  SeenSignatureCallbacks? callbacks,
}) {
  final ts = now ?? DateTime.now().millisecondsSinceEpoch;
  final durationMs = coreModuleBlueprint.durationMinutes * 60 * 1000;

  final sections = <ExamSectionMeta>[];
  final allQuestions = <ExamQuestionItem>[];

  for (final sec in coreModuleBlueprint.sections) {
    final startIndex = allQuestions.length;
    final items = _generateSectionItems(
      sec.moduleId,
      sec.title,
      difficulty,
      sec.questionCount,
      startIndex,
      callbacks,
    );
    sections.add(
      ExamSectionMeta(
        id: sec.moduleId,
        title: sec.title,
        startIndex: startIndex,
        count: items.length,
      ),
    );
    allQuestions.addAll(items);
  }

  return ActiveExamSession(
    id: 'mock-core-$ts-${_tag()}',
    mode: mode,
    title: title ?? coreModuleBlueprint.title,
    difficulty: difficulty,
    startedAt: ts,
    durationMs: durationMs,
    deadlineAt: ts + durationMs,
    sections: sections,
    questions: allQuestions,
    currentIndex: 0,
    answers: const {},
    markedIds: const [],
  );
}
