import 'subject_module_helpers.dart';
import 'subject_module_types.dart';

SubjectUnitBundle buildAdvChemistryAcidBase() {
  final uid = 'sm-adv-chem-ab-${smUidTag()}';

  const titCases = [
    (
      vAcid: 20,
      cBase: 0.1,
      vBase: 10,
      ans: '0.05 mol/L',
      wrong: ['0.02 mol/L', '0.20 mol/L', '0.005 mol/L'],
    ),
    (
      vAcid: 25,
      cBase: 0.1,
      vBase: 15,
      ans: '0.06 mol/L',
      wrong: ['0.04 mol/L', '0.15 mol/L', '0.015 mol/L'],
    ),
    (
      vAcid: 40,
      cBase: 0.2,
      vBase: 10,
      ans: '0.05 mol/L',
      wrong: ['0.10 mol/L', '0.025 mol/L', '0.08 mol/L'],
    ),
    (
      vAcid: 20,
      cBase: 0.15,
      vBase: 20,
      ans: '0.15 mol/L',
      wrong: ['0.30 mol/L', '0.075 mol/L', '0.05 mol/L'],
    ),
  ];
  final tc = smPick(titCases);

  final phCase = smPick(const [
    (molar: '0.01 mol/L', exp: 2, wrong: ['1', '3', '12']),
    (molar: '0.001 mol/L', exp: 3, wrong: ['1', '2', '11']),
    (molar: '0.0001 mol/L', exp: 4, wrong: ['2', '5', '10']),
  ]);

  final drafts = [
    const QuestionDraft(
      key: 'ab-kw-value',
      prompt:
          'What is the ion product of pure water Kw at 25 °C ([H3O+] = [OH-] = 10^-7 mol/L)?',
      correctText: '10^-14 mol² / L²',
      distractors: ['10^-7 mol / L', '10^-7 mol² / L²', '10^-14 mol / L'],
      explanation:
          'Kw = [H3O+] × [OH-] = (10^-7 mol/L) × (10^-7 mol/L) = 10^-14 mol² / L².',
    ),
    const QuestionDraft(
      key: 'ab-oh-formula',
      prompt:
          'For pure water where [H3O+] = [OH-], how can the hydroxide concentration [OH-] be expressed using Kw?',
      correctText: '[OH-] = √Kw',
      distractors: ['[OH-] = √K', '[OH-] = 0.5 × [H2O]', '[OH-] = √[H2O]'],
      explanation:
          'Because Kw = [H3O+] × [OH-] and both ion concentrations are equal in pure water, Kw = [OH-]², so [OH-] = √Kw.',
    ),
    const QuestionDraft(
      key: 'ab-indicator-hh',
      prompt:
          'An organic indicator follows HInd + H2O ⇌ H3O+ + Ind-. Which equation calculates the solution pH?',
      correctText: 'pH = pKInd - log([HInd] / [Ind-])',
      distractors: [
        'pH = pKInd - log([Ind-] / [HInd])',
        'pH = pKInd - log([H3O+] / [H2O])',
        'pH = pKInd + log([HInd] / [Ind-])',
      ],
      explanation:
          'Applying Henderson-Hasselbalch pH = pKa - log([HA]/[A-]) with HA = HInd and A- = Ind- gives pH = pKInd - log([HInd] / [Ind-]).',
    ),
    const QuestionDraft(
      key: 'ab-buffer-midpoint',
      prompt:
          "According to the Henderson-Hasselbalch equation, when is a buffer's pH equal to the acid's pKa?",
      correctText:
          'When the weak acid and its conjugate base have equal concentrations.',
      distractors: [
        'When the acid concentration is ten times lower than the conjugate base.',
        'When conjugate base is completely consumed by strong acid.',
        'Only at pH = 7 regardless of the weak acid chosen.',
      ],
      explanation:
          'When [HA] = [A-], the ratio [HA]/[A-] equals 1, and since log(1) = 0, pH = pKa - 0 = pKa.',
    ),
    QuestionDraft(
      key: 'ab-tit-${tc.vAcid}-${tc.cBase}-${tc.vBase}',
      prompt:
          'A pH titration curve is recorded for ${tc.vAcid} mL of HCl using ${tc.cBase} M NaOH. The equivalence point occurs at V(NaOH) = ${tc.vBase} mL. What was the concentration of the HCl stock solution?',
      correctText: tc.ans,
      distractors: tc.wrong,
      explanation:
          'At the equivalence point n(HCl) = n(NaOH) = ${tc.cBase} × ${tc.vBase / 1000} mol. Dividing by ${tc.vAcid / 1000} L gives c(HCl) = ${tc.ans}.',
    ),
    QuestionDraft(
      key: 'ab-strong-ph-${phCase.exp}',
      prompt:
          'For a strong monoprotic acid like HNO3 at concentration ${phCase.molar}, what is the pH?',
      correctText: 'pH = ${phCase.exp}',
      distractors: phCase.wrong.map((w) => 'pH = $w').toList(),
      explanation:
          'Strong acids dissociate completely: [H3O+] = ${phCase.molar} = 10^-${phCase.exp} mol/L, so pH = -log(10^-${phCase.exp}) = ${phCase.exp}.',
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.chemistry,
    tier: SubjectTier.advanced,
    topic: 'Acid-Base Equilibrium',
    title: 'Chemistry Advanced Task 1: Acid-Base Reactions',
    stimulus: const [
      StimulusBlock.paragraph(
        'Water undergoes autoprotolysis (2 H2O ⇌ H3O+ + OH-), yielding the ionization constant Kw at 25 °C. Acid-base equilibria and buffers follow the Henderson-Hasselbalch relation:',
      ),
      StimulusBlock.formula([
        'Kw = [H3O+] × [OH-]   (at 25 °C: [H3O+] = [OH-] = 10^-7 mol/L)',
        'HA + H2O ⇌ A- + H3O+   |   Ka = [H3O+][A-] / [HA]',
        'pH = pKa + log([A-] / [HA]) = pKa - log([HA] / [A-])',
        'Strong acid: pH = -log[HA]',
      ]),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvChemistryIr() {
  final uid = 'sm-adv-chem-ir-${smUidTag()}';

  final branchQuiz = smPick(const [
    (
      prompt:
          'A CO molecule undergoes a vibrational transition with rotational quantum number changing from J = 1 to J = 0. What appears in the IR spectrum?',
      correct:
          'A peak in the P-branch at a frequency lower than ν0 due to loss of rotational energy.',
      distractors: [
        'A peak in the P-branch at a frequency lower than ν0 due to an increase in rotational energy.',
        'A peak in the R-branch at a frequency higher than ν0 due to loss of rotational energy.',
        'A peak in the R-branch at a frequency higher than ν0 due to an increase in rotational energy.',
      ],
      explanation:
          'When ΔJ = -1 (J = 1 -> 0), rotational energy decreases, shifting the transition to a frequency below ν0 in the P-branch.',
    ),
    (
      prompt:
          'A diatomic molecule absorbs IR light such that Δv = +1 and ΔJ = +1 (J = 2 to J = 3). Which spectral branch is observed?',
      correct:
          'The R-branch at a frequency higher than ν0 because rotational energy increases.',
      distractors: [
        'The P-branch at a frequency lower than ν0 because rotational energy increases.',
        'The P-branch at a frequency higher than ν0 because rotational energy decreases.',
        'No shift from ν0 because rotational energy cancels vibrational energy.',
      ],
      explanation:
          'Transitions with ΔJ = +1 add rotational energy to ΔEvib, forming the R-branch above ν0.',
    ),
  ]);

  final drafts = [
    const QuestionDraft(
      key: 'ir-active-symmetry',
      prompt:
          'Which of the following samples would NOT produce an IR absorption band?',
      correctText:
          'A molecule with complete vibrational dipole symmetry (e.g., CCl4 symmetric stretch or N2)',
      distractors: [
        'A polar alcohol containing -OH groups (e.g., CH3OH)',
        'A molecule with asymmetric polar -NH2 or -SO2 groups',
        'Water vapor (H2O)',
      ],
      explanation:
          'IR activity requires a net change in electric dipole moment during vibration; totally symmetric vibrations in symmetric or homonuclear molecules are IR inactive.',
    ),
    const QuestionDraft(
      key: 'ir-key-factors',
      prompt:
          'According to the harmonic vibrational frequency equation, on which two physical quantities does ν0 of a diatomic bond depend?',
      correctText:
          'Bond force constant k (bond strength) and the reduced mass μ of the two bonded atoms',
      distractors: [
        'Dipole moment magnitude and overall solvent density',
        'Principal quantum number and electron spin only',
        'Atmospheric pressure and molecular symmetry point group',
      ],
      explanation:
          'From ν0 = (1 / 2π) √(k / μ), frequency depends directly on the force constant k and inversely on reduced mass μ.',
    ),
    const QuestionDraft(
      key: 'ir-quantization',
      prompt:
          'What essential quantum aspect do the rigid rotator and harmonic oscillator models capture?',
      correctText:
          'The quantization of rotational and vibrational energy levels',
      distractors: [
        'Continuous bond-length thermal dissociation above room temperature',
        'Coupled anharmonic broadening between liquid solvent shells',
        'Non-periodic electron tunneling across π-orbitals',
      ],
      explanation:
          'Both models yield discrete quantized energy levels: Evib = (v + 1/2)hν0 and Erot = B·J(J + 1).',
    ),
    const QuestionDraft(
      key: 'ir-bond-order',
      prompt:
          'Order the following chemical bonds from lowest to highest characteristic IR frequency ν0 (note S is heavier than C, and triple bonds are stiffer than double bonds):',
      correctText: 'ν0(S=O) < ν0(C=O) < ν0(C=C) < ν0(C≡C)',
      distractors: [
        'ν0(C≡C) < ν0(C=C) < ν0(C=O) < ν0(S=O)',
        'ν0(C=C) < ν0(C=O) < ν0(S=O) < ν0(C≡C)',
        'ν0(C=O) < ν0(C≡C) < ν0(C=C) < ν0(S=O)',
      ],
      explanation:
          'Higher mass μ lowers ν0 (so heavier S=O is lowest), while higher bond stiffness k raises ν0 (double < triple, giving C≡C highest).',
    ),
    QuestionDraft(
      key: 'ir-branch-${branchQuiz.prompt.substring(0, 16)}',
      prompt: branchQuiz.prompt,
      correctText: branchQuiz.correct,
      distractors: branchQuiz.distractors,
      explanation: branchQuiz.explanation,
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.chemistry,
    tier: SubjectTier.advanced,
    topic: 'Infrared Spectroscopy',
    title: 'Chemistry Advanced Task 2: Infrared Spectroscopy',
    stimulus: const [
      StimulusBlock.paragraph(
        'A molecule absorbs infrared radiation when a vibration alters its net dipole moment. Treating the bond as a quantum harmonic oscillator with force constant k and reduced mass μ = (m1 · m2) / (m1 + m2) gives:',
      ),
      StimulusBlock.formula([
        'ν0 = (1 / 2π) √(k / μ)',
        'Evib = (v + 1/2) h ν0  (Δv = ±1)   |   Erot = B · J(J + 1)  (ΔJ = ±1)',
        'P-branch (ΔJ = -1): frequencies < ν0   |   R-branch (ΔJ = +1): frequencies > ν0',
      ]),
      StimulusBlock.diagram(
        SubjectDiagramSpec(
          kind: 'potential_well',
          caption:
              'Figure 1: Harmonic oscillator potential V(x) with discrete vibrational levels',
        ),
      ),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvPhysicsOscillations() {
  final uid = 'sm-adv-phys-osc-${smUidTag()}';

  final gammaTest = smPick(const [
    (w0: 5, g: 3, ans: '4 rad/s', wrong: ['2 rad/s', '8 rad/s', '√34 rad/s']),
    (
      w0: 10,
      g: 6,
      ans: '8 rad/s',
      wrong: ['4 rad/s', '16 rad/s', '√136 rad/s'],
    ),
    (
      w0: 13,
      g: 5,
      ans: '12 rad/s',
      wrong: ['8 rad/s', '18 rad/s', '√194 rad/s'],
    ),
  ]);

  final drafts = [
    const QuestionDraft(
      key: 'osc-assumptions',
      prompt:
          'Which of the following is NOT one of the physical idealizations needed to derive ω0 = √(g / l) for a simple pendulum?',
      correctText:
          'The pendulum bob is released from a specific fixed initial angle.',
      distractors: [
        'Angular displacements are small so sin(φ) ≈ φ.',
        'The mass of the string is negligible compared to the bob.',
        'The string does not stretch elastically during motion.',
      ],
      explanation:
          'Options concerning small angle, massless string, and inextensibility define the harmonic model, whereas initial displacement does not affect ω0.',
    ),
    const QuestionDraft(
      key: 'osc-sphere-integral',
      prompt:
          'Which volume integral calculates the moment of inertia I = ∫ r⊥² dm of a homogeneous sphere (density ρ, radius R) about an axis through its center?',
      correctText: 'I = ρ ∫_0^R ∫_0^π ∫_0^{2π} r^4 sin³(θ) dφ dθ dr',
      distractors: [
        'I = ρ ∫_0^R ∫_0^π ∫_0^{2π} r² sin(θ) dφ dθ dr',
        'I = ρ ∫_0^R ∫_0^π ∫_0^{2π} r² sin²(θ) dφ dθ dr',
        'I = ρ ∫_0^R ∫_0^π ∫_0^{2π} (r + R) sin(θ) dφ dθ dr',
      ],
      explanation:
          'In spherical coordinates dV = r² sin(θ) dr dθ dφ and r⊥ = r sin(θ), so r⊥² dV = r⁴ sin³(θ) dr dθ dφ.',
    ),
    const QuestionDraft(
      key: 'osc-steiner',
      prompt:
          'For a uniform spherical bob of mass m and radius r suspended so its center of mass is at distance l from the pivot (Icm = 2/5 m r²), what is its moment of inertia I?',
      correctText: 'I = m (l² + (2/5) r²)',
      distractors: [
        'I = (2/5) m l² r²',
        'I = m (l² + (4π/3) r³)',
        'I = m l²',
      ],
      explanation:
          "By the parallel axis theorem (Steiner's theorem), I = Icm + m l² = m(l² + 2/5 r²).",
    ),
    const QuestionDraft(
      key: 'osc-weak-damping-formula',
      prompt:
          'With air resistance producing eigenvalues λ = -γ ± √(γ² - ω0²) for weak damping (γ < ω0), what is the oscillation angular frequency ω?',
      correctText: 'ω = √(ω0² - γ²)',
      distractors: ['ω = ω0 - γ', 'ω = √(γ² - ω0²)', 'ω = ω0 + γ'],
      explanation:
          'For γ < ω0, √(γ² - ω0²) = i √(ω0² - γ²), so the imaginary part defining oscillatory frequency is ω = √(ω0² - γ²).',
    ),
    QuestionDraft(
      key: 'osc-weak-damping-num-${gammaTest.w0}-${gammaTest.g}',
      prompt:
          'A weakly damped oscillator has undamped frequency ω0 = ${gammaTest.w0} rad/s and damping constant γ = ${gammaTest.g} s⁻¹. What is the damped angular frequency ω?',
      correctText: gammaTest.ans,
      distractors: gammaTest.wrong,
      explanation:
          'ω = √(${gammaTest.w0}² - ${gammaTest.g}²) = √(${gammaTest.w0 * gammaTest.w0 - gammaTest.g * gammaTest.g}) = ${gammaTest.ans}.',
    ),
    const QuestionDraft(
      key: 'osc-rlc-resonance',
      prompt:
          'A series circuit contains resistor R, inductor L, and capacitor C driven by alternating voltage U0 e^(iωt). Which statement is true at electrical resonance?',
      correctText:
          'UC and UL are equal in magnitude and opposite in phase (180° apart).',
      distractors: [
        'Current amplitude reaches its minimum possible value.',
        'UC leads UL by a phase of 90°.',
        'Impedance Z drops to zero even when R > 0.',
      ],
      explanation:
          'At resonance ωL = 1/(ωC), so inductor (+90° relative to I) and capacitor (-90° relative to I) voltages are equal in magnitude and cancel out in phase.',
    ),
    const QuestionDraft(
      key: 'osc-coupled-bobs',
      prompt:
          'Two identical pendulums are weakly coupled by a light spring. Initially pendulum 1 is displaced by A and pendulum 2 rests at 0. How does the system behave?',
      correctText:
          'Energy transfers periodically back and forth between pendulum 1 and pendulum 2 (beating).',
      distractors: [
        'The two amplitudes immediately decay to zero even without friction.',
        'Both bobs oscillate strictly in phase from t = 0 onward.',
        'Only pendulum 1 oscillates while pendulum 2 remains motionless.',
      ],
      explanation:
          'Coupling excites pendulum 2 into motion while draining pendulum 1, then reverses symmetrically by conservation of energy.',
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.physics,
    tier: SubjectTier.advanced,
    topic: 'Oscillations & Corrections',
    title: 'Physics Advanced Task 1: Oscillations and Corrections',
    stimulus: const [
      StimulusBlock.paragraph(
        'Rigid-body rotational inertia is I = ∫ r⊥² dm. By the parallel axis (Steiner) theorem, shifting an axis by distance l from the center of mass gives I = Icm + m l². Corrections to an ideal simple pendulum (ω0 = √(g / l)) incorporate finite sphere size, weak viscous damping (-2γm v), and large-angle nonlinearity:',
      ),
      StimulusBlock.formula([
        'Icm (solid sphere, radius r) = (2/5) m r²',
        'Weakly damped solutions: x(t) = A e^(λt),   λ = -γ ± √(γ² - ω0²)',
        'Series RLC mesh law: UL + UC + UR = U(t)',
      ]),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvPhysicsWavesSolids() {
  final uid = 'sm-adv-phys-ws-${smUidTag()}';

  final interceptTriple = smPick(const [
    [6, 2, 3],
    [4, 2, 4],
    [3, 6, 2],
    [2, 3, 6],
    [6, 3, 2],
  ]);
  final ix = interceptTriple[0];
  final iy = interceptTriple[1];
  final iz = interceptTriple[2];
  final lcmVal = smLcm(smLcm(ix, iy), iz);
  final rawH = lcmVal ~/ ix;
  final rawK = lcmVal ~/ iy;
  final rawL = lcmVal ~/ iz;
  final g = smGcd(smGcd(rawH, rawK), rawL);
  final h = rawH ~/ g;
  final k = rawK ~/ g;
  final l = rawL ~/ g;
  final millerCorrect = '($h, $k, $l)';
  final d1 = '($ix, $iy, $iz)';
  final d2 = '(${h + 1}, $k, $l)';
  final d3 = '($l, $k, ${h == l ? h + 1 : h})';

  final crystalQuiz = smPick(const [
    (
      name: 'Hexagonal primitive',
      condition: 'a = b ≠ c and α = β = 90°, γ = 120°',
      wrong: [
        'Cubic primitive',
        'Rhombohedral primitive',
        'Tetragonal body-centered',
      ],
      aLabel: 'a',
      bLabel: 'b (= a)',
      cLabel: 'c (≠ a)',
      anglesLabel: 'α = β = 90°, γ = 120°',
    ),
    (
      name: 'Tetragonal primitive',
      condition: 'a = b ≠ c and α = β = γ = 90°',
      wrong: ['Hexagonal primitive', 'Triclinic primitive', 'Cubic primitive'],
      aLabel: 'a',
      bLabel: 'b (= a)',
      cLabel: 'c (≠ a)',
      anglesLabel: 'α = β = γ = 90°',
    ),
    (
      name: 'Cubic primitive',
      condition: 'a = b = c and α = β = γ = 90°',
      wrong: [
        'Hexagonal primitive',
        'Orthorhombic primitive',
        'Monoclinic primitive',
      ],
      aLabel: 'a',
      bLabel: 'b (= a)',
      cLabel: 'c (= a)',
      anglesLabel: 'α = β = γ = 90°',
    ),
  ]);

  final dopplerDir = smPick(const [
    (
      label: 'towards the observer',
      correct: "f' = f / (1 - vS / vph)",
      wrong: [
        "f' = f / (1 + vS / vph)",
        "f' = f × (1 - vS / vph)",
        "f' = f × (1 + vS / vph)",
      ],
      explanation:
          "When the source moves toward the observer, λ' = λ(1 - vS/vph) shrinks, so f' = vph / λ' = f / (1 - vS / vph) increases.",
    ),
    (
      label: 'away from the observer',
      correct: "f' = f / (1 + vS / vph)",
      wrong: [
        "f' = f / (1 - vS / vph)",
        "f' = f × (1 + vS / vph)",
        "f' = f × (1 - vS / vph)",
      ],
      explanation:
          "When the source recedes, λ' = λ(1 + vS/vph) lengthens, so observed frequency drops to f' = f / (1 + vS / vph).",
    ),
  ]);

  final drafts = [
    QuestionDraft(
      key: 'doppler-${dopplerDir.label}',
      prompt:
          "A sound emitter moving ${dopplerDir.label} at velocity vS emits frequency f in a medium with phase speed vph. What frequency f' does a stationary observer measure?",
      correctText: dopplerDir.correct,
      distractors: dopplerDir.wrong,
      explanation: dopplerDir.explanation,
    ),
    const QuestionDraft(
      key: 'diffraction-small-slit',
      prompt:
          'Light of wavelength λ diffracts through a slit of width D where I(θ) = I0 [sin((πD/λ)sinθ) / ((πD/λ)sinθ)]². What happens when D ≪ λ?',
      correctText:
          'The central diffraction maximum spreads very wide across the entire screen.',
      distractors: [
        'A razor-sharp geometric shadow forms without any spreading.',
        'Hundreds of tightly packed interference fringes crowd near θ = 0.',
        'All intensity drops strictly to zero in the forward direction.',
      ],
      explanation:
          'Since sin(θmin) = λ / D ≥ 1 when D ≪ λ, no diffraction minimum fits on the screen, leaving one very broad spherical wave pattern.',
    ),
    QuestionDraft(
      key: 'miller-$ix-$iy-$iz',
      prompt:
          'Determine the Miller indices (h, k, l) for a crystal lattice plane intersecting the axes at x = $ix, y = $iy, and z = $iz.',
      correctText: millerCorrect,
      distractors: [d1, d2, d3],
      explanation:
          'Invert the intercepts to (1/$ix, 1/$iy, 1/$iz) and clear denominators using least common multiple $lcmVal: giving $millerCorrect.',
    ),
    QuestionDraft(
      key: 'crystal-${crystalQuiz.name}',
      prompt:
          'Which crystal system is defined by lattice vector magnitudes and angles ${crystalQuiz.condition}?',
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'crystal_axes',
            aLabel: crystalQuiz.aLabel,
            bLabel: crystalQuiz.bLabel,
            cLabel: crystalQuiz.cLabel,
            anglesLabel: crystalQuiz.anglesLabel,
          ),
        ),
      ],
      correctText: crystalQuiz.name,
      distractors: crystalQuiz.wrong,
      explanation: '${crystalQuiz.name} lattices satisfy ${crystalQuiz.condition}.',
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.physics,
    tier: SubjectTier.advanced,
    topic: 'Waves & Solid States',
    title: 'Physics Advanced Task 2: Waves and Solid States',
    stimulus: const [
      StimulusBlock.paragraph(
        'A wave propagates with phase speed vph = λ · f (in vacuum c = λ · f). In crystallography, lattice planes are indexed by Miller indices (h k l): (1) note the axis intercepts (x, y, z), (2) take reciprocals (1/x, 1/y, 1/z), and (3) clear fractions to obtain the smallest coprime integers.',
      ),
      StimulusBlock.formula([
        "Doppler wavelength (receding source): λ' = λ (1 + vS / vph)",
        'Bragg diffraction condition: m λ = 2 d_hkl sin θ',
      ]),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvCsCombinationalLogic() {
  final uid = 'sm-adv-cs-logic-${smUidTag()}';

  final invertC = smPick([true, false]);
  final rows3 = [
    [0, 0, 0, (0 | 0) & (invertC ? 1 : 0)],
    [0, 0, 1, (0 | 0) & (invertC ? 0 : 1)],
    [0, 1, 0, (0 | 1) & (invertC ? 1 : 0)],
    [0, 1, 1, (0 | 1) & (invertC ? 0 : 1)],
    [1, 0, 0, (1 | 0) & (invertC ? 1 : 0)],
    [1, 0, 1, (1 | 0) & (invertC ? 0 : 1)],
    [1, 1, 0, (1 | 1) & (invertC ? 1 : 0)],
    [1, 1, 1, (1 | 1) & (invertC ? 0 : 1)],
  ];
  final ansI = rows3[1][3];
  final ansIi = rows3[3][3];
  final ansIii = rows3[4][3];
  final ansStr = 'i = $ansI; ii = $ansIi; iii = $ansIii';
  const allBitCombos = [
    'i = 0; ii = 1; iii = 1',
    'i = 1; ii = 1; iii = 1',
    'i = 0; ii = 0; iii = 0',
    'i = 0; ii = 0; iii = 1',
    'i = 1; ii = 0; iii = 0',
  ];
  final wrongBits = allBitCombos.where((x) => x != ansStr).take(3).toList();

  final mBits = [
    smRandInt(0, 1),
    smRandInt(0, 1),
    smRandInt(0, 1),
    smRandInt(0, 1),
  ];
  String lit(String name, int bit) => bit == 1 ? name : '¬$name';
  final mintermCorrect =
      '${lit('A', mBits[0])} ∧ ${lit('B', mBits[1])} ∧ ${lit('C', mBits[2])} ∧ ${lit('D', mBits[3])}';
  final mintermFlip =
      '${lit('A', 1 - mBits[0])} ∧ ${lit('B', 1 - mBits[1])} ∧ ${lit('C', mBits[2])} ∧ ${lit('D', mBits[3])}';
  final mintermOr =
      '${lit('A', mBits[0])} ∨ ${lit('B', mBits[1])} ∨ ${lit('C', mBits[2])} ∨ ${lit('D', mBits[3])}';
  final mintermPartial =
      '${lit('A', mBits[0])} ∧ ${lit('C', mBits[2])} ∧ ${lit('D', mBits[3])}';

  final targetA = smRandInt(0, 1);
  final targetB = smRandInt(0, 1);
  final ttFormula =
      "${targetA == 1 ? 'A' : '¬A'} ∧ ${targetB == 1 ? 'B' : '¬B'}";

  final drafts = [
    QuestionDraft(
      key: 'logic-tt-single-$targetA-$targetB',
      prompt:
          'Which Boolean expression matches the 2-input truth table below (X = 1 in exactly one row)?',
      extraBlocks: [
        StimulusBlock.table(
          headers: const ['A', 'B', 'X'],
          rows: [
            ['0', '0', (targetA == 0 && targetB == 0) ? '1' : '0'],
            ['0', '1', (targetA == 0 && targetB == 1) ? '1' : '0'],
            ['1', '0', (targetA == 1 && targetB == 0) ? '1' : '0'],
            ['1', '1', (targetA == 1 && targetB == 1) ? '1' : '0'],
          ],
        ),
      ],
      correctText: 'X = $ttFormula',
      distractors: [
        "X = ${targetA == 1 ? '¬A' : 'A'} ∧ ${targetB == 1 ? 'B' : '¬B'}",
        "X = ${targetA == 1 ? 'A' : '¬A'} ∨ ${targetB == 1 ? 'B' : '¬B'}",
        "X = ${targetA == 1 ? '¬A' : 'A'} ∨ ${targetB == 1 ? '¬B' : 'B'}",
      ],
      explanation:
          'X equals 1 only when A = $targetA and B = $targetB, corresponding to the minterm $ttFormula.',
    ),
    const QuestionDraft(
      key: 'logic-alarm-sensors',
      prompt:
          'A shop places sensors at all windows, doors, and showcases. The alarm triggers if at least one sensor detects an anomaly. Which gate models this?',
      correctText: 'An OR operation combining all sensors',
      distractors: [
        'An AND operation combining all sensors',
        'One AND combined with negated sensors',
        'A NOT gate on the showcase sensor',
      ],
      explanation:
          "An OR gate outputs 1 whenever one or more inputs equal 1, matching 'at least one sensor triggers'.",
    ),
    QuestionDraft(
      key: 'logic-missing-$invertC',
      prompt:
          "Evaluate the circuit X = (A ∨ B) ∧ ${invertC ? '¬C' : 'C'} to fill the missing entries (i, ii, iii) in the truth table:",
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'logic_gate',
            topology: 'or_and_not',
            inputs: ['A', 'B', invertC ? '¬C' : 'C'],
          ),
        ),
        StimulusBlock.table(
          headers: const ['A', 'B', 'C', 'X'],
          rows: List.generate(rows3.length, (idx) {
            final r = rows3[idx];
            return [
              '${r[0]}',
              '${r[1]}',
              '${r[2]}',
              idx == 1
                  ? 'i'
                  : idx == 3
                      ? 'ii'
                      : idx == 4
                          ? 'iii'
                          : '${r[3]}',
            ];
          }),
        ),
      ],
      correctText: ansStr,
      distractors: wrongBits,
      explanation:
          "Evaluating (A ∨ B) ∧ ${invertC ? '¬C' : 'C'} on (0,0,1), (0,1,1), and (1,0,0) produces $ansStr.",
    ),
    const QuestionDraft(
      key: 'logic-nor-gate-trace',
      prompt:
          'Consider a gate network where input A first passes through a NOT gate, combines with B in an OR gate, and then passes through a final NOT bubble at output X. What is X?',
      extraBlocks: [
        StimulusBlock.diagram(
          SubjectDiagramSpec(
            kind: 'logic_gate',
            topology: 'or_not_out',
            inputs: ['¬A', 'B'],
          ),
        ),
      ],
      correctText: 'X = ¬(¬A ∨ B)  (equivalently A ∧ ¬B)',
      distractors: ['X = ¬A ∨ B', 'X = A ∧ B', 'X = ¬A ∧ B'],
      explanation:
          'The OR stage yields (¬A ∨ B), and the final inverter negates the whole expression to ¬(¬A ∨ B) = A ∧ ¬B.',
    ),
    QuestionDraft(
      key: 'logic-cdnf4-${mBits.join()}',
      prompt:
          'A truth table over inputs A, B, C, D outputs X = 1 for the row A = ${mBits[0]}, B = ${mBits[1]}, C = ${mBits[2]}, D = ${mBits[3]}. What is the minterm for this row?',
      correctText: mintermCorrect,
      distractors: [mintermFlip, mintermOr, mintermPartial],
      explanation:
          'A minterm is an AND conjunction across all inputs where variables equal to 0 are negated (¬) and variables equal to 1 remain unnegated.',
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.computerScience,
    tier: SubjectTier.advanced,
    topic: 'Combinational Logic',
    title: 'Computer Science Advanced Task 1: Combinational Logic',
    stimulus: const [
      StimulusBlock.paragraph(
        'Combinational logic circuits compose AND (∧), OR (∨), and NOT (¬) operations over binary inputs {0, 1}. Every truth table can be written in Canonical Disjunctive Normal Form (CDNF) as an OR sum of minterms, one AND minterm for every row where output X = 1:',
      ),
      StimulusBlock.table(
        headers: ['A', 'B', 'A ∧ B (AND)', 'A ∨ B (OR)', '¬A (NOT)'],
        rows: [
          ['0', '0', '0', '0', '1'],
          ['0', '1', '0', '1', '1'],
          ['1', '0', '0', '1', '0'],
          ['1', '1', '1', '1', '0'],
        ],
      ),
    ],
    questions: drafts,
  );
}

SubjectUnitBundle buildAdvCsMatrices() {
  final uid = 'sm-adv-cs-mat-${smUidTag()}';

  final k = smRandInt(1, 5);
  final diag = k + 1;
  final det = diag * diag - 1;
  final eig1 = k;
  final eig2 = k + 2;

  final u = [smRandInt(1, 4), smRandInt(1, 4), smRandInt(1, 5)];
  final v = [smRandInt(2, 5), smRandInt(1, 4), smRandInt(1, 4)];
  final dot = u[0] * v[0] + u[1] * v[1] + u[2] * v[2];
  final rowsN = smPick([2, 3, 4]);

  final drafts = [
    QuestionDraft(
      key: 'mat-rank-$diag',
      prompt:
          'Consider the 2 × 2 matrix M = [[$diag, 1], [1, $diag]]. What is the rank of M?',
      correctText: '2',
      distractors: const ['1', '4', '0'],
      explanation:
          'det(M) = $diag×$diag - 1×1 = $det ≠ 0. Because the determinant is non-zero, both rows/columns are linearly independent and rank(M) = 2.',
    ),
    QuestionDraft(
      key: 'mat-eig-$eig1-$eig2',
      prompt:
          'What are the eigenvalues λ of the 2 × 2 matrix M = [[$diag, 1], [1, $diag]]?',
      correctText: '$eig1, $eig2',
      distractors: ['$diag, $diag', '1, $eig2', '$eig1, ${eig2 + 2}'],
      explanation:
          'Solving det(M - λI) = ($diag - λ)² - 1 = 0 gives $diag - λ = ±1, so λ = $eig1 and λ = $eig2.',
    ),
    QuestionDraft(
      key: 'mat-pca-dim-$rowsN',
      prompt:
          'A dataset matrix has $rowsN observation rows and 3 feature columns ($rowsN × 3). After PCA keeping only the first principal component, what is the resulting matrix dimension?',
      correctText: '$rowsN × 1',
      distractors: ['1 × $rowsN', '1 × 1', '$rowsN × 3'],
      explanation:
          'Keeping 1 principal component reduces the feature dimension from 3 to 1 while preserving all $rowsN observations, yielding $rowsN × 1.',
    ),
    QuestionDraft(
      key: 'mat-dot-${u.join(',')}-${v.join(',')}',
      prompt:
          "Compute the dot product u · v of the two vectors u = [${u.join(', ')}] and v = [${v.join(', ')}].",
      correctText: '$dot',
      distractors: [
        '${dot + 4}',
        '${dot - 6 > 2 ? dot - 6 : 2}',
        '${u.reduce((a, b) => a + b) + v.reduce((a, b) => a + b)}',
      ],
      explanation:
          'u · v = (${u[0]}×${v[0]}) + (${u[1]}×${v[1]}) + (${u[2]}×${v[2]}) = $dot.',
    ),
    const QuestionDraft(
      key: 'mat-invertible',
      prompt:
          'Which condition holds for a square n × n matrix A to be invertible (bijective)?',
      correctText:
          'A has full rank n (linearly independent columns) and det(A) ≠ 0.',
      distractors: [
        'Its columns are linearly dependent with rank < n.',
        'det(A) must be strictly equal to zero.',
        'A has full rank n while det(A) may be either zero or non-zero.',
      ],
      explanation:
          'Invertibility is equivalent to linear independence of all n column vectors, full rank n, and a non-zero determinant.',
    ),
    const QuestionDraft(
      key: 'mat-pca-variance',
      prompt:
          'What is a standard rule of thumb for choosing how many principal components to retain in PCA?',
      correctText:
          'Retain the smallest set of top principal components that explain at least ~90% of total variance.',
      distractors: [
        'Discard all components with large eigenvalues.',
        'Retain every component regardless of dataset dimensionality.',
        'Always retain only components accounting for under 5% variance.',
      ],
      explanation:
          'PCA ranks components by explained variance so keeping top components exceeding a ~90% threshold preserves structure while compressing dimension.',
    ),
  ];

  return assembleUnitBundle(
    id: uid,
    discipline: SubjectDiscipline.computerScience,
    tier: SubjectTier.advanced,
    topic: 'Linear Transformations & Matrices',
    title: 'Computer Science Advanced Task 2: Linear Transformations',
    stimulus: const [
      StimulusBlock.paragraph(
        'Linear transformations of high-dimensional data rely on matrix rank (number of linearly independent rows/columns), determinants, and eigenvalues. Methods such as PCA project row observations onto lower-dimensional subspaces maximizing retained variance:',
      ),
      StimulusBlock.formula([
        'det([[a, b], [c, d]]) = a·d - b·c',
        'Characteristic equation: det(A - λI) = 0',
        'PCA / LDA projection on n observations keeping k components => n × k matrix',
      ]),
    ],
    questions: drafts,
  );
}

final List<SubjectUnitBundle Function()> advancedStemBuilders = [
  buildAdvChemistryAcidBase,
  buildAdvChemistryIr,
  buildAdvPhysicsOscillations,
  buildAdvPhysicsWavesSolids,
  buildAdvCsCombinationalLogic,
  buildAdvCsMatrices,
];
