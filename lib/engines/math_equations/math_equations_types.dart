import '../../models/platform_module.dart';

const List<String> mathOptionLabels = ['A', 'B', 'C', 'D', 'E'];
const int mathQuestionsPerSession = 20;

enum MathExprKind {
  constVal,
  varName,
  neg,
  add,
  sub,
  mul,
  div,
  pow2,
}

class MathExpr {
  const MathExpr._({
    required this.kind,
    this.value,
    this.name,
    this.expr,
    this.left,
    this.right,
  });

  const MathExpr.constVal(int val)
      : this._(kind: MathExprKind.constVal, value: val);

  const MathExpr.varName(String varName)
      : this._(kind: MathExprKind.varName, name: varName);

  const MathExpr.neg(MathExpr inner)
      : this._(kind: MathExprKind.neg, expr: inner);

  const MathExpr.add(MathExpr l, MathExpr r)
      : this._(kind: MathExprKind.add, left: l, right: r);

  const MathExpr.sub(MathExpr l, MathExpr r)
      : this._(kind: MathExprKind.sub, left: l, right: r);

  const MathExpr.mul(MathExpr l, MathExpr r)
      : this._(kind: MathExprKind.mul, left: l, right: r);

  const MathExpr.div(MathExpr l, MathExpr r)
      : this._(kind: MathExprKind.div, left: l, right: r);

  const MathExpr.pow2(MathExpr inner)
      : this._(kind: MathExprKind.pow2, expr: inner);

  final MathExprKind kind;
  final int? value;
  final String? name;
  final MathExpr? expr;
  final MathExpr? left;
  final MathExpr? right;

  Map<String, dynamic> toJson() {
    switch (kind) {
      case MathExprKind.constVal:
        return {'kind': 'const', 'value': value};
      case MathExprKind.varName:
        return {'kind': 'var', 'name': name};
      case MathExprKind.neg:
        return {'kind': 'neg', 'expr': expr!.toJson()};
      case MathExprKind.pow2:
        return {'kind': 'pow2', 'expr': expr!.toJson()};
      case MathExprKind.add:
        return {'kind': 'add', 'left': left!.toJson(), 'right': right!.toJson()};
      case MathExprKind.sub:
        return {'kind': 'sub', 'left': left!.toJson(), 'right': right!.toJson()};
      case MathExprKind.mul:
        return {'kind': 'mul', 'left': left!.toJson(), 'right': right!.toJson()};
      case MathExprKind.div:
        return {'kind': 'div', 'left': left!.toJson(), 'right': right!.toJson()};
    }
  }

  factory MathExpr.fromJson(Map<String, dynamic> json) {
    final k = json['kind'] as String;
    switch (k) {
      case 'const':
        return MathExpr.constVal(json['value'] as int);
      case 'var':
        return MathExpr.varName(json['name'] as String);
      case 'neg':
        return MathExpr.neg(
          MathExpr.fromJson(json['expr'] as Map<String, dynamic>),
        );
      case 'pow2':
        return MathExpr.pow2(
          MathExpr.fromJson(json['expr'] as Map<String, dynamic>),
        );
      case 'add':
        return MathExpr.add(
          MathExpr.fromJson(json['left'] as Map<String, dynamic>),
          MathExpr.fromJson(json['right'] as Map<String, dynamic>),
        );
      case 'sub':
        return MathExpr.sub(
          MathExpr.fromJson(json['left'] as Map<String, dynamic>),
          MathExpr.fromJson(json['right'] as Map<String, dynamic>),
        );
      case 'mul':
        return MathExpr.mul(
          MathExpr.fromJson(json['left'] as Map<String, dynamic>),
          MathExpr.fromJson(json['right'] as Map<String, dynamic>),
        );
      case 'div':
        return MathExpr.div(
          MathExpr.fromJson(json['left'] as Map<String, dynamic>),
          MathExpr.fromJson(json['right'] as Map<String, dynamic>),
        );
      default:
        return const MathExpr.constVal(0);
    }
  }
}

class MathEquation {
  const MathEquation({required this.lhs, required this.rhs});
  final MathExpr lhs;
  final MathExpr rhs;

  Map<String, dynamic> toJson() => {'lhs': lhs.toJson(), 'rhs': rhs.toJson()};

  factory MathEquation.fromJson(Map<String, dynamic> json) => MathEquation(
        lhs: MathExpr.fromJson(json['lhs'] as Map<String, dynamic>),
        rhs: MathExpr.fromJson(json['rhs'] as Map<String, dynamic>),
      );
}

