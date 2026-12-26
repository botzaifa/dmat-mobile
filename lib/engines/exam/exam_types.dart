import '../../models/platform_module.dart';
import '../figure_sequences/figure_sequences_types.dart';
import '../latin_squares/latin_squares_types.dart';
import '../math_equations/math_equations_types.dart';
import '../subject_module/subject_module_types.dart';

enum ExamModuleId {
  figureSequences,
  mathematicalEquations,
  latinSquares,
  subjectModule,
}

extension ExamModuleIdX on ExamModuleId {
  String get id {
    switch (this) {
      case ExamModuleId.figureSequences:
        return 'figure-sequences';
      case ExamModuleId.mathematicalEquations:
        return 'mathematical-equations';
      case ExamModuleId.latinSquares:
        return 'latin-squares';
      case ExamModuleId.subjectModule:
        return 'subject-module';
    }
  }

  String get title {
    switch (this) {
      case ExamModuleId.figureSequences:
        return 'Figure Sequences';
      case ExamModuleId.mathematicalEquations:
        return 'Mathematical Equations';
      case ExamModuleId.latinSquares:
        return 'Latin Squares';
      case ExamModuleId.subjectModule:
        return 'Subject Module';
    }
  }

  static ExamModuleId fromString(String? raw) {
    return ExamModuleId.values.firstWhere(
      (e) => e.id == raw || e.name == raw,
      orElse: () => ExamModuleId.figureSequences,
    );
  }
}

enum ExamMode {
  timedModule,
  coreMock,
  subjectMock,
  fullExam,
}

extension ExamModeX on ExamMode {
  String get id {
    switch (this) {
      case ExamMode.timedModule:
        return 'timed_module';
      case ExamMode.coreMock:
        return 'core_mock';
      case ExamMode.subjectMock:
        return 'subject_mock';
      case ExamMode.fullExam:
        return 'full_exam';
    }
  }

  static ExamMode fromString(String? raw) {
    return ExamMode.values.firstWhere(
      (e) => e.id == raw || e.name == raw,
      orElse: () => ExamMode.coreMock,
    );
  }
}

enum ExamDifficultyChoice {
  mixed,
  easy,
  medium,
  hard,
}

extension ExamDifficultyChoiceX on ExamDifficultyChoice {
  String get id => name;

  String get label {
    switch (this) {
      case ExamDifficultyChoice.mixed:
        return 'Mixed (Exam Standard)';
      case ExamDifficultyChoice.easy:
        return 'Easy';
      case ExamDifficultyChoice.medium:
        return 'Medium';
      case ExamDifficultyChoice.hard:
        return 'Hard';
    }
  }

  static ExamDifficultyChoice fromString(String? raw) {
    return ExamDifficultyChoice.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => ExamDifficultyChoice.mixed,
    );
  }

  static ExamDifficultyChoice fromStudyDifficulty(StudyDifficulty d) {
    switch (d) {
      case StudyDifficulty.easy:
        return ExamDifficultyChoice.easy;
      case StudyDifficulty.medium:
        return ExamDifficultyChoice.medium;
      case StudyDifficulty.hard:
        return ExamDifficultyChoice.hard;
    }
  }
}

class ExamQuestionItem {
  const ExamQuestionItem({
    required this.kind,
    required this.id,
    required this.sectionId,
    required this.sectionTitle,
    required this.globalIndex,
    required this.sectionIndex,
    required this.correctAnswer,
    this.figurePayload,
    this.mathPayload,
    this.latinPayload,
    this.subjectPayload,
    this.subjectUnit,
  });

  final ExamModuleId kind;
  final String id;
  final ExamModuleId sectionId;
  final String sectionTitle;
  final int globalIndex;
  final int sectionIndex;
  final String correctAnswer;
  final FigureSequenceQuestion? figurePayload;
  final MathEquationQuestion? mathPayload;
  final LatinSquarePuzzle? latinPayload;
  final SubjectQuestion? subjectPayload;
  final SubjectTaskUnit? subjectUnit;

