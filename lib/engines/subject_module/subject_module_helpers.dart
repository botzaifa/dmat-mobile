import 'dart:math';

import 'subject_module_types.dart';

final _rng = Random();

T smPick<T>(List<T> items) => items[_rng.nextInt(items.length)];

int smRandInt(int min, int max) => min + _rng.nextInt(max - min + 1);

String smUidTag() => _rng.nextInt(1 << 28).toRadixString(36);

List<T> smShuffleCopy<T>(List<T> items) {
  final copy = List<T>.from(items);
  for (int i = copy.length - 1; i > 0; i--) {
    final j = _rng.nextInt(i + 1);
    final tmp = copy[i];
    copy[i] = copy[j];
    copy[j] = tmp;
  }
  return copy;
}

int smGcd(int a, int b) {
  int x = a.abs();
  int y = b.abs();
  while (y != 0) {
    final t = y;
    y = x % y;
    x = t;
  }
  return x == 0 ? 1 : x;
}

int smLcm(int a, int b) => ((a * b) ~/ smGcd(a, b)).abs();

class OptionChoiceDraft {
  const OptionChoiceDraft({
    required this.label,
    this.isCorrect = false,
    this.diagram,
  });

  final String label;
  final bool isCorrect;
  final SubjectDiagramSpec? diagram;
}

({List<String> options, String answer}) buildShuffledOptions(
  String correctText,
  List<String> distractors,
) {
  final seen = <String>{correctText};
  final chosen = <String>[];

  for (final d in distractors) {
    if (chosen.length >= 3) break;
    if (seen.add(d)) {
      chosen.add(d);
    }
  }

  int fallbackCounter = 1;
  while (chosen.length < 3) {
    final cand = 'Option ${fallbackCounter++}';
    if (seen.add(cand)) {
      chosen.add(cand);
    }
  }

  final tagged = smShuffleCopy([
    (text: correctText, ok: true),
    (text: chosen[0], ok: false),
    (text: chosen[1], ok: false),
    (text: chosen[2], ok: false),
  ]);

  final ansIdx = tagged.indexWhere((t) => t.ok);
  return (
    options: tagged.map((t) => t.text).toList(),
    answer: subjectOptionLabels[ansIdx],
  );
}

({
  List<String> options,
  List<SubjectDiagramSpec> optionDiagrams,
  String answer,
}) buildShuffledDiagramOptions(List<OptionChoiceDraft> choices) {
  final tagged = smShuffleCopy(choices);
  final ansIdx = tagged.indexWhere((c) => c.isCorrect);
  return (
    options: tagged.map((c) => c.label).toList(),
    optionDiagrams: tagged.map((c) => c.diagram!).toList(),
    answer: subjectOptionLabels[ansIdx == -1 ? 0 : ansIdx],
  );
}

class QuestionDraft {
  const QuestionDraft({
    required this.key,
    required this.prompt,
    this.extraBlocks,
    required this.correctText,
    required this.distractors,
    required this.explanation,
  });

  final String key;
  final String prompt;
  final List<StimulusBlock>? extraBlocks;
  final String correctText;
  final List<String> distractors;
  final String explanation;
}

SubjectUnitBundle assembleUnitBundle({
  required String id,
  required SubjectDiscipline discipline,
  required SubjectTier tier,
  required String topic,
  required String title,
  required List<StimulusBlock> stimulus,
  required List<Object> questions,
}) {
  final unit = SubjectTaskUnit(
    id: id,
    discipline: discipline,
    tier: tier,
    topic: topic,
    title: title,
    stimulus: stimulus,
  );

  final builtQuestions = <SubjectQuestion>[];
  for (int idx = 0; idx < questions.length; idx++) {
    final q = questions[idx];
    if (q is SubjectQuestion) {
      builtQuestions.add(
        SubjectQuestion(
          id: q.id,
          signature: q.signature,
          unitId: unit.id,
          unitTitle: unit.title,
          discipline: unit.discipline,
          tier: unit.tier,
          topic: unit.topic,
          prompt: q.prompt,
          extraBlocks: q.extraBlocks,
          options: q.options,
          optionDiagrams: q.optionDiagrams,
          answer: q.answer,
          explanation: q.explanation,
        ),
      );
      continue;
    }
    final draft = q as QuestionDraft;
    final built = buildShuffledOptions(draft.correctText, draft.distractors);
    final sig = '${unit.tier.name}:${unit.discipline.id}:${draft.key}:${draft.correctText}';
    builtQuestions.add(
      SubjectQuestion(
        id: '${unit.id}-q${idx + 1}-${smUidTag()}',
        signature: sig,
        unitId: unit.id,
        unitTitle: unit.title,
        discipline: unit.discipline,
        tier: unit.tier,
        topic: unit.topic,
        prompt: draft.prompt,
        extraBlocks: draft.extraBlocks,
        options: built.options,
        answer: built.answer,
        explanation: draft.explanation,
      ),
    );
  }

  return SubjectUnitBundle(unit: unit, questions: builtQuestions);
}
