import '../../models/platform_module.dart';

const List<String> latinSymbols = ['A', 'B', 'C', 'D', 'E'];
const List<String> latinColumnLabels = ['α', 'β', 'γ', 'δ', 'ε'];
const List<String> latinRowLabels = ['1', '2', '3', '4', '5'];
const int latinGridSize = 5;
const int latinQuestionsPerSession = 20;

String formatCellCoordinate(int row, int col) {
  final colLabel = (col >= 0 && col < latinColumnLabels.length)
      ? latinColumnLabels[col]
      : '${col + 1}';
  final rowLabel = (row >= 0 && row < latinRowLabels.length)
      ? latinRowLabels[row]
      : '${row + 1}';
  return '$colLabel$rowLabel';
}

enum DeductionMethod {
  singles,
  subsets,
  contradiction,
}

class PuzzleAnalysis {
  const PuzzleAnalysis({
    required this.clueCount,
    required this.initialTargetCandidates,
    required this.wavesToTarget,
    required this.cellsSolvedBeforeTarget,
    required this.deductionStepsToTarget,
    required this.usedSubsets,
    required this.solvedBy,
    required this.steps,
  });

  final int clueCount;
  final int initialTargetCandidates;
  final int wavesToTarget;
  final int cellsSolvedBeforeTarget;
  final int deductionStepsToTarget;
  final bool usedSubsets;
  final DeductionMethod solvedBy;
  final List<String> steps;

  Map<String, dynamic> toJson() => {
        'clueCount': clueCount,
        'initialTargetCandidates': initialTargetCandidates,
        'wavesToTarget': wavesToTarget,
        'cellsSolvedBeforeTarget': cellsSolvedBeforeTarget,
        'deductionStepsToTarget': deductionStepsToTarget,
        'usedSubsets': usedSubsets,
        'solvedBy': solvedBy.name,
        'steps': steps,
      };

  factory PuzzleAnalysis.fromJson(Map<String, dynamic> json) {
    final methodStr = json['solvedBy'] as String? ?? 'singles';
    final method = DeductionMethod.values.firstWhere(
      (e) => e.name == methodStr,
      orElse: () => DeductionMethod.singles,
    );
    return PuzzleAnalysis(
      clueCount: json['clueCount'] as int? ?? 10,
      initialTargetCandidates: json['initialTargetCandidates'] as int? ?? 2,
      wavesToTarget: json['wavesToTarget'] as int? ?? 1,
      cellsSolvedBeforeTarget: json['cellsSolvedBeforeTarget'] as int? ?? 0,
      deductionStepsToTarget: json['deductionStepsToTarget'] as int? ?? 1,
      usedSubsets: json['usedSubsets'] as bool? ?? false,
      solvedBy: method,
      steps: List<String>.from((json['steps'] as List?) ?? const []),
    );
  }
}

class LatinTarget {
  const LatinTarget({required this.row, required this.col});
  final int row;
  final int col;

  Map<String, dynamic> toJson() => {'row': row, 'col': col};

  factory LatinTarget.fromJson(Map<String, dynamic> json) => LatinTarget(
        row: json['row'] as int,
        col: json['col'] as int,
      );
}

class LatinSquarePuzzle {
  const LatinSquarePuzzle({
    required this.id,
    required this.signature,
    required this.difficulty,
    required this.grid,
    required this.solution,
    required this.target,
    required this.answer,
    required this.analysis,
  });

  final String id;
  final String signature;
  final StudyDifficulty difficulty;
  final List<List<String?>> grid;
  final List<List<String>> solution;
  final LatinTarget target;
  final String answer;
  final PuzzleAnalysis analysis;

  Map<String, dynamic> toJson() => {
        'id': id,
        'signature': signature,
        'difficulty': difficulty.id,
        'grid': grid,
        'solution': solution,
        'target': target.toJson(),
        'answer': answer,
        'analysis': analysis.toJson(),
      };

