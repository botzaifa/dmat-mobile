import 'dart:math';

import '../../models/platform_module.dart';
import 'math_equations_expr.dart';
import 'math_equations_types.dart';

final _rng = Random();

class GeneratedMathRuleOutput {
  const GeneratedMathRuleOutput({
    required this.ruleFamily,
    required this.category,
    required this.variables,
    required this.equations,
    required this.targetExpr,
    required this.assignment,
    required this.correctValue,
    required this.distractors,
    required this.domainNote,
    required this.positiveIntegersOnly,
    required this.steps,
  });

  final String ruleFamily;
  final String category;
  final List<String> variables;
  final List<MathEquation> equations;
  final MathExpr targetExpr;
  final Map<String, int> assignment;
  final int correctValue;
  final List<int> distractors;
  final String? domainNote;
  final bool positiveIntegersOnly;
  final List<String> steps;
}

class MathRuleTemplate {
  const MathRuleTemplate({
    required this.family,
    required this.category,
    required this.difficulties,
    required this.build,
  });

  final String family;
  final String category;
  final List<StudyDifficulty> difficulties;
  final GeneratedMathRuleOutput Function(StudyDifficulty difficulty) build;
}

const String _domainNote = 'Each letter represents an integer from 1 to 20.';

T _pick<T>(List<T> arr) => arr[_rng.nextInt(arr.length)];

int _randInt(int min, int max) => min + _rng.nextInt(max - min + 1);

List<T> _shuffleCopy<T>(List<T> items) {
  final copy = List<T>.from(items);
  for (int i = copy.length - 1; i > 0; i--) {
    final j = _rng.nextInt(i + 1);
    final tmp = copy[i];
    copy[i] = copy[j];
    copy[j] = tmp;
  }
  return copy;
}

List<int> _clampedDistractors(List<int> values, int correct) =>
    values.where((n) => n >= 1 && n <= 20 && n != correct).toList();

GeneratedMathRuleOutput _buildEx5Output(
  String a,
  String b,
  String cVar,
  String d,
  int aVal,
  int bVal,
  int cVal,
  int dVal,
  int p,
  int q,
  int k,
) {
  final balance = aVal - bVal + cVal - dVal;
  final eq1 = MathEquation(
    lhs: sub(add(sub(v(a), v(b)), v(cVar)), v(d)),
    rhs: c(balance),
  );
  final eq2 = MathEquation(lhs: mul(c(p), v(b)), rhs: v(cVar));
  final eq3 = MathEquation(lhs: mul(c(q), v(b)), rhs: v(a));
  final eq4 = MathEquation(lhs: mul(c(k), v(d)), rhs: add(v(b), v(cVar)));

  final askVar = _pick(['A', 'B', 'C', 'D']);
  final map = {a: aVal, b: bVal, cVar: cVal, d: dVal};
  final targetVal = map[askVar]!;
  final dFactorNum = 1 + p;
  final dFactorRatio = dFactorNum ~/ k;
  final equations = _shuffleCopy([eq1, eq2, eq3, eq4]);

  final steps = [
    'From the structural equations: $cVar = $p × $b, $a = $q × $b, and $k × $d = $b + $p × $b = $dFactorNum × $b (so $d = $dFactorRatio × $b).',
    'Substitute into ${formatEquation(eq1)}: $q × $b − $b + $p × $b − ${dFactorRatio == 1 ? b : '$dFactorRatio × $b'} = $balance, which gives ${q - 1 + p - dFactorRatio} × $b = $balance, so $b = $bVal.',
    'Back-substitute to find $a = $aVal, $cVar = $cVal, and $d = $dVal. Therefore, $askVar = $targetVal.',
  ];

  return GeneratedMathRuleOutput(
    ruleFamily: 'hard-four-var-anchor-substitution',
    category: 'system_of_equations',
    variables: ['A', 'B', 'C', 'D'],
    equations: equations,
    targetExpr: v(askVar),
    assignment: {'A': map['A']!, 'B': map['B']!, 'C': map['C']!, 'D': map['D']!},
    correctValue: targetVal,
    distractors: _clampedDistractors(
      [aVal, bVal, cVal, dVal, targetVal + 1, targetVal - 1],
      targetVal,
    ),
    domainNote: _domainNote,
    positiveIntegersOnly: true,
    steps: steps,
  );
}

