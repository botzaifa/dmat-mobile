import 'package:material_ui/material_ui.dart';

import '../../../engines/exam/exam_generator.dart';
import '../../../engines/exam/exam_grading.dart';
import '../../../engines/exam/exam_types.dart';
import '../../../engines/subject_module/subject_module_generator.dart';
import '../../../engines/subject_module/subject_module_types.dart';
import '../../../models/platform_module.dart';
import '../../../services/storage_service.dart';
import '../../../theme/app_colors.dart';
import '../../widgets/exam_history_panel_widget.dart';
import '../../widgets/practice_shared_widgets.dart';
import '../../widgets/stimulus_renderer_widget.dart';
import '../../widgets/subject_diagram_widget.dart';
import '../../widgets/timed_mode_controls_widget.dart';
import '../exam_results_screen.dart';
import '../exam_runner_screen.dart';

class SubjectModuleScreen extends StatefulWidget {
  const SubjectModuleScreen({
    super.key,
    required this.storage,
    required this.onOpenFeedback,
  });

  final StorageService storage;
  final VoidCallback onOpenFeedback;

  @override
  State<SubjectModuleScreen> createState() => _SubjectModuleScreenState();
}

class _SubjectModuleScreenState extends State<SubjectModuleScreen> {
  String _phase = 'setup';
  SubjectTierFilter _selectedTier = SubjectTierFilter.mixed;
  SubjectDisciplineFilter _selectedDiscipline = SubjectDisciplineFilter.all;
  SubjectSessionState? _session;
  String? _selectedOption;
  PracticeModeChoice _practiceMode = PracticeModeChoice.untimed;
  int _timedMinutes = 45;
  CompletedExamResult? _timedResult;
  bool _stimulusOpen = true;
  int _reviewIdx = 0;

  static const _tierOptions = [
    (
      id: SubjectTierFilter.mixed,
      title: 'Combined (Basic & Advanced)',
      tag: 'Recommended',
      desc:
          'Mixes interdisciplinary Basic Tasks with deeper major-specific Advanced Tasks, matching the full Subject Module.',
    ),
    (
      id: SubjectTierFilter.basic,
      title: 'Basic Tasks',
      tag: 'All 5 STEM fields',
      desc:
          'Foundational scientific reasoning across Chemistry, Physics, Computer Science, Electrical, and Mechanical Engineering.',
    ),
    (
      id: SubjectTierFilter.advanced,
      title: 'Advanced Tasks',
      tag: 'Major-specific',
      desc:
          'Deeper engineering, thermodynamics, control systems, quantum mechanics, matrices, spectroscopy, and acid-base equilibria.',
    ),
  ];

  void _startTimedSession(
    SubjectTierFilter tier,
    SubjectDisciplineFilter discipline,
  ) {
    final diff = tier == SubjectTierFilter.basic
        ? StudyDifficulty.easy
        : tier == SubjectTierFilter.advanced
            ? StudyDifficulty.hard
            : StudyDifficulty.medium;
    final timed = createTimedModuleSession(
      moduleId: ExamModuleId.subjectModule,
      difficulty: diff,
      durationMinutes: _timedMinutes,
      questionCount: defaultSubjectPracticeCount,
      subjectTier: tier,
      subjectDiscipline: discipline,
      callbacks: widget.storage.seenCallbacks,
    );
    setState(() => _timedResult = null);
    widget.storage.saveActiveTimedSession(ExamModuleId.subjectModule, timed);
  }