  factory LatinSquarePuzzle.fromJson(Map<String, dynamic> json) {
    final rawGrid = (json['grid'] as List)
        .map((row) => (row as List).map((c) => c as String?).toList())
        .toList();
    final rawSol = (json['solution'] as List)
        .map((row) => (row as List).map((c) => c as String).toList())
        .toList();
    return LatinSquarePuzzle(
      id: json['id'] as String,
      signature: json['signature'] as String,
      difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
      grid: rawGrid,
      solution: rawSol,
      target: LatinTarget.fromJson(json['target'] as Map<String, dynamic>),
      answer: json['answer'] as String,
      analysis: PuzzleAnalysis.fromJson(json['analysis'] as Map<String, dynamic>),
    );
  }
}

class AnsweredLatinQuestion {
  const AnsweredLatinQuestion({
    required this.questionIndex,
    required this.puzzle,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.answeredAt,
  });

  final int questionIndex;
  final LatinSquarePuzzle puzzle;
  final String selectedAnswer;
  final bool isCorrect;
  final int answeredAt;

  Map<String, dynamic> toJson() => {
        'questionIndex': questionIndex,
        'puzzle': puzzle.toJson(),
        'selectedAnswer': selectedAnswer,
        'isCorrect': isCorrect,
        'answeredAt': answeredAt,
      };

  factory AnsweredLatinQuestion.fromJson(Map<String, dynamic> json) =>
      AnsweredLatinQuestion(
        questionIndex: json['questionIndex'] as int,
        puzzle: LatinSquarePuzzle.fromJson(json['puzzle'] as Map<String, dynamic>),
        selectedAnswer: json['selectedAnswer'] as String,
        isCorrect: json['isCorrect'] as bool,
        answeredAt: json['answeredAt'] as int,
      );
}

class LatinPracticeSessionState {
  const LatinPracticeSessionState({
    required this.id,
    required this.difficulty,
    required this.startedAt,
    required this.completedAt,
    required this.puzzles,
    required this.currentIndex,
    required this.answers,
  });

  final String id;
  final StudyDifficulty difficulty;
  final int startedAt;
  final int? completedAt;
  final List<LatinSquarePuzzle> puzzles;
  final int currentIndex;
  final List<AnsweredLatinQuestion> answers;

  LatinPracticeSessionState copyWith({
    int? completedAt,
    int? currentIndex,
    List<AnsweredLatinQuestion>? answers,
  }) =>
      LatinPracticeSessionState(
        id: id,
        difficulty: difficulty,
        startedAt: startedAt,
        completedAt: completedAt ?? this.completedAt,
        puzzles: puzzles,
        currentIndex: currentIndex ?? this.currentIndex,
        answers: answers ?? this.answers,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'difficulty': difficulty.id,
        'startedAt': startedAt,
        'completedAt': completedAt,
        'puzzles': puzzles.map((p) => p.toJson()).toList(),
        'currentIndex': currentIndex,
        'answers': answers.map((a) => a.toJson()).toList(),
      };

  factory LatinPracticeSessionState.fromJson(Map<String, dynamic> json) =>
      LatinPracticeSessionState(
        id: json['id'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        startedAt: json['startedAt'] as int,
        completedAt: json['completedAt'] as int?,
        puzzles: (json['puzzles'] as List)
            .map((e) => LatinSquarePuzzle.fromJson(e as Map<String, dynamic>))
            .toList(),
        currentIndex: json['currentIndex'] as int? ?? 0,
        answers: (json['answers'] as List)
            .map((e) => AnsweredLatinQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CompletedLatinSessionSummary {
  const CompletedLatinSessionSummary({
    required this.id,
    required this.difficulty,
    required this.completedAt,
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.accuracy,
  });

  final String id;
  final StudyDifficulty difficulty;
  final int completedAt;
  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int accuracy;

  Map<String, dynamic> toJson() => {
        'id': id,
        'difficulty': difficulty.id,
        'completedAt': completedAt,
        'totalQuestions': totalQuestions,
        'correctCount': correctCount,
        'incorrectCount': incorrectCount,
        'accuracy': accuracy,
      };

  factory CompletedLatinSessionSummary.fromJson(Map<String, dynamic> json) =>
      CompletedLatinSessionSummary(
        id: json['id'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        completedAt: json['completedAt'] as int,
        totalQuestions: json['totalQuestions'] as int,
        correctCount: json['correctCount'] as int,
        incorrectCount: json['incorrectCount'] as int,
        accuracy: json['accuracy'] as int,
      );
}
