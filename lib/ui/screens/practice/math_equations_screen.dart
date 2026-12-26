import 'package:material_ui/material_ui.dart';

import '../../../engines/exam/exam_generator.dart';
import '../../../engines/exam/exam_grading.dart';
import '../../../engines/exam/exam_timer.dart';
import '../../../engines/exam/exam_types.dart';
import '../../../engines/math_equations/math_equations_generator.dart';
import '../../../engines/math_equations/math_equations_types.dart';
import '../../../models/platform_module.dart';
import '../../../services/storage_service.dart';
import '../../../theme/app_colors.dart';
import '../../widgets/equation_display_widget.dart';
import '../../widgets/exam_history_panel_widget.dart';
import '../../widgets/practice_shared_widgets.dart';
import '../../widgets/timed_mode_controls_widget.dart';
import '../exam_results_screen.dart';
import '../exam_runner_screen.dart';

class MathEquationsScreen extends StatefulWidget {
  const MathEquationsScreen({
    super.key,
    required this.storage,
    required this.onOpenFeedback,
  });

  final StorageService storage;
  final VoidCallback onOpenFeedback;

  @override
  State<MathEquationsScreen> createState() => _MathEquationsScreenState();
}

class _MathEquationsScreenState extends State<MathEquationsScreen> {
  String _phase = 'setup';
  StudyDifficulty _selectedDifficulty = StudyDifficulty.medium;
  MathSessionState? _session;
  String? _selectedOption;
  PracticeModeChoice _practiceMode = PracticeModeChoice.untimed;
  int _timedMinutes = defaultTimedPracticeMinutes;
  CompletedExamResult? _timedResult;
  int _reviewIdx = 0;

  @override
  void initState() {
    super.initState();
    _timedMinutes = widget.storage.defaultTimedMinutes;
  }

  static const _diffOptions = [
    (
      id: StudyDifficulty.easy,
      title: 'Easy',
      tag: '2 variables (A, B)',
      desc:
          'Two-equation systems with repeated addition, multiplication, integer division, and two-step substitution in 1-20.',
    ),
    (
      id: StudyDifficulty.medium,
      title: 'Medium',
      tag: '3 variables (A-C)',
      desc:
          'Three-equation systems combining ratios, division chains, products, and multi-term sums for A, B, and C (1-20).',
    ),
    (
      id: StudyDifficulty.hard,
      title: 'Hard',
      tag: '4 variables (A-D)',
      desc:
          'Four-equation substitution systems requiring chained elimination across A, B, C, and D (1-20).',
    ),
  ];

  void _startTimedSession(StudyDifficulty difficulty) {
    final timed = createTimedModuleSession(
      moduleId: ExamModuleId.mathematicalEquations,
      difficulty: difficulty,
      durationMinutes: _timedMinutes,
      questionCount: mathQuestionsPerSession,
      callbacks: widget.storage.seenCallbacks,
    );
    setState(() => _timedResult = null);
    widget.storage
        .saveActiveTimedSession(ExamModuleId.mathematicalEquations, timed);
  }

  void _startNewSession(StudyDifficulty difficulty) {
    final seen = widget.storage.getSeenMathSignatures();
    final questions = generateMathSessionQuestions(
      difficulty,
      seenSignatures: seen,
      count: mathQuestionsPerSession,
    );
    widget.storage.recordSeenMathSignatures(
      questions.map((q) => q.signature).toList(),
    );
    final session = MathSessionState(
      id: 'me-${DateTime.now().millisecondsSinceEpoch}',
      difficulty: difficulty,
      startedAt: DateTime.now().millisecondsSinceEpoch,
      completedAt: null,
      questions: questions,
      currentIndex: 0,
      answers: const [],
    );
    widget.storage.saveActiveMathSession(session);
    setState(() {
      _session = session;
      _selectedDifficulty = difficulty;
      _selectedOption = null;
      _phase = 'active';
    });
  }

  void _resumeSession(MathSessionState saved) {
    final resumeIdx = saved.answers.length < saved.questions.length
        ? saved.answers.length
        : saved.questions.length - 1;
    setState(() {
      _session = saved.copyWith(currentIndex: resumeIdx);
      _selectedDifficulty = saved.difficulty;
      _selectedOption = null;
      _phase = 'active';
    });
  }

  void _confirmAnswer() {
    final session = _session;
    if (session == null || _selectedOption == null) return;
    final q = session.questions[session.currentIndex];
    final record = AnsweredMathQuestion(
      questionIndex: session.currentIndex,
      question: q,
      selectedAnswer: _selectedOption!,
      isCorrect: _selectedOption == q.answer,
      answeredAt: DateTime.now().millisecondsSinceEpoch,
    );
    final updated = session.copyWith(answers: [...session.answers, record]);
    widget.storage.saveActiveMathSession(updated);
    setState(() => _session = updated);
  }

