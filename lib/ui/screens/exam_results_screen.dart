import 'package:material_ui/material_ui.dart';

import '../../engines/exam/exam_timer.dart';
import '../../engines/exam/exam_types.dart';
import '../../engines/figure_sequences/figure_sequences_types.dart';
import '../../theme/app_colors.dart';
import 'exam_question_view.dart';

enum _ReviewFilter { all, incorrect, unanswered, marked }

class ExamResultsScreen extends StatefulWidget {
  const ExamResultsScreen({
    super.key,
    required this.result,
    required this.onRetry,
    required this.retryLabel,
    this.secondaryLabel,
    this.onSecondary,
    this.onHome,
  });

  final CompletedExamResult result;
  final VoidCallback onRetry;
  final String retryLabel;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final VoidCallback? onHome;

  @override
  State<ExamResultsScreen> createState() => _ExamResultsScreenState();
}

class _ExamResultsScreenState extends State<ExamResultsScreen> {
  _ReviewFilter _filter = _ReviewFilter.all;
  ExamModuleId? _sectionFilter;
  late int _selectedGlobalIdx;

  @override
  void initState() {
    super.initState();
    final firstMissed = widget.result.gradedQuestions
        .where((g) => !g.isCorrect)
        .firstOrNull;
    _selectedGlobalIdx = firstMissed?.question.globalIndex ??
        (widget.result.gradedQuestions.isNotEmpty
            ? widget.result.gradedQuestions.first.question.globalIndex
            : 0);
  }

