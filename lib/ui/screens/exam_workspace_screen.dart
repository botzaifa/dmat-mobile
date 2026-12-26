import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../../engines/exam/exam_generator.dart';
import '../../engines/exam/exam_grading.dart';
import '../../engines/exam/exam_timer.dart';
import '../../engines/exam/exam_types.dart';
import '../../engines/subject_module/subject_module_types.dart';
import '../../services/storage_service.dart';
import '../../theme/app_colors.dart';
import '../widgets/exam_history_panel_widget.dart';
import '../widgets/practice_shared_widgets.dart';
import 'exam_results_screen.dart';
import 'exam_runner_screen.dart';

enum _ExamChoice { coreMock, subjectMock, fullExam }

class ExamWorkspaceScreen extends StatefulWidget {
  const ExamWorkspaceScreen({
    super.key,
    required this.storage,
    required this.onOpenModule,
    required this.onOpenGuide,
    required this.onOpenFeedback,
    required this.onOpenHome,
  });

  final StorageService storage;
  final ValueChanged<String> onOpenModule;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenFeedback;
  final VoidCallback onOpenHome;

  @override
  State<ExamWorkspaceScreen> createState() => _ExamWorkspaceScreenState();
}

class _ExamWorkspaceScreenState extends State<ExamWorkspaceScreen> {
  _ExamChoice _examChoice = _ExamChoice.coreMock;
  ExamDifficultyChoice _selectedDifficulty = ExamDifficultyChoice.mixed;
  SubjectTierFilter _subjectTier = SubjectTierFilter.mixed;
  SubjectDisciplineFilter _subjectDiscipline = SubjectDisciplineFilter.all;
  CompletedExamResult? _singleResult;
  ({CompletedExamResult core, CompletedExamResult subject})? _fullReport;
  String _fullReportTab = 'core';

  static const _diffChoices = [
    (
      id: ExamDifficultyChoice.mixed,
      title: 'Mixed (Exam Standard)',
      subtitle: 'Balanced progression of Easy, Medium, and Hard items per section.',
    ),
    (
      id: ExamDifficultyChoice.easy,
      title: 'Easy',
      subtitle: 'Foundational items across all three Core Module sections.',
    ),
    (
      id: ExamDifficultyChoice.medium,
      title: 'Medium',
      subtitle: 'Moderate multi-step deduction and algebraic reasoning.',
    ),
    (
      id: ExamDifficultyChoice.hard,
      title: 'Hard',
      subtitle: 'Challenging multi-transform patterns, systems, and sparse grids.',
    ),
  ];

  static const _subjectTierChoices = [
    (
      id: SubjectTierFilter.mixed,
      title: 'Basic + Advanced',
      subtitle: 'Official two-part Subject Module (Basic Tasks first, then Advanced).',
    ),
    (
      id: SubjectTierFilter.basic,
      title: 'Basic Tasks Only',
      subtitle: 'Interdisciplinary tasks covering all 5 STEM fields.',
    ),
    (
      id: SubjectTierFilter.advanced,
      title: 'Advanced Tasks Only',
      subtitle: 'Deep analytical engineering and science problems.',
    ),
  ];

  void _startCoreMock([ExamDifficultyChoice? difficulty]) {
    widget.storage.saveActiveFullExamFlow(null);
    setState(() {
      _fullReport = null;
      _singleResult = null;
    });
    final session = createCoreMockExamSession(
      difficulty: difficulty ?? _selectedDifficulty,
      callbacks: widget.storage.seenCallbacks,
    );
    widget.storage.saveActiveMockExamSession(session);
  }

  void _startSubjectMock([
    SubjectTierFilter? tier,
    SubjectDisciplineFilter? discipline,
  ]) {
    widget.storage.saveActiveFullExamFlow(null);
    setState(() {
      _fullReport = null;
      _singleResult = null;
    });
    final session = createSubjectMockExamSession(
      tier: tier ?? _subjectTier,
      discipline: discipline ?? _subjectDiscipline,
      callbacks: widget.storage.seenCallbacks,
    );
    widget.storage.saveActiveMockExamSession(session);
  }