  void _startNewSession(
    SubjectTierFilter tier,
    SubjectDisciplineFilter discipline,
  ) {
    final seen = widget.storage.getSeenSubjectSignatures();
    final data = generateSubjectSessionData(
      tier: tier,
      discipline: discipline,
      targetQuestionCount: defaultSubjectPracticeCount,
      seenSignatures: seen,
    );
    widget.storage.recordSeenSubjectSignatures(
      data.questions.map((q) => q.signature).toList(),
    );
    final session = SubjectSessionState(
      id: 'sm-${DateTime.now().millisecondsSinceEpoch}',
      tier: tier,
      discipline: discipline,
      startedAt: DateTime.now().millisecondsSinceEpoch,
      completedAt: null,
      units: data.units,
      questions: data.questions,
      currentIndex: 0,
      answers: const [],
    );
    widget.storage.saveActiveSubjectSession(session);
    setState(() {
      _session = session;
      _selectedTier = tier;
      _selectedDiscipline = discipline;
      _selectedOption = null;
      _stimulusOpen = true;
      _phase = 'active';
    });
  }

  void _resumeSession(SubjectSessionState saved) {
    final resumeIdx = saved.answers.length < saved.questions.length
        ? saved.answers.length
        : saved.questions.length - 1;
    setState(() {
      _session = saved.copyWith(currentIndex: resumeIdx);
      _selectedTier = saved.tier;
      _selectedDiscipline = saved.discipline;
      _selectedOption = null;
      _stimulusOpen = true;
      _phase = 'active';
    });
  }

  void _confirmAnswer() {
    final session = _session;
    if (session == null || _selectedOption == null) return;
    final q = session.questions[session.currentIndex];
    final record = AnsweredSubjectQuestion(
      questionIndex: session.currentIndex,
      question: q,
      selectedAnswer: _selectedOption!,
      isCorrect: _selectedOption == q.answer,
      answeredAt: DateTime.now().millisecondsSinceEpoch,
    );
    final updated = session.copyWith(answers: [...session.answers, record]);
    widget.storage.saveActiveSubjectSession(updated);
    setState(() => _session = updated);
  }

