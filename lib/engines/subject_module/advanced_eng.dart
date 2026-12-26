import 'subject_module_helpers.dart';
import 'subject_module_types.dart';

SubjectUnitBundle buildAdvEeResistors() {
  final uid = 'sm-adv-ee-res-${smUidTag()}';

  final stepR = smPick([100, 150, 200]);
  final sRes = [5 * stepR, 4 * stepR, 3 * stepR, 2 * stepR, 1 * stepR];
  final sTotal = 15 * stepR;
  final targetIdx = smPick([1, 2]);
  final targetR = sRes[targetIdx];
  final supplyV = 15 * smPick([20, 30, 40]);
  final vDivAns = (targetR / sTotal * supplyV).round();

  final eqBase = smPick([12, 20, 30, 50]);
  final eqTotal = eqBase + (eqBase ~/ 2);

  final scaleK = smPick([1, 2, 3]);
  final pA = 100 * scaleK;
  final pB = 300 * scaleK;
  final pEq = 75 * scaleK;
  final ser1 = 200 * scaleK;
  final ser2 = 400 * scaleK;
  final ser3 = 500 * scaleK;
  final ladderTotal = pEq + ser1 + ser2 + ser3;

  final pair1 = smPick([240, 270, 330, 400]);
  final pair2 = smPick([160, 560, 330, 200]);
  final doubleParTotal = (pair1 ~/ 2) + (pair2 ~/ 2);

  final drafts = [
    QuestionDraft(
      key: 'ee-res-series-$stepR',
      prompt:
          "What is the total resistance Rtot between terminals A and B for the series chain below (${sRes.join(' Ω, ')} Ω)?",
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'resistor_network',
            segments: sRes.map((v) => ResistorSegment.series(v)).toList(),
          ),
        ),
      ],
      correctText: '$sTotal Ω',
      distractors: [
        '${sTotal - 3 * stepR} Ω',
        '${sTotal - stepR} Ω',
        '${sTotal + 2 * stepR} Ω',
      ],
      explanation: "Resistors in series simply add: ${sRes.join(' + ')} = $sTotal Ω.",
    ),
    QuestionDraft(
      key: 'ee-res-vdiv-$stepR-$supplyV',
      prompt:
          'For the same series chain (total resistance $sTotal Ω), a total voltage U_AB = $supplyV V is applied across terminals A and B. What voltage drops across resistor R = $targetR Ω?',
      correctText: '$vDivAns V',
      distractors: [
        '${vDivAns - 20 > 10 ? vDivAns - 20 : 10} V',
        '${vDivAns + 20} V',
        '${vDivAns + 40} V',
      ],
      explanation:
          'By the voltage divider rule, Ux = ($targetR / $sTotal) × $supplyV V = $vDivAns V.',
    ),
    QuestionDraft(
      key: 'ee-res-eqpar-$eqBase',
      prompt:
          'Find the total resistance between terminals A and B when one $eqBase Ω resistor is in series with two parallel $eqBase Ω resistors.',
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'resistor_network',
            segments: [
              ResistorSegment.series(eqBase),
              ResistorSegment.parallel([eqBase, eqBase]),
            ],
          ),
        ),
      ],
      correctText: '$eqTotal Ω',
      distractors: ['$eqBase Ω', '${eqBase * 2} Ω', '${eqBase * 3} Ω'],
      explanation:
          'Two identical $eqBase Ω resistors in parallel have equivalent resistance $eqBase/2 = ${eqBase ~/ 2} Ω. Adding the series $eqBase Ω gives $eqTotal Ω.',
    ),
    QuestionDraft(
      key: 'ee-res-ladder-$scaleK',
      prompt:
          'Determine total resistance between terminals A and B for the network below ($pA Ω || $pB Ω in series with $ser1 Ω, $ser2 Ω, and $ser3 Ω).',
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'resistor_network',
            segments: [
              ResistorSegment.parallel([pA, pB]),
              ResistorSegment.series(ser1),
              ResistorSegment.series(ser2),
              ResistorSegment.series(ser3),
            ],
          ),
        ),
      ],
      correctText: '$ladderTotal Ω',
      distractors: [
        '${ladderTotal - 50} Ω',
        '${ladderTotal + 25} Ω',
        '${pA + pB + ser1 + ser2 + ser3} Ω',
      ],
      explanation:
          'Parallel branch: ($pA × $pB) / ($pA + $pB) = $pEq Ω. Adding series resistors ($ser1 + $ser2 + $ser3) yields $ladderTotal Ω.',
    ),
    QuestionDraft(
      key: 'ee-res-doublepar-$pair1-$pair2',
      prompt:
          'Calculate total resistance when a parallel pair ($pair1 Ω || $pair1 Ω) is connected in series with a second parallel pair ($pair2 Ω || $pair2 Ω).',
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'resistor_network',
            segments: [
              ResistorSegment.parallel([pair1, pair1]),
              ResistorSegment.parallel([pair2, pair2]),
            ],
          ),
        ),
      ],
      correctText: '$doubleParTotal Ω',
      distractors: [
        '${doubleParTotal + 20} Ω',
        '${doubleParTotal - 10} Ω',
        '${pair1 + pair2} Ω',
      ],
      explanation:
          'Each equal pair halves its resistance: $pair1/2 + $pair2/2 = ${pair1 ~/ 2} + ${pair2 ~/ 2} = $doubleParTotal Ω.',
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.electricalEngineering,
    tier: SubjectTier.advanced,
    topic: 'Ohmic Resistor Networks',
    title: 'Electrical Eng. Advanced Task 1: Series & Parallel Resistors',
    stimulus: const [
      StimulusBlock.paragraph(
        'Mixed series-parallel resistor networks reduce cleanly step by step using equivalent parallel branches followed by series summation:',
      ),
      StimulusBlock.formula([
        'Series total: Rtot = R1 + R2 + ...   |   Equal pair in parallel: Req = R / 2',
        'Two parallel resistors: Req = (R1 × R2) / (R1 + R2)',
        'Ohmic voltage divider: Ux = U_AB × (Rx / Rtot)',
      ]),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvEeSystemAnalysis() {
  final uid = 'sm-adv-ee-sys-${smUidTag()}';

  final mSym = smPick(['m', 'J']);
  final cSym = smPick(['c', 'k']);

  final pzCase = smPick(const [
    (
      zeros: [
        [1, 0],
        [-2, 0],
      ],
      poles: [
        [-3, 1],
        [-3, -1],
        [-1, 0],
      ],
      correct: 'G(s) = ((s - 1)(s + 2)) / ((s² + 6s + 10)(s + 1))',
      wrong: [
        'G(s) = ((s + 1)(s - 2)) / ((s² + 6s + 10)(s + 1))',
        'G(s) = ((s + 1)(s - 2)) / ((s² + 6s + 10)(s - 1))',
        'G(s) = (s - 1) / ((s² + 6s + 10)(s + 1))',
      ],
      explanation:
          'Zeros at z = +1 and z = -2 give numerator (s - 1)(s + 2). Complex conjugate poles at -3 ± j produce (s + 3)² + 1 = s² + 6s + 10, paired with the real pole at s = -1 -> (s + 1).',
    ),
    (
      zeros: [
        [-1, 0],
        [2, 0],
      ],
      poles: [
        [-2, 1],
        [-2, -1],
        [-4, 0],
      ],
      correct: 'G(s) = ((s + 1)(s - 2)) / ((s² + 4s + 5)(s + 4))',
      wrong: [
        'G(s) = ((s - 1)(s + 2)) / ((s² + 4s + 5)(s + 4))',
        'G(s) = ((s + 1)(s - 2)) / ((s² + 4s + 5)(s - 4))',
        'G(s) = ((s + 1)(s - 2)) / ((s² + 2s + 5)(s + 4))',
      ],
      explanation:
          'Zeros at -1 and +2 give (s + 1)(s - 2). Poles at -2 ± j yield (s + 2)² + 1 = s² + 4s + 5, and the real pole at -4 gives factor (s + 4).',
    ),
  ]);

  final nyquistCorner = smPick([1, 5, 10]);

  final drafts = [
    QuestionDraft(
      key: 'sys-ode-$mSym-$cSym',
      prompt:
          "What is the Laplace system transfer function G(s) = Y(s) / U(s) corresponding to the differential equation $mSym·y''(t) + $cSym·y(t) - u(t) = 0 (with zero initial conditions)?",
      correctText: 'G(s) = 1 / ($mSym·s² + $cSym)',
      distractors: [
        'G(s) = 1 / (s² + $mSym·s + $cSym)',
        'G(s) = 1 / ($cSym·s² + $mSym)',
        'G(s) = s / ($mSym·s² + $cSym)',
      ],
      explanation:
          'Transforming derivatives gives (${mSym}s² + $cSym)Y(s) = U(s), so G(s) = Y(s)/U(s) = 1 / ($mSym·s² + $cSym).',
    ),
    const QuestionDraft(
      key: 'sys-command-tf',
      prompt:
          'In the standard closed-loop control system (error E = W - Y, forward path Fo(s) = R(s)·G(s)), what is the reference (command) transfer function Fw(s) = Y(s) / W(s)?',
      extraBlocks: [
        StimulusBlock.diagram(SubjectDiagramSpec(kind: 'control_loop')),
      ],
      correctText: 'Fw(s) = Fo(s) / (1 + Fo(s))',
      distractors: [
        'Fw(s) = 1 / (1 + Fo(s))',
        'Fw(s) = Fo(s)',
        'Fw(s) = 1 / Fo(s)',
      ],
      explanation:
          'Setting disturbance D = 0 gives Y = Fo(W - Y), so (1 + Fo)Y = Fo·W and Fw(s) = Fo(s) / (1 + Fo(s)).',
    ),
    const QuestionDraft(
      key: 'sys-disturbance-tf',
      prompt:
          'For the same closed control loop (setting reference W(s) = 0), what is the disturbance transfer function Fd(s) = Y(s) / D(s)?',
      correctText: 'Fd(s) = 1 / (1 + Fo(s))',
      distractors: [
        'Fd(s) = Fo(s) / (1 + Fo(s))',
        'Fd(s) = Fo(s)²',
        'Fd(s) = 1 / Fo(s)',
      ],
      explanation:
          'With W = 0, Y = -Fo·Y + D => (1 + Fo)Y = D, yielding Fd(s) = 1 / (1 + Fo(s)).',
    ),
    const QuestionDraft(
      key: 'sys-stability-equiv',
      prompt:
          'Which statement correctly links the stability of Fw(s) and Fd(s) in a standard control loop?',
      correctText:
          'If the reference transfer function Fw(s) is stable, then the disturbance transfer function Fd(s) is always stable too.',
      distractors: [
        'Fw(s) and Fd(s) are mathematically identical functions.',
        'Fw(s) is always stable while Fd(s) is always unstable.',
        'Steady-state command accuracy guarantees disturbance instability.',
      ],
      explanation:
          'Writing Fo = Zo/No shows both Fw = Zo/(Zo + No) and Fd = No/(Zo + No) share the exact same closed-loop characteristic denominator polynomial Zo(s) + No(s).',
    ),
    QuestionDraft(
      key: 'sys-nyquist-$nyquistCorner',
      prompt:
          'Which open-loop transfer function matches the Nyquist plot below (starting at +1 on the real axis for ω = 0 and arcing through the fourth quadrant toward 0 as ω -> ∞)?',
      extraBlocks: const [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'nyquist_single',
            variant: 'first_order',
            cornerLabel: '1 / (jω + 1)',
          ),
        ),
      ],
      correctText: 'Fo(s) = 1 / (s + 1)',
      distractors: [
        'Fo(s) = 1 / s',
        'Fo(s) = s',
        'Fo(s) = 1 / (s + ${nyquistCorner + 9})',
      ],
      explanation:
          'At ω = 0, Fo(0) = 1 / (0 + 1) = 1 (not 1/10, and not ∞ as in 1/s), and Re/Im parts satisfy 1/(1+ω²) and -ω/(1+ω²), tracing a fourth-quadrant semicircle.',
    ),
    const QuestionDraft(
      key: 'sys-nyquist-quadrants',
      prompt:
          'In the 3-system Nyquist plot (Curve 1 in the upper-right/4th-entry arc with 3 phase-lag turns, Curve 2 in Quadrant II, Curve 3 in Quadrant III as ω -> ∞), identify Systems 1, 2, and 3:',
      extraBlocks: [
        StimulusBlock.diagram(SubjectDiagramSpec(kind: 'nyquist_multi')),
      ],
      correctText:
          'System 1: I³-behavior, System 2: I²-behavior, System 3: I-behavior',
      distractors: [
        'System 1: P-behavior, System 2: P-behavior, System 3: P-behavior',
        'System 1: I-behavior, System 2: I³-behavior, System 3: I²-behavior',
        'System 1: I-behavior, System 2: P-behavior, System 3: I²-behavior',
      ],
      explanation:
          'With first-order lag (1 + Ts): P-behavior lies in Quadrant IV, I-behavior approaches 0 from Quadrant III (-180°), I²-behavior from Quadrant II (-270°), and I³-behavior from Quadrant I (-360°).',
    ),
    QuestionDraft(
      key: 'sys-pz-${pzCase.correct.substring(0, 20)}',
      prompt:
          'Which rational transfer function G(s) matches the pole-zero diagram shown below (○ marks zeros, × marks poles)?',
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'pole_zero',
            zeros: pzCase.zeros,
            poles: pzCase.poles,
          ),
        ),
      ],
      correctText: pzCase.correct,
      distractors: pzCase.wrong,
      explanation: pzCase.explanation,
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.electricalEngineering,
    tier: SubjectTier.advanced,
    topic: 'Control & System Analysis',
    title: 'Electrical Eng. Advanced Task 2: System Analysis',
    stimulus: const [
      StimulusBlock.paragraph(
        'Linear dynamic control loops are modeled in the Laplace domain via transfer function G(s) = Y(s) / U(s) and controller R(s), forming the open-loop transfer function Fo(s) = R(s)·G(s) = Zo(s) / No(s).',
      ),
      StimulusBlock.formula([
        "Laplace rule: L{y''(t)} = s² Y(s)  (zero initial conditions)",
        'Nyquist plot evaluates Fo(jω) in the complex plane from ω = 0 to ω -> ∞',
        'Poles of G(s) vanish the denominator; zeros vanish the numerator.',
      ]),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvMeMath2() {
  final uid = 'sm-adv-me-math-${smUidTag()}';

  final shift = smPick([0, 1, 2]);
  final aBound = shift - 1;
  final bBound = shift + 8;
  final domainText = '[$aBound, $bBound]';

  final drafts = [
    QuestionDraft(
      key: 'math2-diff-$shift',
      prompt:
          'Which statement is accurate regarding the differentiability of f on $domainText?',
      correctText: 'f is NOT differentiable at x = $shift.',
      distractors: [
        'f is differentiable for every x ∈ ℝ.',
        'f is differentiable on the entire open interval ($aBound, $bBound).',
        'f is differentiable on all of $domainText.',
      ],
      explanation:
          "Both one-sided limits of f'(x) diverge to +∞ as h -> 0 at x = $shift, creating a vertical tangent where f is not differentiable.",
    ),
    QuestionDraft(
      key: 'math2-mono-left-$shift',
      prompt:
          'What is true about the monotonicity of f on the left subinterval ($aBound, $shift)?',
      correctText: 'f is strictly increasing on ($aBound, $shift).',
      distractors: [
        'f is strictly decreasing on ($aBound, $shift).',
        'f is constant on ($aBound, $shift).',
        'f alternates between increasing and decreasing on ($aBound, $shift).',
      ],
      explanation:
          "For x < $shift, f'(x) = 1 / [3 · ($shift - x)^(2/3)] > 0 everywhere, proving f increases strictly on ($aBound, $shift).",
    ),
    QuestionDraft(
      key: 'math2-max-$shift',
      prompt: 'Where does f attain its global maximum on $domainText?',
      correctText: 'At the right endpoint x = $bBound (where f($bBound) = 3)',
      distractors: [
        'f has no global maximum.',
        'At the left endpoint x = $aBound',
        'At the cusp x = $shift',
      ],
      explanation:
          'Since f is continuous on $domainText and strictly increasing on both ($aBound, $shift) and ($shift, $bBound), its global maximum occurs at x = $bBound.',
    ),
    QuestionDraft(
      key: 'math2-min-$shift',
      prompt: 'Where does f attain its global minimum on $domainText?',
      correctText: 'At the left endpoint x = $aBound (where f($aBound) = 0)',
      distractors: [
        'f has no global minimum.',
        'At the right endpoint x = $bBound',
        'At the cusp x = $shift',
      ],
      explanation:
          'Because f increases monotonically across the whole closed interval $domainText, its global minimum is at the left endpoint x = $aBound.',
    ),
  ];

  final varExpr = shift == 0 ? 'x' : '(x - $shift)';
  final negExpr = shift == 0 ? '-x' : '($shift - x)';

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.mechanicalEngineering,
    tier: SubjectTier.advanced,
    topic: 'Calculus & Differentiability',
    title: 'Mechanical Eng. Advanced Task 1: Mathematics II',
    stimulus: [
      StimulusBlock.paragraph(
        'Consider the continuous piecewise function f : $domainText -> ℝ defined by:',
      ),
      StimulusBlock.formula([
        'f(x) = 1 + ∛$varExpr   for x ≥ $shift',
        'f(x) = 1 - ∛$negExpr  for x < $shift',
        "Derivative for x ≠ $shift: f'(x) = 1 / [3 · |$varExpr|^(2/3)] > 0",
        'At x = $shift, both left and right difference-quotient limits diverge to +∞.',
      ]),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvMeRankine() {
  final uid = 'sm-adv-me-rankine-${smUidTag()}';

  final rankNum = smPick(const [
    (h1: 200, h2: 3200, h3: 2000, h4: 190, wNet: 1190, qIn: 3000),
    (h1: 180, h2: 2980, h3: 2140, h4: 170, wNet: 830, qIn: 2800),
  ]);
  final pct = ((rankNum.wNet / rankNum.qIn) * 100).toStringAsFixed(1);

  final reheatChoice = buildShuffledDiagramOptions(const [
    OptionChoiceDraft(
      label:
          'Cycle A (reheat: constant-pressure heating between two vertical turbine stages)',
      isCorrect: true,
      diagram: SubjectDiagramSpec(kind: 'rankine_ts', variant: 'reheat'),
    ),
    OptionChoiceDraft(
      label: 'Cycle B (simple Rankine without reheat)',
      diagram: SubjectDiagramSpec(kind: 'rankine_ts', variant: 'basic'),
    ),
    OptionChoiceDraft(
      label: 'Cycle C (superheated single expansion)',
      diagram: SubjectDiagramSpec(kind: 'rankine_ts', variant: 'superheat'),
    ),
    OptionChoiceDraft(
      label: 'Cycle D (isochoric heating model)',
      diagram: SubjectDiagramSpec(kind: 'rankine_ts', variant: 'isochoric'),
    ),
  ]);

  final diagramQuestion = SubjectQuestion(
    id: '$uid-q6',
    signature: 'advanced:mechanical-engineering:rankine-reheat-diagram',
    unitId: uid,
    unitTitle: 'Mechanical Eng. Advanced Task 2: The Rankine Cycle',
    discipline: SubjectDiscipline.mechanicalEngineering,
    tier: SubjectTier.advanced,
    topic: 'Rankine Cycle',
    prompt:
        'Reheating expands steam partially in a high-pressure turbine, reheats it at constant pressure, and expands it again in a low-pressure turbine. Which T-s diagram shows this reheat cycle?',
    options: reheatChoice.options,
    optionDiagrams: reheatChoice.optionDiagrams,
    answer: reheatChoice.answer,
    explanation:
        'Reheating must show an isobaric rise upward followed by a second vertical isentropic drop (Cycle A).',
  );

  final questions = <Object>[
    const QuestionDraft(
      key: 'rankine-processes',
      prompt:
          'Which four ideal thermodynamic steps compose the basic Rankine vapor power cycle on a T-s diagram?',
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'rankine_ts',
            variant: 'basic',
            caption: 'Figure 1: Ideal Rankine cycle on a T-s diagram',
          ),
        ),
      ],
      correctText:
          'Two isentropic processes (pump, turbine) and two isobaric processes (boiler, condenser)',
      distractors: [
        'Two isothermal and two isochoric processes',
        'Two isentropic and two isothermal processes',
        'Two isothermal and two isobaric processes',
      ],
      explanation:
          'Pump compression (1->2) and turbine expansion (3->4) are isentropic (vertical on T-s), while boiler heat addition (2->3) and condenser heat rejection (4->1) occur at constant pressure (isobaric).',
    ),
    const QuestionDraft(
      key: 'rankine-steam-state',
      prompt:
          "In the standard Rankine T-s diagram where point 3 sits directly on the right saturated-vapor curve of the dome, what is the steam's condition entering the turbine?",
      correctText: 'Dry saturated vapor',
      distractors: [
        'Wet steam with dryness fraction x = 0.80',
        'Wet steam with dryness fraction x = 0.99',
        'Superheated vapor',
      ],
      explanation:
          'Sitting on the right saturation boundary line corresponds precisely to dry saturated vapor (x = 1).',
    ),
    const QuestionDraft(
      key: 'rankine-efficiency-symbolic',
      prompt:
          'With boiler heat addition (h2 - h1), turbine work output (h2 - h3), and pump work input (h1 - h4), what is thermal efficiency η?',
      correctText: 'η = ((h2 - h3) - (h1 - h4)) / (h2 - h1)',
      distractors: [
        'η = ((h2 - h3) + (h1 - h4)) / (h2 - h1)',
        'η = (h2 - h3) / (h2 - h1)',
        'η = (h2 - h1) / (h2 - h3)',
      ],
      explanation:
          'Thermal efficiency is net work (turbine output minus pump work) divided by boiler heat input: ((h2 - h3) - (h1 - h4)) / (h2 - h1).',
    ),
    QuestionDraft(
      key: 'rankine-efficiency-num-${rankNum.qIn}',
      prompt:
          'Given enthalpies h1 = ${rankNum.h1} kJ/kg (boiler inlet), h2 = ${rankNum.h2} kJ/kg (turbine inlet), h3 = ${rankNum.h3} kJ/kg (turbine exit), and h4 = ${rankNum.h4} kJ/kg (pump inlet), compute the thermal efficiency η.',
      correctText: '$pct%',
      distractors: [
        '${(((rankNum.h2 - rankNum.h3) / rankNum.qIn) * 100 + 4.5).toStringAsFixed(1)}%',
        '${((rankNum.qIn / rankNum.wNet) * 10).toStringAsFixed(1)}%',
        '${(double.parse(pct) - 8.2).toStringAsFixed(1)}%',
      ],
      explanation:
          'Wnet = (${rankNum.h2} - ${rankNum.h3}) - (${rankNum.h1} - ${rankNum.h4}) = ${rankNum.wNet} kJ/kg; Qin = ${rankNum.h2} - ${rankNum.h1} = ${rankNum.qIn} kJ/kg; η = ${rankNum.wNet}/${rankNum.qIn} = $pct%.',
    ),
    const QuestionDraft(
      key: 'rankine-condenser-pressure',
      prompt:
          'If condenser pressure is lowered while holding boiler pressure fixed in an ideal Rankine cycle, how do turbine work and thermal efficiency change?',
      correctText:
          'Both turbine work output and cycle thermal efficiency increase.',
      distractors: [
        'Turbine work increases, while cycle thermal efficiency decreases.',
        'Both turbine work and thermal efficiency decrease.',
        'Cycle efficiency stays unchanged because boiler temperature is fixed.',
      ],
      explanation:
          'Lowering condenser pressure lowers the heat-rejection temperature, expanding the T-s area and increasing both net work and η.',
    ),
    diagramQuestion,
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.mechanicalEngineering,
    tier: SubjectTier.advanced,
    topic: 'Rankine Cycle',
    title: 'Mechanical Eng. Advanced Task 2: The Rankine Cycle',
    stimulus: const [
      StimulusBlock.paragraph(
        'The Rankine vapor power cycle circulates water through four components: a pump (compressing liquid 4 -> 1), a boiler (heating at constant high pressure 1 -> 2), a turbine (expanding steam to produce work 2 -> 3), and a condenser (rejecting heat at constant low pressure 3 -> 4).',
      ),
      StimulusBlock.formula([
        'Boiler heat input: q_in = h2 - h1',
        'Net work output: w_net = (h2 - h3) - (h1 - h4)',
        'Thermal efficiency: η = w_net / q_in',
      ]),
    ],
    questions: questions,
  );
}

final List<SubjectUnitBundle Function()> advancedEngBuilders = [
  buildAdvEeResistors,
  buildAdvEeSystemAnalysis,
  buildAdvMeMath2,
  buildAdvMeRankine,
];