GeneratedMathRuleOutput _buildEx6Fallback(
  String a,
  String b,
  String cVar,
  String d,
) {
  const aVal = 17;
  const bVal = 4;
  const cVal = 9;
  const dVal = 3;
  final eq1 = MathEquation(lhs: mul(c(2), v(b)), rhs: sub(v(a), v(cVar)));
  final eq2 = MathEquation(lhs: div(v(cVar), c(3)), rhs: v(d));
  final eq3 = MathEquation(lhs: sub(v(a), c(3)), rhs: add(v(cVar), c(5)));
  final eq4 = MathEquation(
    lhs: add(v(b), mul(c(2), v(d))),
    rhs: sub(v(a), c(7)),
  );
  final askVar = _pick(['A', 'B', 'C', 'D']);
  final map = {a: aVal, b: bVal, cVar: cVal, d: dVal};
  final targetVal = map[askVar]!;

  return GeneratedMathRuleOutput(
    ruleFamily: 'hard-four-var-quotient-cascade',
    category: 'multi_operation',
    variables: ['A', 'B', 'C', 'D'],
    equations: _shuffleCopy([eq1, eq2, eq3, eq4]),
    targetExpr: v(askVar),
    assignment: {'A': map['A']!, 'B': map['B']!, 'C': map['C']!, 'D': map['D']!},
    correctValue: targetVal,
    distractors: _clampedDistractors([17, 4, 9, 3, 10, 6], targetVal),
    domainNote: _domainNote,
    positiveIntegersOnly: true,
    steps: [
      'From ${formatEquation(eq3)}, $a − $cVar = 8.',
      'Substitute into ${formatEquation(eq1)}: 2 × $b = 8, so $b = 4.',
      'From ${formatEquation(eq2)}, $cVar = 3 × $d, and $a = 3 × $d + 8.',
      'Substitute into ${formatEquation(eq4)}: 4 + 2 × $d = 3 × $d + 8 − 7, so $d = 3, $cVar = 9, $a = 17. Therefore, $askVar = $targetVal.',
    ],
  );
}

GeneratedMathRuleOutput _buildMediumRatioSumTriple() {
  final vars = _shuffleCopy(['A', 'B', 'C']);
  final x = vars[0];
  final y = vars[1];
  final z = vars[2];
  final zVal = _randInt(2, 6);
  final k1 = _pick([2, 3, 4]);
  final k2Mult = _pick([2, 3]);
  final m = _pick([2, 3]);
  final xVal = k1 * zVal;
  final yVal = k2Mult * zVal;
  if (xVal > 20 || yVal > 20 || k1 == k2Mult) {
    return _buildMediumRatioSumTriple();
  }

  final eq1 = MathEquation(lhs: mul(c(k1), v(z)), rhs: v(x));
  final eq2 = MathEquation(lhs: mul(c(m), v(y)), rhs: mul(c(m * k2Mult), v(z)));
  final total = xVal + yVal + zVal;
  final eq3 = MathEquation(
    lhs: add(add(v('A'), v('B')), v('C')),
    rhs: c(total),
  );

  final askVar = _pick(['A', 'B', 'C']);
  final map = {x: xVal, y: yVal, z: zVal};
  final targetVal = map[askVar]!;

  final equations = _shuffleCopy([eq1, eq2, eq3]);
  final steps = [
    'From ${formatEquation(eq1)}, $x = $k1 × $z.',
    'From ${formatEquation(eq2)}, dividing both sides by $m gives $y = $k2Mult × $z.',
    'Substitute into A + B + C = $total: $k1 × $z + $k2Mult × $z + $z = $total, so ${k1 + k2Mult + 1} × $z = $total and $z = $zVal.',
    'Then $x = $xVal and $y = $yVal. Therefore, $askVar = $targetVal.',
  ];

  return GeneratedMathRuleOutput(
    ruleFamily: 'medium-ratio-sum-triple',
    category: 'variable_relationships',
    variables: ['A', 'B', 'C'],
    equations: equations,
    targetExpr: v(askVar),
    assignment: {'A': map['A']!, 'B': map['B']!, 'C': map['C']!},
    correctValue: targetVal,
    distractors: _clampedDistractors(
      [xVal, yVal, zVal, targetVal + 1, targetVal - 1, targetVal + 2],
      targetVal,
    ),
    domainNote: _domainNote,
    positiveIntegersOnly: true,
    steps: steps,
  );
}

