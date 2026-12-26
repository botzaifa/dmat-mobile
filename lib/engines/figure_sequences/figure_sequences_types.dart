import '../../models/platform_module.dart';

const List<String> matrixOptionLabels = ['1', '2', '3'];
const int figureMatrixSize = 4;
const int givenSequenceLength = 4;
const int totalSequenceFrames = 6;
const int figureQuestionsPerSession = 20;

enum MatrixColor {
  black,
  pink,
  yellow,
  green,
  orange,
  blue,
  white,
}

enum MatrixShape {
  triangle,
  arrow,
  semicircle,
  lShape,
  pacman,
  circle,
  square,
  diamond,
  cross,
}

const List<MatrixShape> directionalMatrixShapes = [
  MatrixShape.triangle,
  MatrixShape.arrow,
  MatrixShape.semicircle,
  MatrixShape.lShape,
  MatrixShape.pacman,
];

const List<MatrixShape> symmetricMatrixShapes = [
  MatrixShape.circle,
  MatrixShape.square,
  MatrixShape.diamond,
  MatrixShape.cross,
];

class MatrixFigure {
  const MatrixFigure({
    required this.shape,
    required this.color,
    required this.row,
    required this.col,
    required this.angle,
  });

  final MatrixShape shape;
  final MatrixColor color;
  final int row;
  final int col;
  final int angle;

  Map<String, dynamic> toJson() => {
        'shape': shape.name,
        'color': color.name,
        'row': row,
        'col': col,
        'angle': angle,
      };

  factory MatrixFigure.fromJson(Map<String, dynamic> json) => MatrixFigure(
        shape: MatrixShape.values.firstWhere(
          (e) => e.name == json['shape'],
          orElse: () => MatrixShape.circle,
        ),
        color: MatrixColor.values.firstWhere(
          (e) => e.name == json['color'],
          orElse: () => MatrixColor.black,
        ),
        row: json['row'] as int,
        col: json['col'] as int,
        angle: json['angle'] as int,
      );
}

class MatrixSpec {
  const MatrixSpec({required this.figures});
  final List<MatrixFigure> figures;

  Map<String, dynamic> toJson() => {
        'figures': figures.map((f) => f.toJson()).toList(),
      };