  void _nextQuestion() {
    final session = _session;
    if (session == null) return;
    final nextIdx = session.currentIndex + 1;
    if (nextIdx >= session.questions.length) {
      final correctCount = session.answers.where((a) => a.isCorrect).length;
      final total = session.answers.length;
      final summary = CompletedSubjectSessionSummary(
        id: session.id,
        tier: session.tier,
        discipline: session.discipline,
        completedAt: DateTime.now().millisecondsSinceEpoch,
        totalQuestions: total,
        correctCount: correctCount,
        incorrectCount: total - correctCount,
        accuracy: total > 0 ? ((correctCount / total) * 100).round() : 0,
      );
      widget.storage.saveCompletedSubjectSession(summary);
      widget.storage.saveActiveSubjectSession(null);
      final firstWrong = session.answers.indexWhere((a) => !a.isCorrect);
      setState(() {
        _session = session.copyWith(
          completedAt: DateTime.now().millisecondsSinceEpoch,
        );
        _reviewIdx = firstWrong != -1 ? firstWrong : 0;
        _phase = 'results';
      });
      return;
    }

    final updated = session.copyWith(currentIndex: nextIdx);
    widget.storage.saveActiveSubjectSession(updated);
    setState(() {
      _session = updated;
      _selectedOption = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Subject Module',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.storage,
          builder: (context, _) {
            if (_timedResult != null) {
              return ExamResultsScreen(
                result: _timedResult!,
                onRetry: () =>
                    _startTimedSession(_selectedTier, _selectedDiscipline),
                retryLabel: 'Attempt Another Timed Subject Set',
                secondaryLabel: 'Back to Practice Setup',
                onSecondary: () => setState(() => _timedResult = null),
                onHome: () => Navigator.of(context).pop(),
              );
            }

            final activeTimed = widget.storage
                .getActiveTimedSession(ExamModuleId.subjectModule);
            if (activeTimed != null) {
              return ExamRunnerScreen(
                key: ValueKey(activeTimed.id),
                initialSession: activeTimed,
                onPersistSession: (updated) => widget.storage
                    .saveActiveTimedSession(ExamModuleId.subjectModule, updated),
                onComplete: (result) {
                  widget.storage.saveExamHistorySummary(toHistorySummary(result));
                  widget.storage
                      .saveActiveTimedSession(ExamModuleId.subjectModule, null);
                  setState(() => _timedResult = result);
                },
              );
            }

            if (_phase == 'results' && _session != null) {
              return _buildResultsView(_session!);
            }

            if (_phase == 'active' && _session != null) {
              return _buildActiveView(_session!);
            }

            return _buildSetupView();
          },
        ),
      ),
    );
  }

  Widget _buildSetupView() {
    final savedActive = widget.storage.getActiveSubjectSession();
    final seenCount = widget.storage.getSeenSubjectSignatures().length;
    final history = widget.storage.getSubjectHistory();
    final timedHistory = widget.storage
        .getExamHistory()
        .where(
          (h) =>
              h.mode == ExamMode.timedModule &&
              h.moduleId == ExamModuleId.subjectModule,
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const Text(
          'Subject Module Practice',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Solve scientific passages, formulas, tables, code traces, and technical diagrams across 5 STEM disciplines with options a to d.',
          style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.muted),
        ),
        if (seenCount > 0) ...[
          const SizedBox(height: 6),
          Text(
            '$seenCount unique items completed locally',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
        ],
        if (savedActive != null) ...[
          const SizedBox(height: 16),
          ResumeSessionBanner(
            subtitle:
                'Unfinished ${savedActive.tier.label} · ${savedActive.discipline.label} · Question ${savedActive.answers.length + 1 > savedActive.questions.length ? savedActive.questions.length : savedActive.answers.length + 1} of ${savedActive.questions.length}',
            onResume: () => _resumeSession(savedActive),
            onDiscard: () => widget.storage.saveActiveSubjectSession(null),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Configure Subject Set',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      '~$defaultSubjectPracticeCount Q / Set',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Task Level',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 8),
              ..._tierOptions.map(
                (opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SelectableOptionCard(
                    selected: _selectedTier == opt.id,
                    title: opt.title,
                    tag: opt.tag,
                    description: opt.desc,
                    onTap: () => setState(() => _selectedTier = opt.id),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              const Text(
                'Discipline Focus',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: SubjectDisciplineFilter.values.map((disc) {
                  final selected = _selectedDiscipline == disc;
                  return InkWell(
                    onTap: () => setState(() => _selectedDiscipline = disc),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.accentSoft.withValues(alpha: 0.65)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected ? AppColors.accent : AppColors.border,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? AppColors.accent
                                  : AppColors.borderStrong,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            disc.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: AppColors.foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              TimedModeControlsWidget(
                mode: _practiceMode,
                onModeChange: (m) => setState(() => _practiceMode = m),
                durationMinutes: _timedMinutes,
                onDurationChange: (d) => setState(() => _timedMinutes = d),
                presets: const [20, 30, 45, 60, 90],
                durationNote:
                    'Choose a custom time limit for this Subject Module drill, or pick 90 min to match the official Subject Module exam duration.',
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _practiceMode == PracticeModeChoice.timed
                    ? _startTimedSession(_selectedTier, _selectedDiscipline)
                    : _startNewSession(_selectedTier, _selectedDiscipline),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _practiceMode == PracticeModeChoice.timed
                      ? 'Start $_timedMinutes-Min Timed Set ->'
                      : 'Start Subject Practice ->',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 16),
          PracticeHistoryCard(
            title: 'Recent Untimed Practice History',
            items: history
                .map(
                  (h) => PracticeHistoryItem(
                    id: h.id,
                    label: '${h.tier.label} · ${h.discipline.label}',
                    score: '${h.correctCount}/${h.totalQuestions}',
                    accuracy: h.accuracy,
                    completedAt: h.completedAt,
                  ),
                )
                .toList(),
            onClear: () => widget.storage.clearSubjectLocalData(),
          ),
        ],
        const SizedBox(height: 16),
        ExamHistoryPanelWidget(
          history: timedHistory,
          title: 'Recent Timed Subject Module Attempts',
          emptyMessage:
              'Switch Practice Mode to Timed Practice above to log timed Subject Module runs.',
          onClearHistory: () => widget.storage.clearExamHistory(),
        ),
        const SizedBox(height: 16),
        AboutModuleFooterCard(
          title: 'About the dMAT Subject Module',
          description:
              'Taken after the Core Module and a 30-minute break, the Subject Module allocates 90 minutes to Basic Tasks spanning all 5 STEM fields and Advanced Tasks tailored to your target degree.',
          onOpenFeedback: () {
            Navigator.of(context).pop();
            widget.onOpenFeedback();
          },
        ),
      ],
    );
  }

  Widget _buildActiveView(SubjectSessionState session) {
    final q = session.questions[session.currentIndex];
    final unit = session.units.firstWhere(
      (u) => u.id == q.unitId,
      orElse: () => session.units.first,
    );
    final answerRecord = session.answers
        .where((a) => a.questionIndex == session.currentIndex)
        .firstOrNull;
    final isConfirmed = answerRecord != null;
    final correctCount = session.answers.where((a) => a.isCorrect).length;
    final isLast = session.currentIndex == session.questions.length - 1;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        PracticeSessionTopBar(
          badgeLabel: q.discipline.label,
          questionNumber: session.currentIndex + 1,
          totalQuestions: session.questions.length,
          correctCount: correctCount,
          attemptedCount: session.answers.length,
          onPauseAndExit: () => setState(() {
            _phase = 'setup';
            _selectedOption = null;
          }),
        ),
        const SizedBox(height: 14),
        // Stimulus Card
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                onTap: () => setState(() => _stimulusOpen = !_stimulusOpen),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${q.tier == SubjectTier.basic ? 'Basic Task' : 'Advanced Task'} · ${unit.topic}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              unit.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.foreground,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        _stimulusOpen ? 'Hide' : 'Show',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                      Icon(
                        _stimulusOpen
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: AppColors.accent,
                      ),
                    ],
                  ),
                ),
              ),
              if (_stimulusOpen) ...[
                const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: StimulusRendererWidget(blocks: unit.stimulus),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Question & a-d Options Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${session.currentIndex + 1}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                  const Text(
                    'Select one option (a-d)',
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                q.prompt,
                style: const TextStyle(
                  fontSize: 14.5,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              if (q.extraBlocks != null && q.extraBlocks!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: StimulusRendererWidget(
                    blocks: q.extraBlocks!,
                    compact: true,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ...List.generate(subjectOptionLabels.length, (idx) {
                final label = subjectOptionLabels[idx];
                final optText = q.options[idx];
                final optDiagram =
                    q.optionDiagrams != null ? q.optionDiagrams![idx] : null;
                final selected = isConfirmed
                    ? answerRecord.selectedAnswer == label
                    : _selectedOption == label;
                final isCorrectOpt = q.answer == label;

                Color border = AppColors.borderStrong;
                Color bg = AppColors.background;
                Color badgeBg = AppColors.surface;
                Color badgeFg = AppColors.foreground;
                Color badgeBorder = AppColors.borderStrong;
                double opacity = 1.0;

                if (!isConfirmed) {
                  if (selected) {
                    border = AppColors.accent;
                    bg = AppColors.accentSoft.withValues(alpha: 0.75);
                    badgeBg = AppColors.accent;
                    badgeFg = Colors.white;
                    badgeBorder = AppColors.accent;
                  }
                } else {
                  if (isCorrectOpt) {
                    border = AppColors.success;
                    bg = AppColors.successSoft;
                    badgeBg = AppColors.success;
                    badgeFg = Colors.white;
                    badgeBorder = AppColors.success;
                  } else if (selected && !answerRecord.isCorrect) {
                    border = AppColors.danger;
                    bg = AppColors.dangerSoft;
                    badgeBg = AppColors.danger;
                    badgeFg = Colors.white;
                    badgeBorder = AppColors.danger;
                  } else {
                    border = AppColors.border;
                    bg = AppColors.surfaceMuted.withValues(alpha: 0.5);
                    badgeFg = AppColors.muted;
                    opacity = 0.65;
                  }
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Opacity(
                    opacity: opacity,
                    child: InkWell(
                      onTap: isConfirmed
                          ? null
                          : () => setState(() => _selectedOption = label),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: border,
                            width: selected || (isConfirmed && isCorrectOpt)
                                ? 1.6
                                : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: badgeBg,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: badgeBorder),
                                  ),
                                  child: Text(
                                    '$label)',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: badgeFg,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      optText,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        height: 1.4,
                                        color: AppColors.foreground,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (optDiagram != null) ...[
                              const SizedBox(height: 10),
                              SubjectDiagramWidget(
                                spec: optDiagram,
                                compact: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              if (!isConfirmed)
                FilledButton(
                  onPressed: _selectedOption != null ? _confirmAnswer : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    disabledBackgroundColor: AppColors.surfaceMuted,
                    disabledForegroundColor: AppColors.muted,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _selectedOption != null
                        ? 'Confirm Option $_selectedOption)'
                        : 'Select option a-d to confirm',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                UntimedFeedbackCard(
                  isCorrect: answerRecord.isCorrect,
                  headline: answerRecord.isCorrect
                      ? 'Correct: Option ${q.answer}) is right.'
                      : 'Incorrect: Option ${q.answer}) is correct (selected ${answerRecord.selectedAnswer})).',
                  details: Text(
                    q.explanation,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.foreground,
                    ),
                  ),
                  isLastQuestion: isLast,
                  onNext: _nextQuestion,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResultsView(SubjectSessionState session) {
    final answers = session.answers;
    final total = answers.length;
    final correctCount = answers.where((a) => a.isCorrect).length;
    final incorrectCount = total - correctCount;
    final accuracy = total > 0 ? ((correctCount / total) * 100).round() : 0;
    final reviewed = _reviewIdx < answers.length ? answers[_reviewIdx] : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Subject Module Results',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${session.tier.label} · ${session.discipline.label} · $total Questions',
                style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _resStat('Correct', '$correctCount', AppColors.success),
                  const SizedBox(width: 8),
                  _resStat('Incorrect', '$incorrectCount', AppColors.danger),
                  const SizedBox(width: 8),
                  _resStat('Accuracy', '$accuracy%', AppColors.accent),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton(
                    onPressed: () =>
                        _startNewSession(session.tier, session.discipline),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Start Another Subject Set ->'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => _phase = 'setup'),
                    child: const Text('Change Settings'),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (reviewed != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Question Review',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: answers.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 1.3,
                  ),
                  itemBuilder: (_, idx) {
                    final item = answers[idx];
                    final sel = idx == _reviewIdx;
                    return InkWell(
                      onTap: () => setState(() => _reviewIdx = idx),
                      borderRadius: BorderRadius.circular(7),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: item.isCorrect
                              ? (sel ? AppColors.success : AppColors.successSoft)
                              : (sel ? AppColors.danger : AppColors.dangerSoft),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: item.isCorrect
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                        ),
                        child: Text(
                          '${idx + 1}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: sel
                                ? Colors.white
                                : (item.isCorrect
                                    ? AppColors.success
                                    : AppColors.danger),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 12),
                Text(
                  'Question ${_reviewIdx + 1}: ${reviewed.isCorrect ? 'Correct' : 'Incorrect'} · Answer ${reviewed.question.answer})',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color:
                        reviewed.isCorrect ? AppColors.success : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  reviewed.question.prompt,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 10),
                ...List.generate(4, (i) {
                  final lbl = subjectOptionLabels[i];
                  final isAns = reviewed.question.answer == lbl;
                  final isChosen = reviewed.selectedAnswer == lbl;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isAns
                          ? AppColors.successSoft
                          : isChosen
                              ? AppColors.dangerSoft
                              : AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isAns
                            ? AppColors.success
                            : isChosen
                                ? AppColors.danger
                                : AppColors.border,
                      ),
                    ),
                    child: Text(
                      '$lbl) ${reviewed.question.options[i]}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.foreground,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    reviewed.question.explanation,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _resStat(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
