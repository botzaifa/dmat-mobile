const List<String> subjectOptionLabels = ['a', 'b', 'c', 'd'];

enum SubjectTier {
  basic,
  advanced,
}

enum SubjectTierFilter {
  basic,
  advanced,
  mixed,
}

extension SubjectTierFilterX on SubjectTierFilter {
  String get id => name;

  String get label {
    switch (this) {
      case SubjectTierFilter.basic:
        return 'Basic Tasks';
      case SubjectTierFilter.advanced:
        return 'Advanced Tasks';
      case SubjectTierFilter.mixed:
        return 'Combined (Basic & Advanced)';
    }
  }

  static SubjectTierFilter fromString(String? raw) {
    switch (raw) {
      case 'basic':
        return SubjectTierFilter.basic;
      case 'advanced':
        return SubjectTierFilter.advanced;
      default:
        return SubjectTierFilter.mixed;
    }
  }
}

enum SubjectDiscipline {
  chemistry,
  physics,
  computerScience,
  electricalEngineering,
  mechanicalEngineering,
}

extension SubjectDisciplineX on SubjectDiscipline {
  String get id {
    switch (this) {
      case SubjectDiscipline.chemistry:
        return 'chemistry';
      case SubjectDiscipline.physics:
        return 'physics';
      case SubjectDiscipline.computerScience:
        return 'computer-science';
      case SubjectDiscipline.electricalEngineering:
        return 'electrical-engineering';
      case SubjectDiscipline.mechanicalEngineering:
        return 'mechanical-engineering';
    }
  }

  String get label {
    switch (this) {
      case SubjectDiscipline.chemistry:
        return 'Chemistry';
      case SubjectDiscipline.physics:
        return 'Physics';
      case SubjectDiscipline.computerScience:
        return 'Computer Science';
      case SubjectDiscipline.electricalEngineering:
        return 'Electrical Engineering';
      case SubjectDiscipline.mechanicalEngineering:
        return 'Mechanical Engineering';
    }
  }

  static SubjectDiscipline fromString(String? raw) {
    return SubjectDiscipline.values.firstWhere(
      (d) => d.id == raw || d.name == raw,
      orElse: () => SubjectDiscipline.chemistry,
    );
  }
}

enum SubjectDisciplineFilter {
  all,
  chemistry,
  physics,
  computerScience,
  electricalEngineering,
  mechanicalEngineering,
}

extension SubjectDisciplineFilterX on SubjectDisciplineFilter {
  String get id {
    switch (this) {
      case SubjectDisciplineFilter.all:
        return 'all';
      case SubjectDisciplineFilter.chemistry:
        return 'chemistry';
      case SubjectDisciplineFilter.physics:
        return 'physics';
      case SubjectDisciplineFilter.computerScience:
        return 'computer-science';
      case SubjectDisciplineFilter.electricalEngineering:
        return 'electrical-engineering';
      case SubjectDisciplineFilter.mechanicalEngineering:
        return 'mechanical-engineering';
    }
  }

  String get label {
    switch (this) {
      case SubjectDisciplineFilter.all:
        return 'All 5 Disciplines';
      case SubjectDisciplineFilter.chemistry:
        return 'Chemistry';
      case SubjectDisciplineFilter.physics:
        return 'Physics';
      case SubjectDisciplineFilter.computerScience:
        return 'Computer Science';
      case SubjectDisciplineFilter.electricalEngineering:
        return 'Electrical Engineering';
      case SubjectDisciplineFilter.mechanicalEngineering:
        return 'Mechanical Engineering';
    }
  }

  static SubjectDisciplineFilter fromString(String? raw) {
    return SubjectDisciplineFilter.values.firstWhere(
      (d) => d.id == raw || d.name == raw,
      orElse: () => SubjectDisciplineFilter.all,
    );
  }
}

class ResistorSegment {
  const ResistorSegment.series(this.value)
      : type = 'series',
        values = const [];

