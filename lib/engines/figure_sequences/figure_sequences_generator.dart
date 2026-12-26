import 'dart:math';

import '../../models/platform_module.dart';
import 'figure_sequences_rules.dart';
import 'figure_sequences_serialize.dart';
import 'figure_sequences_types.dart';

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

String _buildQuestionSignature(
  String ruleFamily,
  List<MatrixSpec> givenSequence,
  List<MatrixSpec> targets,
) {
  final seqKey = givenSequence.map(serializeMatrix).join(';');
  final tgtKey = '${serializeMatrix(targets[0])};${serializeMatrix(targets[1])}';
  return '$ruleFamily:$seqKey=>$tgtKey';
}

FigureSequenceQuestion? _buildQuestionFromTemplate(
  FigureRuleTemplate template,
  StudyDifficulty difficulty,
  String indexLabel,
) {
  final generated = template.build(difficulty);
  if (generated == null || generated.frames.length != totalSequenceFrames) {
    return null;
  }

  final givenSequence = generated.frames.sublist(0, givenSequenceLength);
  final target1 = generated.frames[4];
  final target2 = generated.frames[5];
  final targets = [target1, target2];

  final image1Pool = _shuffleInPlace([
    target1,
    generated.image1Distractors[0],
    generated.image1Distractors[1],
  ]);
  final image2Pool = _shuffleInPlace([
    target2,
    generated.image2Distractors[0],
    generated.image2Distractors[1],
  ]);

  if (!isThreeOptionSetDistinct(target1, image1Pool) ||
      !isThreeOptionSetDistinct(target2, image2Pool)) {
    return null;
  }

  final t1Key = serializeMatrix(target1);
  final t2Key = serializeMatrix(target2);
  final ans1Idx = image1Pool.indexWhere((o) => serializeMatrix(o) == t1Key);
  final ans2Idx = image2Pool.indexWhere((o) => serializeMatrix(o) == t2Key);
  if (ans1Idx == -1 || ans2Idx == -1) return null;

  final answer = '${matrixOptionLabels[ans1Idx]}-${matrixOptionLabels[ans2Idx]}';
  final signature = _buildQuestionSignature(
    generated.ruleFamily,
    givenSequence,
    targets,
  );

  return FigureSequenceQuestion(
    id: '$indexLabel-${_randomIdTag()}',
    signature: signature,
    difficulty: difficulty,
    category: generated.category,
    ruleFamily: generated.ruleFamily,
    sequence: givenSequence,
    targets: targets,
    image1Options: image1Pool,
    image2Options: image2Pool,
    answer: answer,
    explanation: generated.explanation,
  );
}

FigureSequenceQuestion generateFigureSequenceQuestion(
  StudyDifficulty difficulty, {
  FigureRuleTemplate? preferredTemplate,
  Set<String>? excludeSignatures,
  String? indexLabel,
  int maxAttempts = 120,
}) {
  final eligible = figureRuleTemplates
      .where((t) => t.difficulties.contains(difficulty))
      .toList();
  final label = indexLabel ?? 'fs-${difficulty.id}';

  FigureSequenceQuestion? fallback;

  for (int attempt = 0; attempt < maxAttempts; attempt++) {
    final template = (preferredTemplate != null && attempt < 40)
        ? preferredTemplate
        : eligible[_rng.nextInt(eligible.length)];

    final question = _buildQuestionFromTemplate(template, difficulty, label);
    if (question == null) continue;

    fallback ??= question;
    if (excludeSignatures == null ||
        !excludeSignatures.contains(question.signature)) {
      return question;
    }
  }

  if (fallback != null) return fallback;

  for (final template in eligible) {
    for (int retry = 0; retry < 40; retry++) {
      final q = _buildQuestionFromTemplate(template, difficulty, label);
      if (q != null) return q;
    }
  }

  throw StateError(
    'Unable to generate valid Figure Sequence question for difficulty: ${difficulty.id}',
  );
}

List<FigureSequenceQuestion> generateFigureSessionQuestions(
  StudyDifficulty difficulty, {
  Set<String> seenSignatures = const {},
  int count = figureQuestionsPerSession,
}) {
  final eligible = figureRuleTemplates
      .where((t) => t.difficulties.contains(difficulty))
      .toList();
  final sessionSeen = Set<String>.from(seenSignatures);
  final questions = <FigureSequenceQuestion>[];

  final templateQueue = <FigureRuleTemplate>[];
  while (templateQueue.length < count) {
    templateQueue.addAll(_shuffleInPlace(List<FigureRuleTemplate>.from(eligible)));
  }

  for (int i = 0; i < count; i++) {
    final question = generateFigureSequenceQuestion(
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