class MathEquationQuestion {
  const MathEquationQuestion({
    required this.id,
    required this.signature,
    required this.difficulty,
    required this.category,
    required this.ruleFamily,
    required this.variables,
    required this.equations,
    required this.targetExpr,
    required this.formattedEquations,
    required this.formattedTarget,
    required this.domainNote,
    required this.positiveIntegersOnly,
    required this.options,
    required this.answer,
    required this.correctValue,
    required this.steps,
  });

  final String id;
  final String signature;
  final StudyDifficulty difficulty;
  final String category;
  final String ruleFamily;
  final List<String> variables;
  final List<MathEquation> equations;
  final MathExpr targetExpr;
  final List<String> formattedEquations;
  final String formattedTarget;
  final String? domainNote;
  final bool positiveIntegersOnly;
  final List<int> options;
  final String answer;
  final int correctValue;
  final List<String> steps;

  Map<String, dynamic> toJson() => {
        'id': id,
        'signature': signature,
        'difficulty': difficulty.id,
        'category': category,
        'ruleFamily': ruleFamily,
        'variables': variables,
        'equations': equations.map((e) => e.toJson()).toList(),
        'targetExpr': targetExpr.toJson(),
        'formattedEquations': formattedEquations,
        'formattedTarget': formattedTarget,
        'domainNote': domainNote,
        'positiveIntegersOnly': positiveIntegersOnly,
        'options': options,
        'answer': answer,
        'correctValue': correctValue,
        'steps': steps,
      };

  factory MathEquationQuestion.fromJson(Map<String, dynamic> json) =>
      MathEquationQuestion(
        id: json['id'] as String,
        signature: json['signature'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        category: json['category'] as String,
        ruleFamily: json['ruleFamily'] as String,
        variables: List<String>.from(json['variables'] as List),
        equations: (json['equations'] as List)
            .map((e) => MathEquation.fromJson(e as Map<String, dynamic>))
            .toList(),
        targetExpr:
            MathExpr.fromJson(json['targetExpr'] as Map<String, dynamic>),
        formattedEquations:
            List<String>.from(json['formattedEquations'] as List),
        formattedTarget: json['formattedTarget'] as String,
        domainNote: json['domainNote'] as String?,
        positiveIntegersOnly: json['positiveIntegersOnly'] as bool? ?? true,
        options: List<int>.from(json['options'] as List),
        answer: json['answer'] as String,
        correctValue: json['correctValue'] as int,
        steps: List<String>.from(json['steps'] as List),
      );
}

class AnsweredMathQuestion {
  const AnsweredMathQuestion({
    required this.questionIndex,
    required this.question,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.answeredAt,
  });

  final int questionIndex;
  final MathEquationQuestion question;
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

  factory AnsweredMathQuestion.fromJson(Map<String, dynamic> json) =>
      AnsweredMathQuestion(
        questionIndex: json['questionIndex'] as int,
        question: MathEquationQuestion.fromJson(
          json['question'] as Map<String, dynamic>,
        ),
        selectedAnswer: json['selectedAnswer'] as String,
        isCorrect: json['isCorrect'] as bool,
        answeredAt: json['answeredAt'] as int,
      );
}

class MathSessionState {
  const MathSessionState({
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
  final List<MathEquationQuestion> questions;
  final int currentIndex;
  final List<AnsweredMathQuestion> answers;

  MathSessionState copyWith({
    int? completedAt,
    int? currentIndex,
    List<AnsweredMathQuestion>? answers,
  }) =>
      MathSessionState(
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

  factory MathSessionState.fromJson(Map<String, dynamic> json) =>
      MathSessionState(
        id: json['id'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        startedAt: json['startedAt'] as int,
        completedAt: json['completedAt'] as int?,
        questions: (json['questions'] as List)
            .map((e) => MathEquationQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        currentIndex: json['currentIndex'] as int? ?? 0,
        answers: (json['answers'] as List)
            .map((e) => AnsweredMathQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CompletedMathSessionSummary {
  const CompletedMathSessionSummary({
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

  factory CompletedMathSessionSummary.fromJson(Map<String, dynamic> json) =>
      CompletedMathSessionSummary(
        id: json['id'] as String,
        difficulty: StudyDifficultyX.fromString(json['difficulty'] as String?),
        completedAt: json['completedAt'] as int,
        totalQuestions: json['totalQuestions'] as int,
        correctCount: json['correctCount'] as int,
        incorrectCount: json['incorrectCount'] as int,
        accuracy: json['accuracy'] as int,
      );
}