  const ResistorSegment.parallel(this.values)
      : type = 'parallel',
        value = 0;

  final String type;
  final int value;
  final List<int> values;

  Map<String, dynamic> toJson() => {
        'type': type,
        'value': value,
        'values': values,
      };

  factory ResistorSegment.fromJson(Map<String, dynamic> json) {
    if (json['type'] == 'parallel') {
      return ResistorSegment.parallel(
        List<int>.from((json['values'] as List?) ?? const []),
      );
    }
    return ResistorSegment.series(json['value'] as int? ?? 0);
  }
}

class SubjectDiagramSpec {
  const SubjectDiagramSpec({
    required this.kind,
    this.variant,
    this.periodLabel,
    this.amplitudeLabel,
    this.caption,
    this.resistors = const [],
    this.segments = const [],
    this.topology,
    this.inputs = const [],
    this.aLabel,
    this.bLabel,
    this.cLabel,
    this.anglesLabel,
    this.cornerLabel,
    this.zeros = const [],
    this.poles = const [],
  });

  final String kind;
  final String? variant;
  final String? periodLabel;
  final String? amplitudeLabel;
  final String? caption;
  final List<int> resistors;
  final List<ResistorSegment> segments;
  final String? topology;
  final List<String> inputs;
  final String? aLabel;
  final String? bLabel;
  final String? cLabel;
  final String? anglesLabel;
  final String? cornerLabel;
  final List<List<int>> zeros;
  final List<List<int>> poles;

  Map<String, dynamic> toJson() => {
        'kind': kind,
        if (variant != null) 'variant': variant,
        if (periodLabel != null) 'periodLabel': periodLabel,
        if (amplitudeLabel != null) 'amplitudeLabel': amplitudeLabel,
        if (caption != null) 'caption': caption,
        if (resistors.isNotEmpty) 'resistors': resistors,
        if (segments.isNotEmpty)
          'segments': segments.map((s) => s.toJson()).toList(),
        if (topology != null) 'topology': topology,
        if (inputs.isNotEmpty) 'inputs': inputs,
        if (aLabel != null) 'aLabel': aLabel,
        if (bLabel != null) 'bLabel': bLabel,
        if (cLabel != null) 'cLabel': cLabel,
        if (anglesLabel != null) 'anglesLabel': anglesLabel,
        if (cornerLabel != null) 'cornerLabel': cornerLabel,
        if (zeros.isNotEmpty) 'zeros': zeros,
        if (poles.isNotEmpty) 'poles': poles,
      };

  factory SubjectDiagramSpec.fromJson(Map<String, dynamic> json) =>
      SubjectDiagramSpec(
        kind: json['kind'] as String,
        variant: json['variant'] as String?,
        periodLabel: json['periodLabel'] as String?,
        amplitudeLabel: json['amplitudeLabel'] as String?,
        caption: json['caption'] as String?,
        resistors: List<int>.from((json['resistors'] as List?) ?? const []),
        segments: ((json['segments'] as List?) ?? const [])
            .map((e) => ResistorSegment.fromJson(e as Map<String, dynamic>))
            .toList(),
        topology: json['topology'] as String?,
        inputs: List<String>.from((json['inputs'] as List?) ?? const []),
        aLabel: json['aLabel'] as String?,
        bLabel: json['bLabel'] as String?,
        cLabel: json['cLabel'] as String?,
        anglesLabel: json['anglesLabel'] as String?,
        cornerLabel: json['cornerLabel'] as String?,
        zeros: ((json['zeros'] as List?) ?? const [])
            .map((e) => List<int>.from(e as List))
            .toList(),
        poles: ((json['poles'] as List?) ?? const [])
            .map((e) => List<int>.from(e as List))
            .toList(),
      );
}

class StimulusBlock {
  const StimulusBlock.paragraph(this.text)
      : kind = 'paragraph',
        items = const [],
        lines = const [],
        label = null,
        headers = const [],
        rows = const [],
        caption = null,
        spec = null;