  void _nextQuestion() {
    final session = _session;
    if (session == null) return;
    final nextIdx = session.currentIndex + 1;
    if (nextIdx >= session.questions.length) {
      final correctCount = session.answers.where((a) => a.isCorrect).length;
      final total = session.answers.length;
      final summary = CompletedMathSessionSummary(
        id: session.id,
        difficulty: session.difficulty,
        completedAt: DateTime.now().millisecondsSinceEpoch,
        totalQuestions: total,
        correctCount: correctCount,
        incorrectCount: total - correctCount,
        accuracy: total > 0 ? ((correctCount / total) * 100).round() : 0,
      );
      widget.storage.saveCompletedMathSession(summary);
      widget.storage.saveActiveMathSession(null);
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
    widget.storage.saveActiveMathSession(updated);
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
          'Mathematical Equations',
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
                onRetry: () => _startTimedSession(_selectedDifficulty),
                retryLabel:
                    'Attempt Another Timed ${_selectedDifficulty.label} Set',
                secondaryLabel: 'Back to Practice Setup',
                onSecondary: () => setState(() => _timedResult = null),
                onHome: () => Navigator.of(context).pop(),
              );
            }

            final activeTimed = widget.storage
                .getActiveTimedSession(ExamModuleId.mathematicalEquations);
            if (activeTimed != null) {
              return ExamRunnerScreen(
                key: ValueKey(activeTimed.id),
                initialSession: activeTimed,
                onPersistSession: (updated) => widget.storage
                    .saveActiveTimedSession(
                        ExamModuleId.mathematicalEquations, updated),
                onComplete: (result) {
                  widget.storage.saveExamHistorySummary(toHistorySummary(result));
                  widget.storage.saveActiveTimedSession(
                      ExamModuleId.mathematicalEquations, null);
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
    final savedActive = widget.storage.getActiveMathSession();
    final seenCount = widget.storage.getSeenMathSignatures().length;
    final history = widget.storage.getMathHistory();
    final timedHistory = widget.storage
        .getExamHistory()
        .where(
          (h) =>
              h.mode == ExamMode.timedModule &&
              h.moduleId == ExamModuleId.mathematicalEquations,
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const Text(
          'Mathematical Equations Practice',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Solve systems of equations with integer unknowns A-D (1-20) using substitution and elimination. Every system is verified for uniqueness.',
          style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.muted),
        ),
        if (seenCount > 0) ...[
          const SizedBox(height: 6),
          Text(
            '$seenCount unique equations solved locally',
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
                'Unfinished ${savedActive.difficulty.label} session · Question ${savedActive.answers.length + 1 > savedActive.questions.length ? savedActive.questions.length : savedActive.answers.length + 1} of ${savedActive.questions.length}',
            onResume: () => _resumeSession(savedActive),
            onDiscard: () => widget.storage.saveActiveMathSession(null),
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
                    'Select Difficulty',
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
                      '20 Questions / Set',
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
              const SizedBox(height: 12),
              ..._diffOptions.map(
                (opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SelectableOptionCard(
                    selected: _selectedDifficulty == opt.id,
                    title: opt.title,
                    tag: opt.tag,
                    description: opt.desc,
                    onTap: () => setState(() => _selectedDifficulty = opt.id),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              TimedModeControlsWidget(
                mode: _practiceMode,
                onModeChange: (m) => setState(() => _practiceMode = m),
                durationMinutes: _timedMinutes,
                onDurationChange: (d) => setState(() => _timedMinutes = d),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => _practiceMode == PracticeModeChoice.timed
                    ? _startTimedSession(_selectedDifficulty)
                    : _startNewSession(_selectedDifficulty),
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
                      ? 'Start Timed ${_selectedDifficulty.label} Session ->'
                      : 'Start ${_selectedDifficulty.label} Session ->',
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
            title: 'Recent Practice Sets',
            items: history
                .map(
                  (h) => PracticeHistoryItem(
                    id: h.id,
                    label: h.difficulty.label,
                    score: '${h.correctCount}/${h.totalQuestions}',
                    accuracy: h.accuracy,
                    completedAt: h.completedAt,
                  ),
                )
                .toList(),
            onClear: () => widget.storage.clearMathLocalData(),
          ),
        ],
        if (timedHistory.isNotEmpty) ...[
          const SizedBox(height: 16),
          ExamHistoryPanelWidget(
            history: timedHistory,
            title: 'Timed Practice History',
            subtitle:
                'Completed timed Mathematical Equations drills stored locally.',
            onClearHistory: () => widget.storage.clearExamHistory(),
          ),
        ],
        const SizedBox(height: 16),
        AboutModuleFooterCard(
          title: 'About dMAT Mathematical Equations',
          description:
              'Mathematical Equations test quantitative deduction using systems of equations with unknown uppercase letters (A-D) representing whole numbers from 1 to 20.',
          onOpenFeedback: () {
            Navigator.of(context).pop();
            widget.onOpenFeedback();
          },
        ),
      ],
    );
  }

  Widget _buildActiveView(MathSessionState session) {
    final q = session.questions[session.currentIndex];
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
          badgeLabel: session.difficulty.label,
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
                  const Expanded(
                    child: Text(
                      'Determine the unknown integer value (1-20) from the equations.',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ),
                  Text(
                    '${q.variables.length} vars · ${q.equations.length} eqs',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              EquationDisplayWidget(
                equations: q.formattedEquations,
                target: q.formattedTarget,
                domainNote: q.domainNote,
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.92,
                children: List.generate(mathOptionLabels.length, (idx) {
                  final label = mathOptionLabels[idx];
                  final val = q.options[idx];
                  final selected = isConfirmed
                      ? answerRecord.selectedAnswer == label
                      : _selectedOption == label;
                  final isCorrectOpt = q.answer == label;

                  Color border = AppColors.borderStrong;
                  Color bg = AppColors.surface;
                  Color fg = AppColors.foreground;
                  Color badgeBg = AppColors.surfaceMuted;
                  Color badgeFg = AppColors.muted;
                  double opacity = 1.0;

                  if (!isConfirmed) {
                    if (selected) {
                      border = AppColors.accent;
                      bg = AppColors.accentSoft.withValues(alpha: 0.45);
                      fg = AppColors.accent;
                      badgeBg = AppColors.accent;
                      badgeFg = Colors.white;
                    }
                  } else {
                    if (isCorrectOpt) {
                      border = AppColors.success;
                      bg = AppColors.successSoft;
                      fg = AppColors.success;
                      badgeBg = AppColors.success;
                      badgeFg = Colors.white;
                    } else if (selected && !answerRecord.isCorrect) {
                      border = AppColors.danger;
                      bg = AppColors.dangerSoft;
                      fg = AppColors.danger;
                      badgeBg = AppColors.danger;
                      badgeFg = Colors.white;
                    } else {
                      border = AppColors.border;
                      bg = AppColors.surfaceMuted.withValues(alpha: 0.5);
                      fg = AppColors.muted;
                      opacity = 0.6;
                    }
                  }

                  return Opacity(
                    opacity: opacity,
                    child: InkWell(
                      onTap: isConfirmed
                          ? null
                          : () => setState(() => _selectedOption = label),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: border,
                            width: selected || (isConfirmed && isCorrectOpt)
                                ? 1.8
                                : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 5,
                              left: 5,
                              child: Container(
                                width: 18,
                                height: 18,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: badgeBg,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: badgeFg,
                                  ),
                                ),
                              ),
                            ),
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 14),
                                child: Text(
                                  '$val',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: fg,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),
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
                        ? 'Confirm Answer (Option $_selectedOption)'
                        : 'Select an option (A-E) to confirm',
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
                      ? 'Correct: ${q.answer} (${q.correctValue}) solves the system.'
                      : 'Incorrect: ${q.answer} (${q.correctValue}) is correct (selected ${answerRecord.selectedAnswer}).',
                  details: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(
                      q.steps.length,
                      (idx) => Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${idx + 1}. ${q.steps[idx]}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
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

  Widget _buildResultsView(MathSessionState session) {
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
                'Mathematical Equations Results',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${session.difficulty.label} · $total Questions',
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
                    onPressed: () => _startNewSession(session.difficulty),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Attempt Another 20 Questions ->'),
                  ),
                  OutlinedButton(
                    onPressed: () => setState(() => _phase = 'setup'),
                    child: const Text('Change Difficulty'),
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
                  'Question ${_reviewIdx + 1}: ${reviewed.isCorrect ? 'Correct' : 'Incorrect'} · Answer ${reviewed.question.answer} (${reviewed.question.correctValue})',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color:
                        reviewed.isCorrect ? AppColors.success : AppColors.danger,
                  ),
                ),
                const SizedBox(height: 12),
                EquationDisplayWidget(
                  equations: reviewed.question.formattedEquations,
                  target: reviewed.question.formattedTarget,
                  domainNote: reviewed.question.domainNote,
                  compact: true,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(
                      reviewed.question.steps.length,
                      (i) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '${i + 1}. ${reviewed.question.steps[i]}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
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