  void _startFullExam() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final flow = FullExamFlowState(
      id: 'full-$now',
      stage: FullExamStage.core,
      coreDifficulty: _selectedDifficulty,
      subjectTier: _subjectTier,
      subjectDiscipline: _subjectDiscipline,
    );
    setState(() {
      _fullReport = null;
      _singleResult = null;
    });
    widget.storage.saveActiveFullExamFlow(flow);
    final coreSession = createCoreMockExamSession(
      difficulty: _selectedDifficulty,
      mode: ExamMode.fullExam,
      title: 'Full dMAT Exam · Part 1: Core Module',
      callbacks: widget.storage.seenCallbacks,
    );
    widget.storage.saveActiveMockExamSession(coreSession);
  }

  void _launchSubjectFromBreak(FullExamFlowState activeFull) {
    final subjectSession = createSubjectMockExamSession(
      tier: activeFull.subjectTier,
      discipline: activeFull.subjectDiscipline,
      mode: ExamMode.fullExam,
      title: 'Full dMAT Exam · Part 2: Subject Module',
      callbacks: widget.storage.seenCallbacks,
    );
    widget.storage.saveActiveFullExamFlow(
      activeFull.copyWith(stage: FullExamStage.subject),
    );
    widget.storage.saveActiveMockExamSession(subjectSession);
  }

  void _endAfterCoreOnly(FullExamFlowState activeFull) {
    final coreRes = activeFull.coreResult;
    widget.storage.saveActiveFullExamFlow(null);
    widget.storage.saveActiveMockExamSession(null);
    if (coreRes != null) {
      setState(() => _singleResult = coreRes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.storage,
      builder: (context, _) {
        final activeMockExam = widget.storage.getActiveMockExamSession();
        final activeFullExam = widget.storage.getActiveFullExamFlow();
        final allHistory = widget.storage.getExamHistory();
        final mockHistory =
            allHistory.where((h) => h.mode != ExamMode.timedModule).toList();

        // 1. Combined Full Exam Completed Report
        if (_fullReport != null) {
          final rep = _fullReport!;
          final totalCorrect = rep.core.correctCount + rep.subject.correctCount;
          final totalQuestions =
              rep.core.totalQuestions + rep.subject.totalQuestions;
          final combinedAccuracy = totalQuestions > 0
              ? ((totalCorrect / totalQuestions) * 100).round()
              : 0;
          final totalTimeMs = rep.core.timeTakenMs + rep.subject.timeTakenMs;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Full dMAT Examination Completed',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Combined: $totalCorrect / $totalQuestions ($combinedAccuracy%) · ${formatElapsedReadable(totalTimeMs)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _tabBtn(
                            'Core (${rep.core.totalQuestions} Q)',
                            _fullReportTab == 'core',
                            () => setState(() => _fullReportTab = 'core'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tabBtn(
                            'Subject (${rep.subject.totalQuestions} Q)',
                            _fullReportTab == 'subject',
                            () => setState(() => _fullReportTab = 'subject'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ExamResultsScreen(
                  key: ValueKey('full-$_fullReportTab'),
                  result:
                      _fullReportTab == 'core' ? rep.core : rep.subject,
                  onRetry: _startFullExam,
                  retryLabel: 'Start Another Full dMAT Exam',
                  secondaryLabel: 'Exam Overview & History',
                  onSecondary: () => setState(() => _fullReport = null),
                  onHome: widget.onOpenHome,
                ),
              ),
            ],
          );
        }

        // 2. Single Mock Exam Result
        if (_singleResult != null) {
          final res = _singleResult!;
          return ExamResultsScreen(
            result: res,
            onRetry: () {
              if (res.mode == ExamMode.subjectMock) {
                _startSubjectMock(_subjectTier, _subjectDiscipline);
              } else {
                _startCoreMock(res.difficulty);
              }
            },
            retryLabel: res.mode == ExamMode.subjectMock
                ? 'Start Another Subject Mock'
                : 'Start Another Core Mock',
            secondaryLabel: 'Exam Overview & History',
            onSecondary: () => setState(() => _singleResult = null),
            onHome: widget.onOpenHome,
          );
        }

        // 3. Active Mock Exam Runner
        if (activeMockExam != null) {
          return ExamRunnerScreen(
            key: ValueKey(activeMockExam.id),
            initialSession: activeMockExam,
            onPersistSession: (updated) =>
                widget.storage.saveActiveMockExamSession(updated),
            onComplete: (result) {
              widget.storage.saveExamHistorySummary(toHistorySummary(result));
              widget.storage.saveActiveMockExamSession(null);

              if (activeFullExam != null &&
                  activeFullExam.stage == FullExamStage.core) {
                final now = DateTime.now().millisecondsSinceEpoch;
                widget.storage.saveActiveFullExamFlow(
                  activeFullExam.copyWith(
                    stage: FullExamStage.breakStage,
                    coreResult: result,
                    breakStartedAt: now,
                    breakDeadlineAt:
                        now + coreToSubjectBreakMinutes * 60 * 1000,
                  ),
                );
                return;
              }

              if (activeFullExam != null &&
                  activeFullExam.stage == FullExamStage.subject &&
                  activeFullExam.coreResult != null) {
                final coreRes = activeFullExam.coreResult!;
                widget.storage.saveActiveFullExamFlow(null);
                setState(() {
                  _fullReportTab = 'core';
                  _fullReport = (core: coreRes, subject: result);
                });
                return;
              }

              setState(() => _singleResult = result);
            },
          );
        }

        // 4. Inter-Module Break Screen
        if (activeFullExam != null &&
            activeFullExam.stage == FullExamStage.breakStage) {
          return _InterModuleBreakView(
            flow: activeFullExam,
            onStartSubjectNow: () => _launchSubjectFromBreak(activeFullExam),
            onFinishCoreOnly: () => _endAfterCoreOnly(activeFullExam),
          );
        }

        final coreTotalQuestions = coreModuleBlueprint.sections
            .fold<int>(0, (acc, s) => acc + s.questionCount);
        final subjectTotalQuestions = subjectModuleBlueprint.sections
            .fold<int>(0, (acc, s) => acc + s.questionCount);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            const Text(
              'dMAT Mock Examinations',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.foreground,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Simulate the 90-minute Core Module, the 90-minute Subject Module, or the complete dMAT examination with the 30-minute break.',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.accentBorder),
                ),
                child: const Text(
                  'Core 90m · Break 30m · Subject 90m',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Mode & Config Card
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
                  const Text(
                    'Select Examination Format',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SelectableOptionCard(
                    selected: _examChoice == _ExamChoice.coreMock,
                    title: 'Core Module Mock',
                    tag: '90 min · $coreTotalQuestions Q',
                    description:
                        'Figure Sequences, Mathematical Equations, and Latin Squares under one shared clock.',
                    onTap: () =>
                        setState(() => _examChoice = _ExamChoice.coreMock),
                  ),
                  const SizedBox(height: 10),
                  SelectableOptionCard(
                    selected: _examChoice == _ExamChoice.subjectMock,
                    title: 'Subject Module Mock',
                    tag: '90 min · ~$subjectTotalQuestions Q',
                    description:
                        'Interdisciplinary Basic Tasks and major-specific Advanced Tasks across 5 STEM fields.',
                    onTap: () =>
                        setState(() => _examChoice = _ExamChoice.subjectMock),
                  ),
                  const SizedBox(height: 10),
                  SelectableOptionCard(
                    selected: _examChoice == _ExamChoice.fullExam,
                    title: 'Full dMAT Examination',
                    tag: '90m + 30m + 90m',
                    description:
                        'Sequential Core Module, 30-minute break timer, and Subject Module with combined scoring.',
                    onTap: () =>
                        setState(() => _examChoice = _ExamChoice.fullExam),
                  ),

                  if (_examChoice == _ExamChoice.coreMock ||
                      _examChoice == _ExamChoice.fullExam) ...[
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 14),
                    const Text(
                      'Core Module Difficulty Mix',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._diffChoices.map(
                      (opt) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SelectableOptionCard(
                          selected: _selectedDifficulty == opt.id,
                          title: opt.title,
                          tag: '',
                          description: opt.subtitle,
                          onTap: () =>
                              setState(() => _selectedDifficulty = opt.id),
                        ),
                      ),
                    ),
                  ],

                  if (_examChoice == _ExamChoice.subjectMock ||
                      _examChoice == _ExamChoice.fullExam) ...[
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 14),
                    const Text(
                      'Subject Module Task Level',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ..._subjectTierChoices.map(
                      (opt) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: SelectableOptionCard(
                          selected: _subjectTier == opt.id,
                          title: opt.title,
                          tag: '',
                          description: opt.subtitle,
                          onTap: () => setState(() => _subjectTier = opt.id),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Subject Discipline Filter',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SubjectDisciplineFilter.values.map((disc) {
                        final selected = _subjectDiscipline == disc;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _subjectDiscipline = disc),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.accentSoft.withValues(alpha: 0.65)
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              disc.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Examination Rules',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '• Official duration is 90 minutes per module, with an optional 30-minute break in the Full Examination.\n'
                          '• Official test guidance: no written notes are permitted, and guessing is recommended over leaving items blank.\n'
                          '• Answers and solutions stay hidden until submission, and wall-clock timers persist if you close the app.',
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.45,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      if (_examChoice == _ExamChoice.coreMock) {
                        _startCoreMock(_selectedDifficulty);
                      } else if (_examChoice == _ExamChoice.subjectMock) {
                        _startSubjectMock(_subjectTier, _subjectDiscipline);
                      } else {
                        _startFullExam();
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      _examChoice == _ExamChoice.coreMock
                          ? 'Start 90-Minute Core Examination ->'
                          : _examChoice == _ExamChoice.subjectMock
                              ? 'Start 90-Minute Subject Examination ->'
                              : 'Start Full dMAT Examination ->',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),
            ExamHistoryPanelWidget(
              history: mockHistory.isNotEmpty ? mockHistory : allHistory,
              title: mockHistory.isNotEmpty
                  ? 'Mock Examination History'
                  : 'Timed & Examination History',
              subtitle:
                  'Track scores, accuracy, section performance, and improvement across attempts.',
              onClearHistory: () => widget.storage.clearExamHistory(),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About dMAT Mock Examinations',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'The Digital Master Test consists of a 90-minute Core Module (Figure Sequences, Mathematical Equations, and Latin Squares) followed by a 30-minute break and a 90-minute Subject Module (Basic Tasks across 5 STEM fields plus major-specific Advanced Tasks).',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _link('Figure Sequences', () => widget.onOpenModule('figure-sequences')),
                      _link('Mathematical Equations', () => widget.onOpenModule('mathematical-equations')),
                      _link('Latin Squares', () => widget.onOpenModule('latin-squares')),
                      _link('Subject Module', () => widget.onOpenModule('subject-module')),
                      _link('dMAT Guide', widget.onOpenGuide),
                      _link('Feedback', widget.onOpenFeedback),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tabBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? AppColors.accent : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? AppColors.accent : AppColors.borderStrong,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.foreground,
          ),
        ),
      ),
    );
  }

  Widget _link(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
        ),
      ),
    );
  }
}