  const StimulusBlock.bullets(this.items)
      : kind = 'bullets',
        text = null,
        lines = const [],
        label = null,
        headers = const [],
        rows = const [],
        caption = null,
        spec = null;

  const StimulusBlock.formula(this.lines, {this.label})
      : kind = 'formula',
        text = null,
        items = const [],
        headers = const [],
        rows = const [],
        caption = null,
        spec = null;

  const StimulusBlock.code(this.lines)
      : kind = 'code',
        text = null,
        items = const [],
        label = null,
        headers = const [],
        rows = const [],
        caption = null,
        spec = null;

  const StimulusBlock.table({
    required this.headers,
    required this.rows,
    this.caption,
  })  : kind = 'table',
        text = null,
        items = const [],
        lines = const [],
        label = null,
        spec = null;

  const StimulusBlock.diagram(this.spec)
      : kind = 'diagram',
        text = null,
        items = const [],
        lines = const [],
        label = null,
        headers = const [],
        rows = const [],
        caption = null;

  final String kind;
  final String? text;
  final List<String> items;
  final List<String> lines;
  final String? label;
  final List<String> headers;
  final List<List<String>> rows;
  final String? caption;
  final SubjectDiagramSpec? spec;

  Map<String, dynamic> toJson() {
    switch (kind) {
      case 'paragraph':
        return {'kind': kind, 'text': text};
      case 'bullets':
        return {'kind': kind, 'items': items};
      case 'formula':
        return {'kind': kind, 'lines': lines, if (label != null) 'label': label};
      case 'code':
        return {'kind': kind, 'lines': lines};
      case 'table':
        return {
          'kind': kind,
          'headers': headers,
          'rows': rows,
          if (caption != null) 'caption': caption,
        };
      case 'diagram':
        return {'kind': kind, 'spec': spec!.toJson()};
      default:
        return {'kind': kind};
    }
  }

  factory StimulusBlock.fromJson(Map<String, dynamic> json) {
    final k = json['kind'] as String;
    switch (k) {
      case 'paragraph':
        return StimulusBlock.paragraph(json['text'] as String? ?? '');
      case 'bullets':
        return StimulusBlock.bullets(
          List<String>.from((json['items'] as List?) ?? const []),
        );
      case 'formula':
        return StimulusBlock.formula(
          List<String>.from((json['lines'] as List?) ?? const []),
          label: json['label'] as String?,
        );
      case 'code':
        return StimulusBlock.code(
          List<String>.from((json['lines'] as List?) ?? const []),
        );
      case 'table':
        return StimulusBlock.table(
          headers: List<String>.from((json['headers'] as List?) ?? const []),
          rows: ((json['rows'] as List?) ?? const [])
              .map((r) => List<String>.from(r as List))
              .toList(),
          caption: json['caption'] as String?,
        );
      case 'diagram':
        return StimulusBlock.diagram(
          SubjectDiagramSpec.fromJson(json['spec'] as Map<String, dynamic>),
        );
      default:
        return const StimulusBlock.paragraph('');
    }
  }
}

class SubjectTaskUnit {
  const SubjectTaskUnit({
    required this.id,
    required this.discipline,
    required this.tier,
    required this.topic,
    required this.title,
    required this.stimulus,
  });

  final String id;
  final SubjectDiscipline discipline;
  final SubjectTier tier;
  final String topic;
  final String title;
  final List<StimulusBlock> stimulus;

  SubjectTaskUnit copyWith({String? id}) => SubjectTaskUnit(
        id: id ?? this.id,
        discipline: discipline,
        tier: tier,
        topic: topic,
        title: title,
        stimulus: stimulus,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'discipline': discipline.id,
        'tier': tier.name,
        'topic': topic,
        'title': title,
        'stimulus': stimulus.map((b) => b.toJson()).toList(),
      };

