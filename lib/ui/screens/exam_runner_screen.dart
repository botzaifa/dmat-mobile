import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../../engines/exam/exam_grading.dart';
import '../../engines/exam/exam_timer.dart';
import '../../engines/exam/exam_types.dart';
import '../../engines/figure_sequences/figure_sequences_types.dart';
import '../../theme/app_colors.dart';
import 'exam_question_view.dart';

class ExamRunnerScreen extends StatefulWidget {
  const ExamRunnerScreen({
    super.key,
    required this.initialSession,
    required this.onPersistSession,
    required this.onComplete,
  });

  final ActiveExamSession initialSession;
  final ValueChanged<ActiveExamSession> onPersistSession;
  final ValueChanged<CompletedExamResult> onComplete;

  @override
  State<ExamRunnerScreen> createState() => _ExamRunnerScreenState();
}

class _ExamRunnerScreenState extends State<ExamRunnerScreen>
    with WidgetsBindingObserver {
  late ActiveExamSession _session;
  late int _remainingMs;
  Timer? _timer;
  bool _submitted = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _session = widget.initialSession;
    _remainingMs = getRemainingMs(_session.deadlineAt);
    _syncClock();
    _timer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _syncClock(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncClock();
    }
  }

  void _syncClock() {
    if (_submitted || !mounted) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final rem = getRemainingMs(_session.deadlineAt, now);
    if (rem != _remainingMs) {
      setState(() => _remainingMs = rem);
    }
    if (isSessionExpired(_session.deadlineAt, now)) {
      _finalizeSubmission(autoSubmitted: true);
    }
  }

  void _finalizeSubmission({required bool autoSubmitted}) {
    if (_submitted) return;
    _submitted = true;
    _timer?.cancel();
    final graded = gradeExamSession(
      _session,
      submittedAt: DateTime.now().millisecondsSinceEpoch,
      autoSubmitted: autoSubmitted,
    );
    widget.onComplete(graded);
  }

  bool _isItemAnswered(ExamQuestionItem q, String? rawAnswer) {
    if (rawAnswer == null) return false;
    return q.kind == ExamModuleId.figureSequences
        ? isCompleteFigurePair(rawAnswer)
        : true;
  }

  void _updateSession(ActiveExamSession next) {
    setState(() => _session = next);
    widget.onPersistSession(next);
  }

  void _jumpToQuestion(int idx) {
    if (idx < 0 || idx >= _session.questions.length) return;
    _updateSession(_session.copyWith(currentIndex: idx));
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _selectAnswer(String answer) {
    final q = _session.questions[_session.currentIndex];
    final nextAnswers = Map<String, String>.from(_session.answers);
    nextAnswers[q.id] = answer;
    _updateSession(_session.copyWith(answers: nextAnswers));
  }

  void _clearAnswer() {
    final q = _session.questions[_session.currentIndex];
    final nextAnswers = Map<String, String>.from(_session.answers);
    nextAnswers.remove(q.id);
    _updateSession(_session.copyWith(answers: nextAnswers));
  }

  void _toggleMark() {
    final q = _session.questions[_session.currentIndex];
    final exists = _session.markedIds.contains(q.id);
    final nextMarked = exists
        ? _session.markedIds.where((id) => id != q.id).toList()
        : [..._session.markedIds, q.id];
    _updateSession(_session.copyWith(markedIds: nextMarked));
  }

  Future<void> _openSubmitDialog() async {
    final total = _session.questions.length;
    final answered = _session.questions
        .where((q) => _isItemAnswered(q, _session.answers[q.id]))
        .length;
    final unanswered = total - answered;
    final marked = _session.markedIds.length;

    final title = _session.mode == ExamMode.coreMock
        ? 'Submit Core Module Examination?'
        : _session.mode == ExamMode.subjectMock
            ? 'Submit Subject Module Examination?'
            : _session.mode == ExamMode.fullExam
                ? 'Submit Examination Block?'
                : 'Submit Timed Practice Session?';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Once submitted, your answers will be graded and explanations will be unlocked.',
              style: TextStyle(fontSize: 13.5, color: AppColors.muted),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _dialogStat('Total Questions', '$total', AppColors.foreground),
                  const SizedBox(height: 6),
                  _dialogStat('Answered', '$answered', AppColors.accent),
                  const SizedBox(height: 6),
                  _dialogStat(
                    'Unanswered Remaining',
                    '$unanswered',
                    unanswered > 0 ? AppColors.danger : AppColors.success,
                  ),
                  const SizedBox(height: 6),
                  _dialogStat('Marked for Review', '$marked', AppColors.warning),
                ],
              ),
            ),
            if (unanswered > 0) ...[
              const SizedBox(height: 10),
              Text(
                'You still have $unanswered unanswered question${unanswered > 1 ? 's' : ''}.',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ],
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Continue'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent),
            child: const Text('Confirm & Submit'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _finalizeSubmission(autoSubmitted: false);
    }
  }

  Widget _dialogStat(String label, String val, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
        Text(
          val,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  void _openNavigatorSheet() {
    final total = _session.questions.length;
    final answeredCount = _session.questions
        .where((q) => _isItemAnswered(q, _session.answers[q.id]))
        .length;
    final unansweredCount = total - answeredCount;
    final markedSet = _session.markedIds.toSet();
    final isMultiSection = _session.sections.length > 1;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollCtrl) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Question Navigator',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),
                      Text(
                        '$answeredCount / $total answered',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _navCountBox('Answered', '$answeredCount', AppColors.accent),
                      const SizedBox(width: 8),
                      _navCountBox(
                        'Unanswered',
                        '$unansweredCount',
                        AppColors.foreground,
                      ),
                      const SizedBox(width: 8),
                      _navCountBox(
                        'Marked',
                        '${markedSet.length}',
                        AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      children: _session.sections.map((sec) {
                        final secQuestions = _session.questions.sublist(
                          sec.startIndex,
                          sec.startIndex + sec.count,
                        );
                        final secAnswered = secQuestions
                            .where(
                              (q) => _isItemAnswered(q, _session.answers[q.id]),
                            )
                            .length;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isMultiSection)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        sec.title,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.foreground,
                                        ),
                                      ),
                                      Text(
                                        '$secAnswered/${sec.count}',
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 11.5,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: secQuestions.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 6,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 1.25,
                                ),
                                itemBuilder: (_, i) {
                                  final q = secQuestions[i];
                                  final gIdx = q.globalIndex;
                                  final isCurrent = gIdx == _session.currentIndex;
                                  final isAnswered = _isItemAnswered(
                                    q,
                                    _session.answers[q.id],
                                  );
                                  final isMarked = markedSet.contains(q.id);

                                  Color bg = AppColors.surface;
                                  Color border = AppColors.border;
                                  Color fg = AppColors.muted;

                                  if (isMarked) {
                                    bg = AppColors.warningSoft;
                                    border = AppColors.warningBorder;
                                    fg = AppColors.warning;
                                  } else if (isAnswered) {
                                    bg = AppColors.accentSoft;
                                    border = AppColors.accentBorder;
                                    fg = AppColors.accent;
                                  }

                                  if (isCurrent) {
                                    border = AppColors.accent;
                                  }

                                  return InkWell(
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      _jumpToQuestion(gIdx);
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: border,
                                          width: isCurrent ? 2 : 1,
                                        ),
                                      ),
                                      child: Stack(
                                        children: [
                                          Center(
                                            child: Text(
                                              '${gIdx + 1}',
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 12.5,
                                                fontWeight: isCurrent
                                                    ? FontWeight.w800
                                                    : FontWeight.w600,
                                                color: fg,
                                              ),
                                            ),
                                          ),
                                          if (isMarked && isAnswered)
                                            Positioned(
                                              top: 3,
                                              right: 3,
                                              child: Container(
                                                width: 6,
                                                height: 6,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.accent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _navCountBox(String label, String val, Color valColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(
              val,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: valColor,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalQuestions = _session.questions.length;
    final currentQuestion = _session.questions[_session.currentIndex];
    final answeredCount = _session.questions
        .where((q) => _isItemAnswered(q, _session.answers[q.id]))
        .length;
    final isMarked = _session.markedIds.contains(currentQuestion.id);
    final selectedAnswer = _session.answers[currentQuestion.id];

    final currentSectionIdx = _session.sections.indexWhere(
      (sec) =>
          _session.currentIndex >= sec.startIndex &&
          _session.currentIndex < sec.startIndex + sec.count,
    );
    final currentSection = currentSectionIdx >= 0
        ? _session.sections[currentSectionIdx]
        : _session.sections.first;

    final isLowTime = _remainingMs <= 60000;
    final isWarningTime = !isLowTime && _remainingMs <= 5 * 60000;
    final timerBg = isLowTime
        ? AppColors.dangerSoft
        : isWarningTime
            ? AppColors.warningSoft
            : AppColors.surfaceMuted;
    final timerBorder = isLowTime
        ? AppColors.dangerBorder
        : isWarningTime
            ? AppColors.warningBorder
            : AppColors.borderStrong;
    final timerFg = isLowTime
        ? AppColors.danger
        : isWarningTime
            ? AppColors.warning
            : AppColors.foreground;

    final modeLabel = _session.mode == ExamMode.coreMock
        ? 'Core Mock'
        : _session.mode == ExamMode.subjectMock
            ? 'Subject Mock'
            : _session.mode == ExamMode.fullExam
                ? 'Full dMAT'
                : 'Timed';

    return Column(
      children: [
        // Sticky header bar
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              modeLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '· ${currentSection.title}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Q${_session.currentIndex + 1} / $totalQuestions  ($answeredCount answered)',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: timerBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: timerBorder),
                    ),
                    child: Text(
                      formatDurationClock(_remainingMs),
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: timerFg,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _openSubmitDialog,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.foreground,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Submit',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: totalQuestions > 0 ? answeredCount / totalQuestions : 0,
                  minHeight: 5,
                  backgroundColor: AppColors.surfaceMuted,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            ],
          ),
        ),

        // Scrollable Question Body
        Expanded(
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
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
                          'Question ${_session.currentIndex + 1} of $totalQuestions',
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.foreground,
                          ),
                        ),
                        Row(
                          children: [
                            if (selectedAnswer != null)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: OutlinedButton(
                                  onPressed: _clearAnswer,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.muted,
                                    side:
                                        const BorderSide(color: AppColors.border),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                  ),
                                  child: const Text(
                                    'Clear',
                                    style: TextStyle(fontSize: 11.5),
                                  ),
                                ),
                              ),
                            InkWell(
                              onTap: _toggleMark,
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: isMarked
                                      ? AppColors.warningSoft
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: isMarked
                                        ? AppColors.warningBorder
                                        : AppColors.borderStrong,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isMarked
                                            ? AppColors.warningDot
                                            : AppColors.borderStrong,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isMarked ? 'Marked' : 'Mark',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: isMarked
                                            ? AppColors.warning
                                            : AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 14),
                    ExamQuestionView(
                      key: ValueKey(currentQuestion.id),
                      question: currentQuestion,
                      selectedAnswer: selectedAnswer,
                      onSelectAnswer: _selectAnswer,
                      revealSolution: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Bottom Exam Navigation Controls
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: _session.currentIndex == 0
                    ? null
                    : () => _jumpToQuestion(_session.currentIndex - 1),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.foreground,
                  side: const BorderSide(color: AppColors.borderStrong),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('<- Prev'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openNavigatorSheet,
                  icon: const Icon(Icons.grid_view_rounded, size: 17),
                  label: Text(
                    'Grid ($answeredCount/$totalQuestions)',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.foreground,
                    side: const BorderSide(color: AppColors.borderStrong),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_session.currentIndex < totalQuestions - 1)
                FilledButton(
                  onPressed: () => _jumpToQuestion(_session.currentIndex + 1),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Next ->'),
                )
              else
                FilledButton(
                  onPressed: _openSubmitDialog,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.foreground,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Review & Submit'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