class _InterModuleBreakView extends StatefulWidget {
  const _InterModuleBreakView({
    required this.flow,
    required this.onStartSubjectNow,
    required this.onFinishCoreOnly,
  });

  final FullExamFlowState flow;
  final VoidCallback onStartSubjectNow;
  final VoidCallback onFinishCoreOnly;

  @override
  State<_InterModuleBreakView> createState() => _InterModuleBreakViewState();
}

class _InterModuleBreakViewState extends State<_InterModuleBreakView>
    with WidgetsBindingObserver {
  late int _remainingMs;
  Timer? _timer;
  bool _launched = false;

  int get _deadline =>
      widget.flow.breakDeadlineAt ?? DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _remainingMs = getRemainingMs(_deadline);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  void _tick() {
    if (_launched || !mounted) return;
    final rem = getRemainingMs(_deadline);
    setState(() => _remainingMs = rem);
    if (isSessionExpired(_deadline)) {
      _launched = true;
      _timer?.cancel();
      widget.onStartSubjectNow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final core = widget.flow.coreResult;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Full dMAT Examination · Stage 2 of 3',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Inter-Module Break ($coreToSubjectBreakMinutes Minutes)',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Your Core Module responses are saved. Take up to 30 minutes before starting the 90-minute Subject Module, or begin immediately.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accentBorder),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Break Remaining',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDurationClock(_remainingMs),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.foreground,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (core != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Core Module Submitted',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _miniStat('Score', '${core.correctCount}/${core.totalQuestions}'),
                          _miniStat('Accuracy', '${core.accuracy}%', accent: true),
                          _miniStat('Attempted', '${core.attemptedCount}'),
                          _miniStat('Time', formatElapsedReadable(core.timeTakenMs)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Up Next: Subject Module ($subjectMockDurationMinutes Minutes)\nConfiguration: ${widget.flow.subjectTier.label} · ${widget.flow.subjectDiscipline.label}',
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: widget.onStartSubjectNow,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Start 90-Minute Subject Module Now ->',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: widget.onFinishCoreOnly,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.muted,
                  side: const BorderSide(color: AppColors.borderStrong),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('End After Core Module & Review Results'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _miniStat(String label, String val, {bool accent = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: accent ? AppColors.accent : AppColors.foreground,
          ),
        ),
      ],
    );
  }
}
