import 'dart:math';

import '../../models/platform_module.dart';
import 'math_equations_expr.dart';
import 'math_equations_rules.dart';
import 'math_equations_types.dart';
import 'math_equations_verifier.dart';

final _rng = Random();

List<T> _shuffleInPlace<T>(List<T> arr) {
  for (int i = arr.length - 1; i > 0; i--) {
    final j = _rng.nextInt(i + 1);
    final tmp = arr[i];
    arr[i] = arr[j];
    arr[j] = tmp;
  }
  return arr;
}

String _randomIdTag() => _rng.nextInt(1 << 30).toRadixString(36);

List<int> _buildDistinctOptions(
  int correctValue,
  List<int> candidateDistractors,
  bool positiveIntegersOnly,
) {
  final seen = <int>{correctValue};
  final distractors = <int>[];

  for (final val in candidateDistractors) {
    if (distractors.length >= 4) break;
    if ((!positiveIntegersOnly || (val >= 1 && val <= 20)) && seen.add(val)) {
      distractors.add(val);
    }
  }

  const offsets = [1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8, -8];
  for (final d in offsets) {
    if (distractors.length >= 4) break;
    final candidate = correctValue + d;
    if ((!positiveIntegersOnly || (candidate >= 1 && candidate <= 20)) &&
        seen.add(candidate)) {
      distractors.add(candidate);
    }
  }

  return _shuffleInPlace([correctValue, ...distractors]);
}

MathEquationQuestion? _buildVerifiedQuestion(
  MathRuleTemplate template,
  StudyDifficulty difficulty,
  String indexLabel,
) {
  final built = template.build(difficulty);

  final verification = verifyQuestionIndependently(
    variables: built.variables,
    equations: built.equations,
    targetExpr: built.targetExpr,
    expectedValue: built.correctValue,
    expectedAssignment: built.assignment,
    positiveIntegersOnly: built.positiveIntegersOnly,
  );

  if (!verification.valid) return null;

  final options = _buildDistinctOptions(
    built.correctValue,
    built.distractors,
    built.positiveIntegersOnly,
  );
  if (options.length != 5 || options.toSet().length != 5) return null;

  final answerIndex = options.indexOf(built.correctValue);
  if (answerIndex == -1) return null;

  final signature =
      '${built.ruleFamily}:${serializeSystem(built.equations, built.targetExpr)}';

  return MathEquationQuestion(
    id: '$indexLabel-${_randomIdTag()}',
    signature: signature,
    difficulty: difficulty,
    category: built.category,
    ruleFamily: built.ruleFamily,
    variables: built.variables,
    equations: built.equations,
    targetExpr: built.targetExpr,
    formattedEquations: built.equations.map(formatEquation).toList(),
    formattedTarget: formatExpr(built.targetExpr),
    domainNote: built.domainNote,
    positiveIntegersOnly: built.positiveIntegersOnly,
    options: options,
    answer: mathOptionLabels[answerIndex],
    correctValue: built.correctValue,
    steps: built.steps,
  );
}

MathEquationQuestion generateMathEquationQuestion(
  StudyDifficulty difficulty, {
  MathRuleTemplate? preferredTemplate,
  Set<String>? excludeSignatures,
  String? indexLabel,
  int maxAttempts = 60,
}) {
  final eligible = mathRuleTemplates
      .where((t) => t.difficulties.contains(difficulty))
      .toList();
  final label = indexLabel ?? 'me-${difficulty.id}';

  MathEquationQuestion? fallback;

  for (int attempt = 0; attempt < maxAttempts; attempt++) {
    final template = (preferredTemplate != null && attempt < 25)
        ? preferredTemplate
        : eligible[_rng.nextInt(eligible.length)];

    final question = _buildVerifiedQuestion(template, difficulty, label);
    if (question == null) continue;

    fallback ??= question;
    if (excludeSignatures == null ||
        !excludeSignatures.contains(question.signature)) {
      return question;
    }
  }

  if (fallback != null) return fallback;

  for (final template in eligible) {
    final q = _buildVerifiedQuestion(template, difficulty, label);
    if (q != null) return q;
  }

  throw StateError(
    'Unable to generate verified math equation for difficulty: ${difficulty.id}',
  );
}

List<MathEquationQuestion> generateMathSessionQuestions(
  StudyDifficulty difficulty, {
  Set<String> seenSignatures = const {},
  int count = mathQuestionsPerSession,
}) {
  final eligible = mathRuleTemplates
      .where((t) => t.difficulties.contains(difficulty))
      .toList();
  final sessionSeen = Set<String>.from(seenSignatures);
  final questions = <MathEquationQuestion>[];

  final templateQueue = <MathRuleTemplate>[];
  while (templateQueue.length < count) {
    templateQueue.addAll(_shuffleInPlace(List<MathRuleTemplate>.from(eligible)));
  }

  for (int i = 0; i < count; i++) {
    final question = generateMathEquationQuestion(
      difficulty,
      preferredTemplate: templateQueue[i],
      excludeSignatures: sessionSeen,
      indexLabel: 'q${i + 1}',
    );
    sessionSeen.add(question.signature);
    questions.add(question);
  }

  return questions;
}