  Map<String, dynamic> toJson() => {
        'kind': kind.id,
        'id': id,
        'sectionId': sectionId.id,
        'sectionTitle': sectionTitle,
        'globalIndex': globalIndex,
        'sectionIndex': sectionIndex,
        'correctAnswer': correctAnswer,
        if (figurePayload != null) 'figurePayload': figurePayload!.toJson(),
        if (mathPayload != null) 'mathPayload': mathPayload!.toJson(),
        if (latinPayload != null) 'latinPayload': latinPayload!.toJson(),
        if (subjectPayload != null) 'subjectPayload': subjectPayload!.toJson(),
        if (subjectUnit != null) 'subjectUnit': subjectUnit!.toJson(),
      };

  factory ExamQuestionItem.fromJson(Map<String, dynamic> json) {
    final kind = ExamModuleIdX.fromString(json['kind'] as String?);
    return ExamQuestionItem(
      kind: kind,
      id: json['id'] as String,
      sectionId: ExamModuleIdX.fromString(json['sectionId'] as String?),
      sectionTitle: json['sectionTitle'] as String,
      globalIndex: json['globalIndex'] as int,
      sectionIndex: json['sectionIndex'] as int,
      correctAnswer: json['correctAnswer'] as String,
      figurePayload: json['figurePayload'] != null
          ? FigureSequenceQuestion.fromJson(
              json['figurePayload'] as Map<String, dynamic>,
            )
          : null,
      mathPayload: json['mathPayload'] != null
          ? MathEquationQuestion.fromJson(
              json['mathPayload'] as Map<String, dynamic>,
            )
          : null,
      latinPayload: json['latinPayload'] != null
          ? LatinSquarePuzzle.fromJson(
              json['latinPayload'] as Map<String, dynamic>,
            )
          : null,
      subjectPayload: json['subjectPayload'] != null
          ? SubjectQuestion.fromJson(
              json['subjectPayload'] as Map<String, dynamic>,
            )
          : null,
      subjectUnit: json['subjectUnit'] != null
          ? SubjectTaskUnit.fromJson(
              json['subjectUnit'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

class ExamSectionMeta {
  const ExamSectionMeta({
    required this.id,
    required this.title,
    required this.startIndex,
    required this.count,
  });

  final ExamModuleId id;
  final String title;
  final int startIndex;
  final int count;

  Map<String, dynamic> toJson() => {
        'id': id.id,
        'title': title,
        'startIndex': startIndex,
        'count': count,
      };

  factory ExamSectionMeta.fromJson(Map<String, dynamic> json) =>
      ExamSectionMeta(
        id: ExamModuleIdX.fromString(json['id'] as String?),
        title: json['title'] as String,
        startIndex: json['startIndex'] as int,
        count: json['count'] as int,
      );
}

class ActiveExamSession {
  const ActiveExamSession({
    required this.id,
    required this.mode,
    required this.title,
    required this.difficulty,
    this.moduleId,
    required this.startedAt,
    required this.durationMs,
    required this.deadlineAt,
    required this.sections,
    required this.questions,
    required this.currentIndex,
    required this.answers,
    required this.markedIds,
  });

  final String id;
  final ExamMode mode;
  final String title;
  final ExamDifficultyChoice difficulty;
  final ExamModuleId? moduleId;
  final int startedAt;
  final int durationMs;
  final int deadlineAt;
  final List<ExamSectionMeta> sections;
  final List<ExamQuestionItem> questions;
  final int currentIndex;
  final Map<String, String> answers;
  final List<String> markedIds;

  ActiveExamSession copyWith({
    int? currentIndex,
    Map<String, String>? answers,
    List<String>? markedIds,
  }) =>
      ActiveExamSession(
        id: id,
        mode: mode,
        title: title,
        difficulty: difficulty,
        moduleId: moduleId,
        startedAt: startedAt,
        durationMs: durationMs,
        deadlineAt: deadlineAt,
        sections: sections,
        questions: questions,
        currentIndex: currentIndex ?? this.currentIndex,
        answers: answers ?? this.answers,
        markedIds: markedIds ?? this.markedIds,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.id,
        'title': title,
        'difficulty': difficulty.id,
        if (moduleId != null) 'moduleId': moduleId!.id,
        'startedAt': startedAt,
        'durationMs': durationMs,
        'deadlineAt': deadlineAt,
        'sections': sections.map((s) => s.toJson()).toList(),
        'questions': questions.map((q) => q.toJson()).toList(),
        'currentIndex': currentIndex,
        'answers': answers,
        'markedIds': markedIds,
      };

  factory ActiveExamSession.fromJson(Map<String, dynamic> json) =>
      ActiveExamSession(
        id: json['id'] as String,
        mode: ExamModeX.fromString(json['mode'] as String?),
        title: json['title'] as String,
        difficulty:
            ExamDifficultyChoiceX.fromString(json['difficulty'] as String?),
        moduleId: json['moduleId'] != null
            ? ExamModuleIdX.fromString(json['moduleId'] as String?)
            : null,
        startedAt: json['startedAt'] as int,
        durationMs: json['durationMs'] as int,
        deadlineAt: json['deadlineAt'] as int,
        sections: (json['sections'] as List)
            .map((e) => ExamSectionMeta.fromJson(e as Map<String, dynamic>))
            .toList(),
        questions: (json['questions'] as List)
            .map((e) => ExamQuestionItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        currentIndex: json['currentIndex'] as int? ?? 0,
        answers: Map<String, String>.from(
          (json['answers'] as Map?) ?? const {},
        ),
        markedIds: List<String>.from((json['markedIds'] as List?) ?? const []),
      );
}

class SectionPerformance {
  const SectionPerformance({
    required this.sectionId,
    required this.sectionTitle,
    required this.totalQuestions,
    required this.attemptedCount,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
    required this.accuracy,
  });

  final ExamModuleId sectionId;
  final String sectionTitle;
  final int totalQuestions;
  final int attemptedCount;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;
  final int accuracy;

  Map<String, dynamic> toJson() => {
        'sectionId': sectionId.id,
        'sectionTitle': sectionTitle,
        'totalQuestions': totalQuestions,
        'attemptedCount': attemptedCount,
        'correctCount': correctCount,
        'incorrectCount': incorrectCount,
        'unansweredCount': unansweredCount,
        'accuracy': accuracy,
      };

  factory SectionPerformance.fromJson(Map<String, dynamic> json) =>
      SectionPerformance(
        sectionId: ExamModuleIdX.fromString(json['sectionId'] as String?),
        sectionTitle: json['sectionTitle'] as String,
        totalQuestions: json['totalQuestions'] as int,
        attemptedCount: json['attemptedCount'] as int,
        correctCount: json['correctCount'] as int,
        incorrectCount: json['incorrectCount'] as int,
        unansweredCount: json['unansweredCount'] as int,
        accuracy: json['accuracy'] as int,
      );
}

class GradedExamQuestion {
  const GradedExamQuestion({
    required this.question,
    required this.selectedAnswer,
    required this.isAttempted,
    required this.isCorrect,
    required this.isMarked,
  });

  final ExamQuestionItem question;
  final String? selectedAnswer;
  final bool isAttempted;
  final bool isCorrect;
  final bool isMarked;

  Map<String, dynamic> toJson() => {
        'question': question.toJson(),
        'selectedAnswer': selectedAnswer,
        'isAttempted': isAttempted,
        'isCorrect': isCorrect,
        'isMarked': isMarked,
      };

  factory GradedExamQuestion.fromJson(Map<String, dynamic> json) =>
      GradedExamQuestion(
        question: ExamQuestionItem.fromJson(
          json['question'] as Map<String, dynamic>,
        ),
        selectedAnswer: json['selectedAnswer'] as String?,
        isAttempted: json['isAttempted'] as bool,
        isCorrect: json['isCorrect'] as bool,
        isMarked: json['isMarked'] as bool,
      );
}

class CompletedExamResult {
  const CompletedExamResult({
    required this.id,
    required this.mode,
    required this.title,
    required this.difficulty,
    this.moduleId,
    required this.startedAt,
    required this.submittedAt,
    required this.durationMs,
    required this.timeTakenMs,
    required this.autoSubmitted,
    required this.totalQuestions,
    required this.attemptedCount,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
    required this.accuracy,
    required this.sectionPerformance,
    required this.gradedQuestions,
  });

  final String id;
  final ExamMode mode;
  final String title;
  final ExamDifficultyChoice difficulty;
  final ExamModuleId? moduleId;
  final int startedAt;
  final int submittedAt;
  final int durationMs;
  final int timeTakenMs;
  final bool autoSubmitted;
  final int totalQuestions;
  final int attemptedCount;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;
  final int accuracy;
  final List<SectionPerformance> sectionPerformance;
  final List<GradedExamQuestion> gradedQuestions;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.id,
        'title': title,
        'difficulty': difficulty.id,
        if (moduleId != null) 'moduleId': moduleId!.id,
        'startedAt': startedAt,
        'submittedAt': submittedAt,
        'durationMs': durationMs,
        'timeTakenMs': timeTakenMs,
        'autoSubmitted': autoSubmitted,
        'totalQuestions': totalQuestions,
        'attemptedCount': attemptedCount,
        'correctCount': correctCount,
        'incorrectCount': incorrectCount,
        'unansweredCount': unansweredCount,
        'accuracy': accuracy,
        'sectionPerformance': sectionPerformance.map((s) => s.toJson()).toList(),
        'gradedQuestions': gradedQuestions.map((g) => g.toJson()).toList(),
      };

  factory CompletedExamResult.fromJson(Map<String, dynamic> json) =>
      CompletedExamResult(
        id: json['id'] as String,
        mode: ExamModeX.fromString(json['mode'] as String?),
        title: json['title'] as String,
        difficulty:
            ExamDifficultyChoiceX.fromString(json['difficulty'] as String?),
        moduleId: json['moduleId'] != null
            ? ExamModuleIdX.fromString(json['moduleId'] as String?)
            : null,
        startedAt: json['startedAt'] as int,
        submittedAt: json['submittedAt'] as int,
        durationMs: json['durationMs'] as int,
        timeTakenMs: json['timeTakenMs'] as int,
        autoSubmitted: json['autoSubmitted'] as bool,
        totalQuestions: json['totalQuestions'] as int,
        attemptedCount: json['attemptedCount'] as int,
        correctCount: json['correctCount'] as int,
        incorrectCount: json['incorrectCount'] as int,
        unansweredCount: json['unansweredCount'] as int,
        accuracy: json['accuracy'] as int,
        sectionPerformance: (json['sectionPerformance'] as List)
            .map((e) => SectionPerformance.fromJson(e as Map<String, dynamic>))
            .toList(),
        gradedQuestions: (json['gradedQuestions'] as List)
            .map((e) => GradedExamQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class ExamHistorySummary {
  const ExamHistorySummary({
    required this.id,
    required this.mode,
    required this.title,
    required this.difficulty,
    this.moduleId,
    required this.submittedAt,
    required this.durationMs,
    required this.timeTakenMs,
    required this.autoSubmitted,
    required this.totalQuestions,
    required this.attemptedCount,
    required this.correctCount,
    required this.incorrectCount,
    required this.unansweredCount,
    required this.accuracy,
    required this.sectionPerformance,
  });

  final String id;
  final ExamMode mode;
  final String title;
  final ExamDifficultyChoice difficulty;
  final ExamModuleId? moduleId;
  final int submittedAt;
  final int durationMs;
  final int timeTakenMs;
  final bool autoSubmitted;
  final int totalQuestions;
  final int attemptedCount;
  final int correctCount;
  final int incorrectCount;
  final int unansweredCount;
  final int accuracy;
  final List<SectionPerformance> sectionPerformance;

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.id,
        'title': title,
        'difficulty': difficulty.id,
        if (moduleId != null) 'moduleId': moduleId!.id,
        'submittedAt': submittedAt,
        'durationMs': durationMs,
        'timeTakenMs': timeTakenMs,
        'autoSubmitted': autoSubmitted,
        'totalQuestions': totalQuestions,
        'attemptedCount': attemptedCount,
        'correctCount': correctCount,
        'incorrectCount': incorrectCount,
        'unansweredCount': unansweredCount,
        'accuracy': accuracy,
        'sectionPerformance': sectionPerformance.map((s) => s.toJson()).toList(),
      };

  factory ExamHistorySummary.fromJson(Map<String, dynamic> json) =>
      ExamHistorySummary(
        id: json['id'] as String,
        mode: ExamModeX.fromString(json['mode'] as String?),
        title: json['title'] as String,
        difficulty:
            ExamDifficultyChoiceX.fromString(json['difficulty'] as String?),
        moduleId: json['moduleId'] != null
            ? ExamModuleIdX.fromString(json['moduleId'] as String?)
            : null,
        submittedAt: json['submittedAt'] as int,
        durationMs: json['durationMs'] as int,
        timeTakenMs: json['timeTakenMs'] as int,
        autoSubmitted: json['autoSubmitted'] as bool,
        totalQuestions: json['totalQuestions'] as int,
        attemptedCount: json['attemptedCount'] as int,
        correctCount: json['correctCount'] as int,
        incorrectCount: json['incorrectCount'] as int,
        unansweredCount: json['unansweredCount'] as int,
        accuracy: json['accuracy'] as int,
        sectionPerformance: (json['sectionPerformance'] as List)
            .map((e) => SectionPerformance.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

enum FullExamStage { core, breakStage, subject }

class FullExamFlowState {
  const FullExamFlowState({
    required this.id,
    required this.stage,
    required this.coreDifficulty,
    required this.subjectTier,
    required this.subjectDiscipline,
    this.coreResult,
    this.breakStartedAt,
    this.breakDeadlineAt,
  });

  final String id;
  final FullExamStage stage;
  final ExamDifficultyChoice coreDifficulty;
  final SubjectTierFilter subjectTier;
  final SubjectDisciplineFilter subjectDiscipline;
  final CompletedExamResult? coreResult;
  final int? breakStartedAt;
  final int? breakDeadlineAt;

  FullExamFlowState copyWith({
    FullExamStage? stage,
    CompletedExamResult? coreResult,
    int? breakStartedAt,
    int? breakDeadlineAt,
  }) =>
      FullExamFlowState(
        id: id,
        stage: stage ?? this.stage,
        coreDifficulty: coreDifficulty,
        subjectTier: subjectTier,
        subjectDiscipline: subjectDiscipline,
        coreResult: coreResult ?? this.coreResult,
        breakStartedAt: breakStartedAt ?? this.breakStartedAt,
        breakDeadlineAt: breakDeadlineAt ?? this.breakDeadlineAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'stage': stage.name,
        'coreDifficulty': coreDifficulty.id,
        'subjectTier': subjectTier.id,
        'subjectDiscipline': subjectDiscipline.id,
        if (coreResult != null) 'coreResult': coreResult!.toJson(),
        'breakStartedAt': breakStartedAt,
        'breakDeadlineAt': breakDeadlineAt,
      };

  factory FullExamFlowState.fromJson(Map<String, dynamic> json) {
    final stageStr = json['stage'] as String? ?? 'core';
    final stage = stageStr == 'breakStage' || stageStr == 'break'
        ? FullExamStage.breakStage
        : stageStr == 'subject'
            ? FullExamStage.subject
            : FullExamStage.core;
    return FullExamFlowState(
      id: json['id'] as String,
      stage: stage,
      coreDifficulty:
          ExamDifficultyChoiceX.fromString(json['coreDifficulty'] as String?),
      subjectTier:
          SubjectTierFilterX.fromString(json['subjectTier'] as String?),
      subjectDiscipline: SubjectDisciplineFilterX.fromString(
        json['subjectDiscipline'] as String?,
      ),
      coreResult: json['coreResult'] != null
          ? CompletedExamResult.fromJson(
              json['coreResult'] as Map<String, dynamic>,
            )
          : null,
      breakStartedAt: json['breakStartedAt'] as int?,
      breakDeadlineAt: json['breakDeadlineAt'] as int?,
    );
  }
}