  factory SubjectTaskUnit.fromJson(Map<String, dynamic> json) =>
      SubjectTaskUnit(
        id: json['id'] as String,
        discipline: SubjectDisciplineX.fromString(json['discipline'] as String?),
        tier: json['tier'] == 'advanced'
            ? SubjectTier.advanced
            : SubjectTier.basic,
        topic: json['topic'] as String,
        title: json['title'] as String,
        stimulus: ((json['stimulus'] as List?) ?? const [])
            .map((b) => StimulusBlock.fromJson(b as Map<String, dynamic>))
            .toList(),
      );
}

class SubjectQuestion {
  const SubjectQuestion({
    required this.id,
    required this.signature,
    required this.unitId,
    required this.unitTitle,
    required this.discipline,
    required this.tier,
    required this.topic,
    required this.prompt,
    this.extraBlocks,
    required this.options,
    this.optionDiagrams,
    required this.answer,
    required this.explanation,
  });

  final String id;
  final String signature;
  final String unitId;
  final String unitTitle;
  final SubjectDiscipline discipline;
  final SubjectTier tier;
  final String topic;
  final String prompt;
  final List<StimulusBlock>? extraBlocks;
  final List<String> options;
  final List<SubjectDiagramSpec>? optionDiagrams;
  final String answer;
  final String explanation;

  SubjectQuestion copyWith({String? id, String? unitId}) => SubjectQuestion(
        id: id ?? this.id,
        signature: signature,
        unitId: unitId ?? this.unitId,
        unitTitle: unitTitle,
        discipline: discipline,
        tier: tier,
        topic: topic,
        prompt: prompt,
        extraBlocks: extraBlocks,
        options: options,
        optionDiagrams: optionDiagrams,
        answer: answer,
        explanation: explanation,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'signature': signature,
        'unitId': unitId,
        'unitTitle': unitTitle,
        'discipline': discipline.id,
        'tier': tier.name,
        'topic': topic,
        'prompt': prompt,
        if (extraBlocks != null)
          'extraBlocks': extraBlocks!.map((b) => b.toJson()).toList(),
        'options': options,
        if (optionDiagrams != null)
          'optionDiagrams': optionDiagrams!.map((d) => d.toJson()).toList(),
        'answer': answer,
        'explanation': explanation,
      };

  factory SubjectQuestion.fromJson(Map<String, dynamic> json) =>
      SubjectQuestion(
        id: json['id'] as String,
        signature: json['signature'] as String,
        unitId: json['unitId'] as String,
        unitTitle: json['unitTitle'] as String,
        discipline: SubjectDisciplineX.fromString(json['discipline'] as String?),
        tier: json['tier'] == 'advanced'
            ? SubjectTier.advanced
            : SubjectTier.basic,
        topic: json['topic'] as String,
        prompt: json['prompt'] as String,
        extraBlocks: json['extraBlocks'] == null
            ? null
            : (json['extraBlocks'] as List)
                .map((b) => StimulusBlock.fromJson(b as Map<String, dynamic>))
                .toList(),
        options: List<String>.from(json['options'] as List),
        optionDiagrams: json['optionDiagrams'] == null
            ? null
            : (json['optionDiagrams'] as List)
                .map((d) =>
                    SubjectDiagramSpec.fromJson(d as Map<String, dynamic>))
                .toList(),
        answer: json['answer'] as String,
        explanation: json['explanation'] as String,
      );
}

class AnsweredSubjectQuestion {
  const AnsweredSubjectQuestion({
    required this.questionIndex,
    required this.question,
    required this.selectedAnswer,
    required this.isCorrect,
    required this.answeredAt,
  });

  final int questionIndex;
  final SubjectQuestion question;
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