  factory MatrixSpec.fromJson(Map<String, dynamic> json) => MatrixSpec(
        figures: (json['figures'] as List)
            .map((e) => MatrixFigure.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class FigureSequenceQuestion {
  const FigureSequenceQuestion({
    required this.id,
    required this.signature,
    required this.difficulty,
    required this.category,
    required this.ruleFamily,
    required this.sequence,
    required this.targets,
    required this.image1Options,
    required this.image2Options,
    required this.answer,
    required this.explanation,
  });

  final String id;
  final String signature;
  final StudyDifficulty difficulty;
  final String category;
  final String ruleFamily;
  final List<MatrixSpec> sequence;
  final List<MatrixSpec> targets;
  final List<MatrixSpec> image1Options;
  final List<MatrixSpec> image2Options;
  final String answer;
  final String explanation;

  Map<String, dynamic> toJson() => {
        'id': id,
        'signature': signature,
        'difficulty': difficulty.id,
        'category': category,
        'ruleFamily': ruleFamily,
        'sequence': sequence.map((m) => m.toJson()).toList(),
        'targets': targets.map((m) => m.toJson()).toList(),
        'image1Options': image1Options.map((m) => m.toJson()).toList(),
        'image2Options': image2Options.map((m) => m.toJson()).toList(),
        'answer': answer,
        'explanation': explanation,
      };

  factory FigureSequenceQuestion.fromJson(Map<String, dynamic> json) =>
      FigureSequenceQuestion(
        id: json['id'] as String,
        signature: json['signature'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        category: json['category'] as String,
        ruleFamily: json['ruleFamily'] as String,
        sequence: (json['sequence'] as List)
            .map((e) => MatrixSpec.fromJson(e as Map<String, dynamic>))
            .toList(),
        targets: (json['targets'] as List)
            .map((e) => MatrixSpec.fromJson(e as Map<String, dynamic>))
            .toList(),
        image1Options: (json['image1Options'] as List)
            .map((e) => MatrixSpec.fromJson(e as Map<String, dynamic>))
            .toList(),
        image2Options: (json['image2Options'] as List)
            .map((e) => MatrixSpec.fromJson(e as Map<String, dynamic>))
            .toList(),
        answer: json['answer'] as String,
        explanation: json['explanation'] as String,
      );
}

class AnsweredFigureQuestion {
  const AnsweredFigureQuestion({
    required this.questionIndex,
    required this.question,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.answeredAt,
  });

  final int questionIndex;
  final FigureSequenceQuestion question;
  final String selectedAnswer;
  final bool isCorrect;
  final int answeredAt;

  Map<String, dynamic> toJson() => {
        'questionIndex': questionIndex,
        'question': question.toJson(),
        'selectedAnswer': selectedAnswer,
        'isCorrect': isCorrect,
        'answeredAt': answeredAt,
      };

  factory AnsweredFigureQuestion.fromJson(Map<String, dynamic> json) =>
      AnsweredFigureQuestion(
        questionIndex: json['questionIndex'] as int,
        question: FigureSequenceQuestion.fromJson(
          json['question'] as Map<String, dynamic>,
        ),
        selectedAnswer: json['selectedAnswer'] as String,
        isCorrect: json['isCorrect'] as bool,
        answeredAt: json['answeredAt'] as int,
      );
}

class FigureSessionState {
  const FigureSessionState({
    required this.id,
    required this.difficulty,
    required this.startedAt,
    required this.completedAt,
    required this.questions,
    required this.currentIndex,
    required this.answers,
  });

  final String id;
  final StudyDifficulty difficulty;
  final int startedAt;
  final int? completedAt;
  final List<FigureSequenceQuestion> questions;
  final int currentIndex;
  final List<AnsweredFigureQuestion> answers;

  FigureSessionState copyWith({
    int? completedAt,
    int? currentIndex,
    List<AnsweredFigureQuestion>? answers,
  }) =>
      FigureSessionState(
        id: id,
        difficulty: difficulty,
        startedAt: startedAt,
        completedAt: completedAt ?? this.completedAt,
        questions: questions,
        currentIndex: currentIndex ?? this.currentIndex,
        answers: answers ?? this.answers,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'difficulty': difficulty.id,
        'startedAt': startedAt,
        'completedAt': completedAt,
        'questions': questions.map((q) => q.toJson()).toList(),
        'currentIndex': currentIndex,
        'answers': answers.map((a) => a.toJson()).toList(),
      };

  factory FigureSessionState.fromJson(Map<String, dynamic> json) =>
      FigureSessionState(
        id: json['id'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        startedAt: json['startedAt'] as int,
        completedAt: json['completedAt'] as int?,
        questions: (json['questions'] as List)
            .map((e) =>
                FigureSequenceQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        currentIndex: json['currentIndex'] as int? ?? 0,
        answers: (json['answers'] as List)
            .map((e) =>
                AnsweredFigureQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CompletedFigureSessionSummary {
  const CompletedFigureSessionSummary({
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

  factory CompletedFigureSessionSummary.fromJson(Map<String, dynamic> json) =>
      CompletedFigureSessionSummary(
        id: json['id'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        completedAt: json['completedAt'] as int,
        totalQuestions: json['totalQuestions'] as int,
        correctCount: json['correctCount'] as int,
        incorrectCount: json['incorrectCount'] as int,
        accuracy: json['accuracy'] as int,
      );
}

({String? image1, String? image2}) parseFigurePairAnswer(String? val) {
  if (val == null || val.isEmpty) return (image1: null, image2: null);
  final parts = val.split('-');
  final p1 = parts.isNotEmpty ? parts[0] : '';
  final p2 = parts.length > 1 ? parts[1] : '';
  final image1 = (p1 == '1' || p1 == '2' || p1 == '3') ? p1 : null;
  final image2 = (p2 == '1' || p2 == '2' || p2 == '3') ? p2 : null;
  return (image1: image1, image2: image2);
}

String? formatPartialFigurePair(String? image1, String? image2) {
  if (image1 == null && image2 == null) return null;
  return '${image1 ?? ''}-${image2 ?? ''}';
}

bool isCompleteFigurePair(String? val) {
  final parsed = parseFigurePairAnswer(val);
  return parsed.image1 != null && parsed.image2 != null;
}

String formatFigurePairDisplay(String? val) {
  final parsed = parseFigurePairAnswer(val);
  final s1 = parsed.image1 != null ? 'Img 1: Matrix ${parsed.image1}' : 'Img 1: -';
  final s2 = parsed.image2 != null ? 'Img 2: Matrix ${parsed.image2}' : 'Img 2: -';
  return '$s1 · $s2';
}