final MathRuleTemplate _mediumRatioSumTripleRule = MathRuleTemplate(
  family: 'medium-ratio-sum-triple',
  category: 'variable_relationships',
  difficulties: [StudyDifficulty.medium],
  build: (_) => _buildMediumRatioSumTriple(),
);

GeneratedMathRuleOutput _buildHardFourVarPairwiseChain() {
  final vars = _shuffleCopy(['A', 'B', 'C', 'D']);
  final a = vars[0];
  final b = vars[1];
  final cVar = vars[2];
  final d = vars[3];
  final k1 = _pick([2, 3, 4]);
  final k2 = _pick([1, 2, 3]);
  final dVal = _randInt(2, 20 ~/ max(k1, k2));
  final aVal = k1 * dVal;
  final offset = _randInt(1, 4);
  final cVal = k2 * dVal + offset;
  final diff = _randInt(1, 4);
  final bVal = cVal + diff;

  if (bVal > 20 || cVal > 20) {
    return _buildHardFourVarPairwiseChain();
  }

  final total = aVal + bVal + cVal + dVal;
  final eq1 = MathEquation(
    lhs: add(add(v('A'), v('B')), add(v('C'), v('D'))),
    rhs: c(total),
  );
  final eq2 = MathEquation(lhs: div(v(a), c(k1)), rhs: v(d));
  final eq3 = MathEquation(lhs: sub(v(b), v(cVar)), rhs: c(diff));
  final eq4 = MathEquation(
    lhs: sub(v(cVar), c(offset)),
    rhs: k2 == 1 ? v(d) : mul(c(k2), v(d)),
  );

  final askVar = _pick(['A', 'B', 'C', 'D']);
  final map = {a: aVal, b: bVal, cVar: cVal, d: dVal};
  final targetVal = map[askVar]!;
  final equations = _shuffleCopy([eq1, eq2, eq3, eq4]);

  final coeffSum = k1 + 2 * k2 + 1;
  final constSum = 2 * offset + diff;

  final steps = [
    'Express each variable in terms of $d: $a = $k1 × $d, $cVar = ${k2 == 1 ? d : '$k2 × $d'} + $offset, and $b = $cVar + $diff = ${k2 == 1 ? d : '$k2 × $d'} + ${offset + diff}.',
    'Substitute into A + B + C + D = $total: $coeffSum × $d + $constSum = $total, so $coeffSum × $d = ${total - constSum} and $d = $dVal.',
    'Then $a = $aVal, $cVar = $cVal, and $b = $bVal. Therefore, $askVar = $targetVal.',
  ];

  return GeneratedMathRuleOutput(
    ruleFamily: 'hard-four-var-pairwise-chain',
    category: 'substitution',
    variables: ['A', 'B', 'C', 'D'],
    equations: equations,
    targetExpr: v(askVar),
    assignment: {
      'A': map['A']!,
      'B': map['B']!,
      'C': map['C']!,
      'D': map['D']!,
    },
    correctValue: targetVal,
    distractors: _clampedDistractors(
      [aVal, bVal, cVal, dVal, targetVal + 1, targetVal - 2],
      targetVal,
    ),
    domainNote: _domainNote,
    positiveIntegersOnly: true,
    steps: steps,
  );
}

final MathRuleTemplate _hardFourVarPairwiseChainRule = MathRuleTemplate(
  family: 'hard-four-var-pairwise-chain',
  category: 'substitution',
  difficulties: [StudyDifficulty.hard],
  build: (_) => _buildHardFourVarPairwiseChain(),
);

