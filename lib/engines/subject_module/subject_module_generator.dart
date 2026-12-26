import 'advanced_eng.dart';
import 'advanced_stem.dart';
import 'basic_tasks.dart';
import 'subject_module_helpers.dart';
import 'subject_module_types.dart';

typedef SubjectUnitBuilder = SubjectUnitBundle Function();

final List<SubjectUnitBuilder> allSubjectUnitBuilders = [
  ...basicUnitBuilders,
  ...advancedStemBuilders,
  ...advancedEngBuilders,
];

bool _matchesFilters(
  SubjectUnitBundle bundle,
  SubjectTierFilter tier,
  SubjectDisciplineFilter discipline,
) {
  if (tier == SubjectTierFilter.basic && bundle.unit.tier != SubjectTier.basic) {
    return false;
  }
  if (tier == SubjectTierFilter.advanced &&
      bundle.unit.tier != SubjectTier.advanced) {
    return false;
  }
  if (discipline != SubjectDisciplineFilter.all &&
      bundle.unit.discipline.id != discipline.id) {
    return false;
  }
  return true;
}

const int defaultSubjectPracticeCount = 15;
const int subjectMockDurationMinutes = 90;
const int subjectMockQuestionCount = 30;

class GeneratedSubjectSet {
  const GeneratedSubjectSet({required this.units, required this.questions});
  final List<SubjectTaskUnit> units;
  final List<SubjectQuestion> questions;
}

GeneratedSubjectSet generateSubjectSessionData({
  required SubjectTierFilter tier,
  required SubjectDisciplineFilter discipline,
  int targetQuestionCount = defaultSubjectPracticeCount,
  Set<String> seenSignatures = const {},
}) {
  final matchingBuilders = allSubjectUnitBuilders
      .where((builder) => _matchesFilters(builder(), tier, discipline))
      .toList();

  final poolBuilders =
      matchingBuilders.isNotEmpty ? matchingBuilders : allSubjectUnitBuilders;

  final units = <SubjectTaskUnit>[];
  final questions = <SubjectQuestion>[];
  final localSeen = Set<String>.from(seenSignatures);
  final usedUnitTopics = <String>{};

  final orderedBuilders = smShuffleCopy(poolBuilders);
  int cycle = 0;

  while (questions.length < targetQuestionCount && cycle < 6) {
    final round = cycle == 0 ? orderedBuilders : smShuffleCopy(poolBuilders);
    for (final builder in round) {
      if (questions.length >= targetQuestionCount) break;

      final bundle = builder();
      final topicKey = '${bundle.unit.tier.name}:${bundle.unit.topic}';
      if (cycle == 0 && usedUnitTopics.contains(topicKey)) continue;

      final freshQs = bundle.questions
          .where((q) => !localSeen.contains(q.signature))
          .toList();
      final selectedQs = freshQs.length >= 2 ? freshQs : bundle.questions;

      final remaining = targetQuestionCount - questions.length;
      final takeCount =
          selectedQs.length < remaining ? selectedQs.length : remaining;
      final sliced = selectedQs.sublist(0, takeCount);
      if (sliced.isEmpty) continue;

      final unitId = '${bundle.unit.id}-c$cycle';
      final unit = bundle.unit.copyWith(id: unitId);
      units.add(unit);
      usedUnitTopics.add(topicKey);

      for (final q in sliced) {
        localSeen.add(q.signature);
        questions.add(
          q.copyWith(
            id: '$unitId-q${questions.length + 1}',
            unitId: unitId,
          ),
        );
      }
    }
    cycle++;
  }

  return GeneratedSubjectSet(units: units, questions: questions);
}