  List<GradedExamQuestion> get _filteredItems {
    return widget.result.gradedQuestions.where((item) {
      if (_sectionFilter != null && item.question.sectionId != _sectionFilter) {
        return false;
      }
      switch (_filter) {
        case _ReviewFilter.incorrect:
          return item.isAttempted && !item.isCorrect;
        case _ReviewFilter.unanswered:
          return !item.isAttempted;
        case _ReviewFilter.marked:
          return item.isMarked;
        case _ReviewFilter.all:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final filtered = _filteredItems;
    final reviewedItem = filtered
            .where((g) => g.question.globalIndex == _selectedGlobalIdx)
            .firstOrNull ??
        filtered.firstOrNull;
    final isMultiSection = result.sectionPerformance.length > 1;
    final markedCount =
        result.gradedQuestions.where((g) => g.isMarked).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        // Main Summary Card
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
              Text(
                '${result.title} Results',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      '${result.difficulty.label} · ${result.totalQuestions} Questions',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                  if (result.autoSubmitted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.warningBorder),
                      ),
                      child: const Text(
                        'Auto-Submitted (Time Expired)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.45,
                children: [
                  _metricCard(
                    'Attempted',
                    '${result.attemptedCount}/${result.totalQuestions}',
                  ),
                  _metricCard(
                    'Correct',
                    '${result.correctCount}',
                    valueColor: AppColors.success,
                  ),
                  _metricCard(
                    'Incorrect',
                    '${result.incorrectCount}',
                    valueColor: AppColors.danger,
                  ),
                  _metricCard(
                    'Unanswered',
                    '${result.unansweredCount}',
                    valueColor: AppColors.muted,
                  ),
                  _metricCard(
                    'Accuracy',
                    '${result.accuracy}%',
                    highlight: true,
                  ),
                  _metricCard(
                    'Time Taken',
                    formatElapsedReadable(result.timeTakenMs),
                    smallValue: true,
                  ),
                ],
              ),
              if (isMultiSection) ...[
                const SizedBox(height: 18),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 14),
                const Text(
                  'Section-Wise Performance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                const SizedBox(height: 10),
                ...result.sectionPerformance.map(
                  (sec) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              sec.sectionTitle,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.foreground,
                              ),
                            ),
                            Text(
                              '${sec.accuracy}%',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Correct: ${sec.correctCount}/${sec.totalQuestions}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Wrong: ${sec.incorrectCount}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                color: AppColors.danger,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Skipped: ${sec.unansweredCount}',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11.5,
                                color: AppColors.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton(
                    onPressed: widget.onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text('${widget.retryLabel} ->'),
                  ),
                  if (widget.secondaryLabel != null && widget.onSecondary != null)
                    OutlinedButton(
                      onPressed: widget.onSecondary,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.foreground,
                        side: const BorderSide(color: AppColors.borderStrong),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(widget.secondaryLabel!),
                    ),
                  if (widget.onHome != null)
                    TextButton(
                      onPressed: widget.onHome,
                      child: const Text('Return to Overview'),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Question-by-Question Review Card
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
                'Question-by-Question Review',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tap any question number to inspect your response, the correct answer, and explanation.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _filterChip(
                    _ReviewFilter.all,
                    'All (${result.totalQuestions})',
                  ),
                  _filterChip(
                    _ReviewFilter.incorrect,
                    'Incorrect (${result.incorrectCount})',
                  ),
                  _filterChip(
                    _ReviewFilter.unanswered,
                    'Skipped (${result.unansweredCount})',
                  ),
                  _filterChip(
                    _ReviewFilter.marked,
                    'Marked ($markedCount)',
                  ),
                ],
              ),
              if (isMultiSection) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _sectionChip(null, 'All Sections'),
                    ...result.sectionPerformance.map(
                      (sec) => _sectionChip(sec.sectionId, sec.sectionTitle),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Text(
                    'No questions match this filter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: AppColors.muted),
                  ),
                )
              else ...[
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 1.3,
                  ),
                  itemBuilder: (_, idx) {
                    final item = filtered[idx];
                    final gIdx = item.question.globalIndex;
                    final isSelected = reviewedItem?.question.globalIndex == gIdx;

                    Color bg = AppColors.surfaceMuted;
                    Color border = AppColors.border;
                    Color fg = AppColors.muted;

                    if (item.isCorrect) {
                      bg = isSelected ? AppColors.success : AppColors.successSoft;
                      border =
                          isSelected ? AppColors.success : AppColors.successBorder;
                      fg = isSelected ? Colors.white : AppColors.success;
                    } else if (item.isAttempted) {
                      bg = isSelected ? AppColors.danger : AppColors.dangerSoft;
                      border =
                          isSelected ? AppColors.danger : AppColors.dangerBorder;
                      fg = isSelected ? Colors.white : AppColors.danger;
                    } else if (isSelected) {
                      bg = AppColors.foreground;
                      border = AppColors.foreground;
                      fg = Colors.white;
                    }

                    return InkWell(
                      onTap: () => setState(() => _selectedGlobalIdx = gIdx),
                      borderRadius: BorderRadius.circular(7),
                      child: Container(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(color: border),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Text(
                                '${gIdx + 1}',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: fg,
                                ),
                              ),
                            ),
                            if (item.isMarked)
                              Positioned(
                                top: 3,
                                right: 3,
                                child: Container(
                                  width: 5,
                                  height: 5,
                                  decoration: const BoxDecoration(
                                    color: AppColors.warningDot,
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
                if (reviewedItem != null) ...[
                  const SizedBox(height: 18),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'QUESTION ${reviewedItem.question.globalIndex + 1} OF ${result.totalQuestions}',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          reviewedItem.question.sectionTitle,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: reviewedItem.isCorrect
                              ? AppColors.successSoft
                              : reviewedItem.isAttempted
                                  ? AppColors.dangerSoft
                                  : AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          reviewedItem.isCorrect
                              ? 'Correct'
                              : reviewedItem.isAttempted
                                  ? 'Incorrect'
                                  : 'Unanswered',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: reviewedItem.isCorrect
                                ? AppColors.success
                                : reviewedItem.isAttempted
                                    ? AppColors.danger
                                    : AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your choice: ${_formatChoice(reviewedItem.question, reviewedItem.selectedAnswer)}  ·  Correct: ${_formatChoice(reviewedItem.question, reviewedItem.question.correctAnswer)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ExamQuestionView(
                    key: ValueKey('review-${reviewedItem.question.id}'),
                    question: reviewedItem.question,
                    selectedAnswer: reviewedItem.selectedAnswer,
                    revealSolution: true,
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _formatChoice(ExamQuestionItem q, String? ans) {
    if (ans == null) return 'Unanswered';
    if (q.kind == ExamModuleId.figureSequences) {
      return formatFigurePairDisplay(ans);
    }
    return ans;
  }

  Widget _metricCard(
    String label,
    String value, {
    Color valueColor = AppColors.foreground,
    bool highlight = false,
    bool smallValue = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.accentSoft.withValues(alpha: 0.55)
            : AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: highlight ? AppColors.accentBorder : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: highlight ? AppColors.accent : AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: smallValue ? 14 : 18,
                fontWeight: FontWeight.w700,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(_ReviewFilter filter, String label) {
    final active = _filter == filter;
    return GestureDetector(
      onTap: () => setState(() => _filter = filter),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.accentSoft : AppColors.background,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: active ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active ? AppColors.accent : AppColors.muted,
          ),
        ),
      ),
    );
  }

  Widget _sectionChip(ExamModuleId? secId, String label) {
    final active = _sectionFilter == secId;
    return GestureDetector(
      onTap: () => setState(() => _sectionFilter = secId),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.foreground : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