final List<MathRuleTemplate> mathRuleTemplates = [
  // EASY
  MathRuleTemplate(
    family: 'easy-repeated-sum-product',
    category: 'substitution',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B']);
      final anchor = vars[0];
      final target = vars[1];
      final k = _pick([2, 3]);
      final anchorVal = _randInt(2, 19 ~/ k);
      final targetVal = _randInt(2, min(20, 80 ~/ anchorVal));

      final repeatedLhs = k == 2
          ? add(v(anchor), v(anchor))
          : add(add(v(anchor), v(anchor)), v(anchor));
      final eq1 = MathEquation(lhs: repeatedLhs, rhs: c(k * anchorVal));

      final useProduct = _rng.nextDouble() < 0.6;
      final eq2 = useProduct
          ? MathEquation(
              lhs: mul(v('A'), v('B')),
              rhs: c(anchorVal * targetVal),
            )
          : MathEquation(
              lhs: anchorVal > targetVal
                  ? sub(mul(c(2), v(anchor)), v(target))
                  : add(v(anchor), v(target)),
              rhs: c(
                anchorVal > targetVal
                    ? 2 * anchorVal - targetVal
                    : anchorVal + targetVal,
              ),
            );

      final sumText = k == 2 ? '$anchor + $anchor' : '$anchor + $anchor + $anchor';
      final steps = [
        'From equation (1), $sumText = ${k * anchorVal}, which means $k × $anchor = ${k * anchorVal}, so $anchor = $anchorVal.',
        useProduct
            ? 'Substitute $anchor = $anchorVal into equation (2): $anchorVal × $target = ${anchorVal * targetVal}, so $target = $targetVal.'
            : anchorVal > targetVal
                ? 'Substitute $anchor = $anchorVal into equation (2): 2 × $anchorVal − $target = ${2 * anchorVal - targetVal}, so $target = $targetVal.'
                : 'Substitute $anchor = $anchorVal into equation (2): $anchorVal + $target = ${anchorVal + targetVal}, so $target = $targetVal.',
      ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'easy-repeated-sum-product',
        category: 'substitution',
        variables: ['A', 'B'],
        equations: [eq1, eq2],
        targetExpr: v(target),
        assignment: {anchor: anchorVal, target: targetVal},
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [anchorVal, targetVal + 1, targetVal - 1, targetVal + 2, targetVal * 2],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),
  MathRuleTemplate(
    family: 'easy-quotient-difference',
    category: 'multi_operation',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B']);
      final small = vars[0];
      final big = vars[1];
      final d = _pick([2, 3, 4]);
      final smallVal = _randInt(2, 20 ~/ d);
      final bigVal = d * smallVal;

      final eq1 = MathEquation(lhs: div(v(big), c(d)), rhs: v(small));
      final useSum = _rng.nextDouble() < 0.4;
      final eq2 = useSum
          ? MathEquation(lhs: add(v(big), v(small)), rhs: c(bigVal + smallVal))
          : MathEquation(lhs: sub(v(big), v(small)), rhs: c(bigVal - smallVal));

      final askSmall = _rng.nextBool();
      final targetVar = askSmall ? small : big;
      final targetVal = askSmall ? smallVal : bigVal;

      final steps = useSum
          ? [
              'From equation (1), $big ÷ $d = $small, so $big = $d × $small.',
              'Substitute into equation (2): $d × $small + $small = ${bigVal + smallVal}, so ${d + 1} × $small = ${bigVal + smallVal} and $small = $smallVal.',
              'Then $big = $d × $smallVal = $bigVal. Therefore, $targetVar = $targetVal.',
            ]
          : [
              'From equation (1), $big ÷ $d = $small, so $big = $d × $small.',
              'Substitute into equation (2): $d × $small − $small = ${bigVal - smallVal}, so ${d - 1} × $small = ${bigVal - smallVal} and $small = $smallVal.',
              'Then $big = $d × $smallVal = $bigVal. Therefore, $targetVar = $targetVal.',
            ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'easy-quotient-difference',
        category: 'multi_operation',
        variables: ['A', 'B'],
        equations: [eq1, eq2],
        targetExpr: v(targetVar),
        assignment: {small: smallVal, big: bigVal},
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [
            askSmall ? bigVal : smallVal,
            targetVal + d,
            targetVal - d,
            targetVal + 1,
            targetVal - 2,
          ],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),
  MathRuleTemplate(
    family: 'easy-scalar-sum-diff',
    category: 'variable_relationships',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B']);
      final small = vars[0];
      final big = vars[1];
      final k = _pick([2, 3, 4]);
      final smallVal = _randInt(2, 20 ~/ k);
      final bigVal = k * smallVal;
      final extraOffset = _randInt(1, 5);
      final addExtra = _rng.nextBool() && bigVal + extraOffset <= 20;

      final eq1 = addExtra
          ? MathEquation(lhs: add(mul(c(k), v(small)), c(extraOffset)), rhs: v(big))
          : MathEquation(lhs: mul(c(k), v(small)), rhs: v(big));
      final actualBig = addExtra ? bigVal + extraOffset : bigVal;

      final eq2 = MathEquation(
        lhs: add(v('A'), v('B')),
        rhs: c(actualBig + smallVal),
      );

      final askBig = _rng.nextBool();
      final targetVar = askBig ? big : small;
      final targetVal = askBig ? actualBig : smallVal;

      final steps = addExtra
          ? [
              'From equation (1), $big = $k × $small + $extraOffset.',
              'Substitute into equation (2): $k × $small + $extraOffset + $small = ${actualBig + smallVal}, so ${k + 1} × $small = ${actualBig + smallVal - extraOffset}, giving $small = $smallVal.',
              'Then $big = $k × $smallVal + $extraOffset = $actualBig. Therefore, $targetVar = $targetVal.',
            ]
          : [
              'From equation (1), $big = $k × $small.',
              'Substitute into equation (2): $k × $small + $small = ${actualBig + smallVal}, so ${k + 1} × $small = ${actualBig + smallVal}, giving $small = $smallVal.',
              'Then $big = $k × $smallVal = $actualBig. Therefore, $targetVar = $targetVal.',
            ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'easy-scalar-sum-diff',
        category: 'variable_relationships',
        variables: ['A', 'B'],
        equations: [eq1, eq2],
        targetExpr: v(targetVar),
        assignment: {small: smallVal, big: actualBig},
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [
            askBig ? smallVal : actualBig,
            targetVal + 1,
            targetVal - 1,
            targetVal + 2,
            targetVal - 2,
          ],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),
  MathRuleTemplate(
    family: 'easy-two-step-balance',
    category: 'elimination',
    difficulties: [StudyDifficulty.easy],
    build: (_) {
      final aVal = _randInt(3, 18);
      final bVal = _randInt(3, 18);
      final askA = _rng.nextBool();
      final targetVar = askA ? 'A' : 'B';
      final targetVal = askA ? aVal : bVal;

      final c1 = _pick([1, 2]);
      final c2 = _pick([1, 2]);
      final rhs1 = c1 * aVal + c2 * bVal;
      final eq1 = MathEquation(
        lhs: add(
          c1 == 1 ? v('A') : mul(c(c1), v('A')),
          c2 == 1 ? v('B') : mul(c(c2), v('B')),
        ),
        rhs: c(rhs1),
      );

      final diff = aVal - bVal;
      final eq2 = diff >= 0
          ? MathEquation(lhs: sub(v('A'), v('B')), rhs: c(diff))
          : MathEquation(lhs: sub(v('B'), v('A')), rhs: c(-diff));

      final larger = diff >= 0 ? 'A' : 'B';
      final smaller = diff >= 0 ? 'B' : 'A';
      final absDiff = diff.abs();
      final smallerCoeff = (diff >= 0 ? c2 : c1) + (diff >= 0 ? c1 : c2);
      final largerCoeff = diff >= 0 ? c1 : c2;
      final otherCoeff = diff >= 0 ? c2 : c1;
      final largerVal = diff >= 0 ? aVal : bVal;
      final smallerVal = diff >= 0 ? bVal : aVal;

      final steps = [
        'From equation (2), $larger = $smaller + $absDiff.',
        'Substitute into equation (1): ${largerCoeff == 1 ? '$smaller + $absDiff' : '$largerCoeff × $smaller + ${largerCoeff * absDiff}'} + ${otherCoeff == 1 ? smaller : '$otherCoeff × $smaller'} = $rhs1, so $smallerCoeff × $smaller = ${rhs1 - largerCoeff * absDiff} and $smaller = $smallerVal.',
        'Then $larger = $smallerVal + $absDiff = $largerVal. Therefore, $targetVar = $targetVal.',
      ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'easy-two-step-balance',
        category: 'elimination',
        variables: ['A', 'B'],
        equations: [eq1, eq2],
        targetExpr: v(targetVar),
        assignment: {'A': aVal, 'B': bVal},
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [
            askA ? bVal : aVal,
            targetVal + 1,
            targetVal - 1,
            targetVal + 2,
            targetVal - 2,
          ],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),

  // MEDIUM
  _mediumRatioSumTripleRule,
  MathRuleTemplate(
    family: 'medium-quotient-offset-sum',
    category: 'multi_operation',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B', 'C']);
      final x = vars[0];
      final y = vars[1];
      final z = vars[2];
      final q = _pick([2, 3, 4]);
      final zVal = _randInt(2, 19 ~/ q);
      final xVal = q * zVal;
      final d = _randInt(2, min(8, 20 - zVal));
      final yVal = zVal + d;

      final eq1 = MathEquation(lhs: div(v(x), v(z)), rhs: c(q));
      final eq2 = MathEquation(lhs: sub(v(y), v(z)), rhs: c(d));
      final total = xVal + yVal + zVal;
      final eq3 = MathEquation(
        lhs: add(add(v('A'), v('B')), v('C')),
        rhs: c(total),
      );

      final askVar = _pick(['A', 'B', 'C']);
      final map = {x: xVal, y: yVal, z: zVal};
      final targetVal = map[askVar]!;

      final equations = _shuffleCopy([eq1, eq2, eq3]);
      final steps = [
        'From ${formatEquation(eq1)}, $x = $q × $z.',
        'From ${formatEquation(eq2)}, $y = $z + $d.',
        'Substitute into A + B + C = $total: $q × $z + $z + $d + $z = $total, so ${q + 2} × $z = ${total - d} and $z = $zVal.',
        'Then $x = $xVal and $y = $yVal. Therefore, $askVar = $targetVal.',
      ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'medium-quotient-offset-sum',
        category: 'multi_operation',
        variables: ['A', 'B', 'C'],
        equations: equations,
        targetExpr: v(askVar),
        assignment: {'A': map['A']!, 'B': map['B']!, 'C': map['C']!},
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [xVal, yVal, zVal, targetVal + 2, targetVal - 2, targetVal + 1],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),
  MathRuleTemplate(
    family: 'medium-three-var-product-chain',
    category: 'arithmetic_relationships',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B', 'C']);
      final x = vars[0];
      final y = vars[1];
      final z = vars[2];
      final k = _pick([2, 3]);
      final xVal = _randInt(2, 20 ~/ k);
      final yVal = k * xVal;
      final zVal = _randInt(2, 18);

      final eq1 = k == 2
          ? MathEquation(lhs: add(v(x), v(x)), rhs: v(y))
          : MathEquation(lhs: mul(c(k), v(x)), rhs: v(y));
      final eq2 = MathEquation(lhs: mul(v(x), v(y)), rhs: c(xVal * yVal));
      final sumYZ = yVal + zVal;
      final eq3 = MathEquation(lhs: add(v(y), v(z)), rhs: c(sumYZ));

      final map = {x: xVal, y: yVal, z: zVal};
      final equations = _shuffleCopy([eq1, eq2, eq3]);
      final steps = [
        'From ${formatEquation(eq1)}, $y = $k × $x.',
        'Substitute into ${formatEquation(eq2)}: $k × $x × $x = ${xVal * yVal}, so $x × $x = ${xVal * xVal}. Since all letters are positive integers (1-20), $x = $xVal.',
        'Then $y = $k × $xVal = $yVal.',
        'Finally, from ${formatEquation(eq3)}, $yVal + $z = $sumYZ, so $z = $zVal.',
      ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'medium-three-var-product-chain',
        category: 'arithmetic_relationships',
        variables: ['A', 'B', 'C'],
        equations: equations,
        targetExpr: v(z),
        assignment: {'A': map['A']!, 'B': map['B']!, 'C': map['C']!},
        correctValue: zVal,
        distractors: _clampedDistractors(
          [xVal, yVal, zVal + 1, zVal - 1, zVal + 2, sumYZ],
          zVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),
  MathRuleTemplate(
    family: 'medium-linked-balance-three',
    category: 'system_of_equations',
    difficulties: [StudyDifficulty.medium],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B', 'C']);
      final x = vars[0];
      final y = vars[1];
      final z = vars[2];
      final k = _pick([2, 3, 4]);
      final zVal = _randInt(2, 20 ~/ k);
      final xVal = k * zVal;
      final yVal = _randInt(3, 18);

      final r1 = xVal - yVal + zVal;
      final r2 = yVal + zVal;

      final eq1 = MathEquation(lhs: add(sub(v(x), v(y)), v(z)), rhs: c(r1));
      final eq2 = MathEquation(lhs: mul(c(k), v(z)), rhs: v(x));
      final eq3 = MathEquation(lhs: add(v(y), v(z)), rhs: c(r2));

      final askVar = _pick(['A', 'B', 'C']);
      final map = {x: xVal, y: yVal, z: zVal};
      final targetVal = map[askVar]!;
      final equations = _shuffleCopy([eq1, eq2, eq3]);

      final steps = [
        'Add ${formatEquation(eq1)} and ${formatEquation(eq3)}: ($x − $y + $z) + ($y + $z) = ${r1 + r2}, which simplifies to $x + 2 × $z = ${r1 + r2}.',
        'Substitute $x = $k × $z from ${formatEquation(eq2)}: ${k + 2} × $z = ${r1 + r2}, so $z = $zVal.',
        'Then $x = $k × $zVal = $xVal and $y = $r2 − $zVal = $yVal. Therefore, $askVar = $targetVal.',
      ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'medium-linked-balance-three',
        category: 'system_of_equations',
        variables: ['A', 'B', 'C'],
        equations: equations,
        targetExpr: v(askVar),
        assignment: {'A': map['A']!, 'B': map['B']!, 'C': map['C']!},
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [xVal, yVal, zVal, targetVal + 1, targetVal - 1, targetVal + 3],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),

  // HARD
  MathRuleTemplate(
    family: 'hard-four-var-anchor-substitution',
    category: 'system_of_equations',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B', 'C', 'D']);
      final a = vars[0];
      final b = vars[1];
      final cVar = vars[2];
      final d = vars[3];
      final p = _pick([2, 3]);
      final q = p == 2 ? 3 : 4;
      final k = _pick([2, 3, 4]);

      final anchorVal = _randInt(2, 20 ~/ q);
      final v1Val = p * anchorVal;
      final v2Val = q * anchorVal;
      final sumForD = anchorVal + v1Val;
      if (sumForD % k != 0 || v1Val > 20 || v2Val > 20) {
        final mult = k;
        final bVal = mult * _randInt(1, max(1, 20 ~/ (q * mult)));
        final finalB = max(2, bVal);
        const safeP = 2;
        const safeQ = 3;
        const safeK = 3;
        final cVal = safeP * finalB;
        final aVal = safeQ * finalB;
        final dVal = (finalB + cVal) ~/ safeK;
        if (aVal <= 20 && cVal <= 20 && dVal >= 1 && dVal <= 20) {
          return _buildEx5Output(
            a, b, cVar, d, aVal, finalB, cVal, dVal, safeP, safeQ, safeK,
          );
        }
        return _buildEx5Output(a, b, cVar, d, 12, 4, 8, 4, 2, 3, 3);
      }

      final dVal = sumForD ~/ k;
      if (dVal < 1 || dVal > 20) {
        return _buildEx5Output(a, b, cVar, d, 12, 4, 8, 4, 2, 3, 3);
      }
      return _buildEx5Output(a, b, cVar, d, v2Val, anchorVal, v1Val, dVal, p, q, k);
    },
  ),
  MathRuleTemplate(
    family: 'hard-four-var-quotient-cascade',
    category: 'multi_operation',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B', 'C', 'D']);
      final a = vars[0];
      final b = vars[1];
      final cVar = vars[2];
      final d = vars[3];
      final k = _pick([2, 3, 4]);
      final dVal = _randInt(2, 14 ~/ k);
      final cVal = k * dVal;
      final bVal = _randInt(2, max(2, min(8, (20 - cVal) ~/ 2)));
      final gap = 2 * bVal;
      final aVal = cVal + gap;

      final m1 = _randInt(1, max(1, gap - 1));
      final m2 = gap - m1;
      final nCoef = _pick([1, 2]);
      final diff = aVal - (bVal + nCoef * dVal);
      if (diff <= 0 || aVal > 20) {
        return _buildEx6Fallback(a, b, cVar, d);
      }

      final eq1 = MathEquation(lhs: mul(c(2), v(b)), rhs: sub(v(a), v(cVar)));
      final eq2 = MathEquation(lhs: div(v(cVar), c(k)), rhs: v(d));
      final eq3 = MathEquation(lhs: sub(v(a), c(m1)), rhs: add(v(cVar), c(m2)));
      final eq4 = MathEquation(
        lhs: add(v(b), nCoef == 1 ? v(d) : mul(c(nCoef), v(d))),
        rhs: sub(v(a), c(diff)),
      );

      final askVar = _pick(['A', 'B', 'C', 'D']);
      final map = {a: aVal, b: bVal, cVar: cVal, d: dVal};
      final targetVal = map[askVar]!;
      final equations = _shuffleCopy([eq1, eq2, eq3, eq4]);

      final steps = [
        'From ${formatEquation(eq3)}, $a − $cVar = $m1 + $m2 = $gap.',
        'Substitute $a − $cVar = $gap into ${formatEquation(eq1)}: 2 × $b = $gap, so $b = $bVal.',
        'From ${formatEquation(eq2)}, $cVar = $k × $d, so $a = $k × $d + $gap.',
        'Substitute into ${formatEquation(eq4)}: $bVal + ${nCoef == 1 ? d : '$nCoef × $d'} = $k × $d + $gap − $diff, giving ${k - nCoef} × $d = ${bVal - gap + diff}, so $d = $dVal, $cVar = $cVal, and $a = $aVal. Therefore, $askVar = $targetVal.',
      ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'hard-four-var-quotient-cascade',
        category: 'multi_operation',
        variables: ['A', 'B', 'C', 'D'],
        equations: equations,
        targetExpr: v(askVar),
        assignment: {
          'A': map['A']!,
          'B': map['B']!,
          'C': map['C']!,
          'D': map['D']!,
        },
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [aVal, bVal, cVal, dVal, targetVal + 1, targetVal - 1],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),
  _hardFourVarPairwiseChainRule,
  MathRuleTemplate(
    family: 'hard-four-var-product-bridge',
    category: 'arithmetic_relationships',
    difficulties: [StudyDifficulty.hard],
    build: (_) {
      final vars = _shuffleCopy(['A', 'B', 'C', 'D']);
      final a = vars[0];
      final b = vars[1];
      final cVar = vars[2];
      final d = vars[3];
      final k = _pick([2, 3, 4]);
      final dVal = _randInt(2, 20 ~/ k);
      final aVal = k * dVal;
      final m = _randInt(1, max(1, min(6, 20 - aVal)));
      final bVal = aVal + m;
      final cVal = _randInt(2, 18);

      final eq1 = MathEquation(lhs: mul(c(k), v(d)), rhs: v(a));
      final eq2 = MathEquation(lhs: mul(v(a), v(d)), rhs: c(aVal * dVal));
      final eq3 = MathEquation(lhs: sub(v(b), v(a)), rhs: c(m));
      final eq4 = MathEquation(lhs: add(v(cVar), v(d)), rhs: c(cVal + dVal));

      final askVar = _pick([b, cVar]);
      final map = {a: aVal, b: bVal, cVar: cVal, d: dVal};
      final targetVal = map[askVar]!;
      final equations = _shuffleCopy([eq1, eq2, eq3, eq4]);

      final steps = [
        'Substitute $a = $k × $d from ${formatEquation(eq1)} into ${formatEquation(eq2)}: $k × $d × $d = ${aVal * dVal}, so $d × $d = ${dVal * dVal} and $d = $dVal.',
        'Then $a = $k × $dVal = $aVal.',
        'From ${formatEquation(eq3)}, $b = $aVal + $m = $bVal, and from ${formatEquation(eq4)}, $cVar = ${cVal + dVal} − $dVal = $cVal. Therefore, $askVar = $targetVal.',
      ];

      return GeneratedMathRuleOutput(
        ruleFamily: 'hard-four-var-product-bridge',
        category: 'arithmetic_relationships',
        variables: ['A', 'B', 'C', 'D'],
        equations: equations,
        targetExpr: v(askVar),
        assignment: {
          'A': map['A']!,
          'B': map['B']!,
          'C': map['C']!,
          'D': map['D']!,
        },
        correctValue: targetVal,
        distractors: _clampedDistractors(
          [aVal, bVal, cVal, dVal, targetVal + 1, targetVal - 1],
          targetVal,
        ),
        domainNote: _domainNote,
        positiveIntegersOnly: true,
        steps: steps,
      );
    },
  ),
];