  factory AnsweredSubjectQuestion.fromJson(Map<String, dynamic> json) =>
      AnsweredSubjectQuestion(
        questionIndex: json['questionIndex'] as int,
        question:
            SubjectQuestion.fromJson(json['question'] as Map<String, dynamic>),
        selectedAnswer: json['selectedAnswer'] as String,
        isCorrect: json['isCorrect'] as bool,
        answeredAt: json['answeredAt'] as int,
      );
}

class SubjectSessionState {
  const SubjectSessionState({
    required this.id,
    required this.tier,
    required this.discipline,
    required this.startedAt,
    required this.completedAt,
    required this.units,
    required this.questions,
    required this.currentIndex,
    required this.answers,
  });

  final String id;
  final SubjectTierFilter tier;
  final SubjectDisciplineFilter discipline;
  final int startedAt;
  final int? completedAt;
  final List<SubjectTaskUnit> units;
  final List<SubjectQuestion> questions;
  final int currentIndex;
  final List<AnsweredSubjectQuestion> answers;

  SubjectSessionState copyWith({
    int? completedAt,
    int? currentIndex,
    List<AnsweredSubjectQuestion>? answers,
  }) =>
      SubjectSessionState(
        id: id,
        tier: tier,
        discipline: discipline,
        startedAt: startedAt,
        completedAt: completedAt ?? this.completedAt,
        units: units,
        questions: questions,
        currentIndex: currentIndex ?? this.currentIndex,
        answers: answers ?? this.answers,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tier': tier.id,
        'discipline': discipline.id,
        'startedAt': startedAt,
        'completedAt': completedAt,
        'units': units.map((u) => u.toJson()).toList(),
        'questions': questions.map((q) => q.toJson()).toList(),
        'currentIndex': currentIndex,
        'answers': answers.map((a) => a.toJson()).toList(),
      };

  factory SubjectSessionState.fromJson(Map<String, dynamic> json) =>
      SubjectSessionState(
        id: json['id'] as String,
        tier: SubjectTierFilterX.fromString(json['tier'] as String?),
        discipline:
            SubjectDisciplineFilterX.fromString(json['discipline'] as String?),
        startedAt: json['startedAt'] as int,
        completedAt: json['completedAt'] as int?,
        units: (json['units'] as List)
            .map((e) => SubjectTaskUnit.fromJson(e as Map<String, dynamic>))
            .toList(),
        questions: (json['questions'] as List)
            .map((e) => SubjectQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
        currentIndex: json['currentIndex'] as int? ?? 0,
        answers: (json['answers'] as List)
            .map((e) =>
                AnsweredSubjectQuestion.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class CompletedSubjectSessionSummary {
  const CompletedSubjectSessionSummary({
    required this.id,
    required this.tier,
    required this.discipline,
    required this.completedAt,
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.accuracy,
  });

  final String id;
  final SubjectTierFilter tier;
  final SubjectDisciplineFilter discipline;
  final int completedAt;
  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int accuracy;

  Map<String, dynamic> toJson() => {
        'id': id,
        'tier': tier.id,
        'discipline': discipline.id,
        'completedAt': completedAt,
        'totalQuestions': totalQuestions,
        'correctCount': correctCount,
        'incorrectCount': incorrectCount,
        'accuracy': accuracy,
      };

  factory CompletedSubjectSessionSummary.fromJson(Map<String, dynamic> json) =>
      CompletedSubjectSessionSummary(
        id: json['id'] as String,
        tier: SubjectTierFilterX.fromString(json['tier'] as String?),
        discipline:
            SubjectDisciplineFilterX.fromString(json['discipline'] as String?),
        completedAt: json['completedAt'] as int,
        totalQuestions: json['totalQuestions'] as int,
        correctCount: json['correctCount'] as int,
        incorrectCount: json['incorrectCount'] as int,
        accuracy: json['accuracy'] as int,
      );
}

class SubjectUnitBundle {
  const SubjectUnitBundle({required this.unit, required this.questions});
  final SubjectTaskUnit unit;
  final List<SubjectQuestion> questions;
}
