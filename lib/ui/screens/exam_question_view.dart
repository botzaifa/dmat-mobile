import 'package:material_ui/material_ui.dart';

import '../../engines/exam/exam_types.dart';
import '../../engines/latin_squares/latin_squares_types.dart';
import '../../engines/math_equations/math_equations_types.dart';
import '../../engines/subject_module/subject_module_types.dart';
import '../../theme/app_colors.dart';
import '../widgets/equation_display_widget.dart';
import '../widgets/latin_square_grid_widget.dart';
import '../widgets/sequence_strip_widget.dart';
import '../widgets/stimulus_renderer_widget.dart';
import '../widgets/subject_diagram_widget.dart';

class ExamQuestionView extends StatefulWidget {
  const ExamQuestionView({
    super.key,
    required this.question,
    required this.selectedAnswer,
    this.onSelectAnswer,
    this.revealSolution = false,
  });

  final ExamQuestionItem question;
  final String? selectedAnswer;
  final ValueChanged<String>? onSelectAnswer;
  final bool revealSolution;

  @override
  State<ExamQuestionView> createState() => _ExamQuestionViewState();
}

class _ExamQuestionViewState extends State<ExamQuestionView> {
  bool _showFullLatinSolution = false;
  bool _stimulusExpanded = true;

  String _formatNumberOption(int val) => val < 0 ? '−${val.abs()}' : '$val';

  @override
  Widget build(BuildContext context) {
    final isCorrect = widget.revealSolution &&
        widget.selectedAnswer != null &&
        widget.selectedAnswer == widget.question.correctAnswer;

    switch (widget.question.kind) {
      case ExamModuleId.figureSequences:
        final q = widget.question.figurePayload!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Choose the continuation matrix (1-3) for Image 1 and Image 2.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  '4 given · 2 missing',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SequenceStripWidget(
              sequence: q.sequence,
              targets: q.targets,
              image1Options: q.image1Options,
              image2Options: q.image2Options,
              selectedAnswer: widget.selectedAnswer,
              correctAnswer: q.answer,
              onSelectAnswer: widget.onSelectAnswer,
              isConfirmed: widget.revealSolution,
            ),
            if (widget.revealSolution) ...[
              const SizedBox(height: 16),
              _explanationBox(
                title: 'Pattern Explanation',
                body: Text(
                  q.explanation,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: AppColors.foreground,
                  ),
                ),
              ),
            ],
          ],
        );

      case ExamModuleId.subjectModule:
        final q = widget.question.subjectPayload!;
        final unit = widget.question.subjectUnit!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    q.tier == SubjectTier.basic ? 'Basic Task' : 'Advanced Task',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                ),
                Text(
                  q.discipline.label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                Text(
                  '· ${unit.topic}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Collapsible stimulus card for mobile ergonomics
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InkWell(
                    onTap: () =>
                        setState(() => _stimulusExpanded = !_stimulusExpanded),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              unit.title,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                          Text(
                            _stimulusExpanded ? 'Hide' : 'Show',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _stimulusExpanded
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            size: 18,
                            color: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_stimulusExpanded) ...[
                    const Divider(height: 1, color: AppColors.border),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: StimulusRendererWidget(
                        blocks: unit.stimulus,
                        compact: true,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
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
              final optionText = q.options[idx];
              final optionDiagram =
                  q.optionDiagrams != null ? q.optionDiagrams![idx] : null;
              final isSelected = widget.selectedAnswer == label;
              final isCorrectOption = q.answer == label;

              Color borderColor = AppColors.borderStrong;
              Color bgColor = AppColors.background;
              Color badgeBg = AppColors.surface;
              Color badgeFg = AppColors.foreground;
              Color badgeBorder = AppColors.borderStrong;
              double opacity = 1.0;

              if (!widget.revealSolution) {
                if (isSelected) {
                  borderColor = AppColors.accent;
                  bgColor = AppColors.accentSoft.withValues(alpha: 0.75);
                  badgeBg = AppColors.accent;
                  badgeFg = Colors.white;
                  badgeBorder = AppColors.accent;
                }
              } else {
                if (isCorrectOption) {
                  borderColor = AppColors.success;
                  bgColor = AppColors.successSoft;
                  badgeBg = AppColors.success;
                  badgeFg = Colors.white;
                  badgeBorder = AppColors.success;
                } else if (isSelected && !isCorrect) {
                  borderColor = AppColors.danger;
                  bgColor = AppColors.dangerSoft;
                  badgeBg = AppColors.danger;
                  badgeFg = Colors.white;
                  badgeBorder = AppColors.danger;
                } else {
                  borderColor = AppColors.border;
                  bgColor = AppColors.surfaceMuted.withValues(alpha: 0.5);
                  badgeFg = AppColors.muted;
                  opacity = 0.65;
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Opacity(
                  opacity: opacity,
                  child: InkWell(
                    onTap: widget.revealSolution
                        ? null
                        : () => widget.onSelectAnswer?.call(label),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: borderColor,
                          width: isSelected || (widget.revealSolution && isCorrectOption)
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
                                    optionText,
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
                          if (optionDiagram != null) ...[
                            const SizedBox(height: 10),
                            SubjectDiagramWidget(
                              spec: optionDiagram,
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
            if (widget.revealSolution) ...[
              const SizedBox(height: 8),
              _explanationBox(
                title: 'Solution Explanation',
                body: Text(
                  q.explanation,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.foreground,
                  ),
                ),
              ),
            ],
          ],
        );

      case ExamModuleId.mathematicalEquations:
        final q = widget.question.mathPayload!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Determine the unknown integer value (1-20) from the equations below.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                const SizedBox(width: 8),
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
            Center(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    widget.revealSolution
                        ? 'Answer options for '
                        : 'Select the value of ',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  MathFormulaText(
                    text: q.formattedTarget,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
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
                final isSelected = widget.selectedAnswer == label;
                final isCorrectOption = q.answer == label;

                Color borderColor = AppColors.borderStrong;
                Color bgColor = AppColors.surface;
                Color valColor = AppColors.foreground;
                Color badgeBg = AppColors.surfaceMuted;
                Color badgeFg = AppColors.muted;
                double opacity = 1.0;

                if (!widget.revealSolution) {
                  if (isSelected) {
                    borderColor = AppColors.accent;
                    bgColor = AppColors.accentSoft.withValues(alpha: 0.45);
                    valColor = AppColors.accent;
                    badgeBg = AppColors.accent;
                    badgeFg = Colors.white;
                  }
                } else {
                  if (isCorrectOption) {
                    borderColor = AppColors.success;
                    bgColor = AppColors.successSoft;
                    valColor = AppColors.success;
                    badgeBg = AppColors.success;
                    badgeFg = Colors.white;
                  } else if (isSelected && !isCorrect) {
                    borderColor = AppColors.danger;
                    bgColor = AppColors.dangerSoft;
                    valColor = AppColors.danger;
                    badgeBg = AppColors.danger;
                    badgeFg = Colors.white;
                  } else {
                    borderColor = AppColors.border;
                    bgColor = AppColors.surfaceMuted.withValues(alpha: 0.45);
                    valColor = AppColors.muted;
                    opacity = 0.6;
                  }
                }

                return Opacity(
                  opacity: opacity,
                  child: InkWell(
                    onTap: widget.revealSolution
                        ? null
                        : () => widget.onSelectAnswer?.call(label),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: borderColor,
                          width: isSelected || (widget.revealSolution && isCorrectOption)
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
                                _formatNumberOption(val),
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: valColor,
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
            if (widget.revealSolution) ...[
              const SizedBox(height: 16),
              _explanationBox(
                title: 'Step-by-Step Solution',
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(
                    q.steps.length,
                    (i) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${i + 1}. ',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.muted,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              q.steps[i],
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );

      case ExamModuleId.latinSquares:
        final puzzle = widget.question.latinPayload!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Each symbol A-E appears once per row and column.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${puzzle.analysis.clueCount} clues · ${formatCellCoordinate(puzzle.target.row, puzzle.target.col)}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: LatinSquareGridWidget(
                puzzle: puzzle,
                isConfirmed: widget.revealSolution,
                isCorrect: isCorrect,
                showFullSolution:
                    widget.revealSolution && _showFullLatinSolution,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              widget.revealSolution ? 'Options' : 'Select symbol for ?',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: latinSymbols.map((sym) {
                final isSelected = widget.selectedAnswer == sym;
                final isCorrectOption = puzzle.answer == sym;

                Color borderColor = AppColors.borderStrong;
                Color bgColor = AppColors.surface;
                Color fgColor = AppColors.foreground;
                double opacity = 1.0;

                if (!widget.revealSolution) {
                  if (isSelected) {
                    borderColor = AppColors.accent;
                    bgColor = AppColors.accentSoft;
                    fgColor = AppColors.accent;
                  }
                } else {
                  if (isCorrectOption) {
                    borderColor = AppColors.success;
                    bgColor = AppColors.successSoft;
                    fgColor = AppColors.success;
                  } else if (isSelected && !isCorrect) {
                    borderColor = AppColors.danger;
                    bgColor = AppColors.dangerSoft;
                    fgColor = AppColors.danger;
                  } else {
                    borderColor = AppColors.border;
                    bgColor = AppColors.surfaceMuted.withValues(alpha: 0.5);
                    fgColor = AppColors.muted;
                    opacity = 0.65;
                  }
                }

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: sym == 'E' ? 0 : 8),
                    child: Opacity(
                      opacity: opacity,
                      child: InkWell(
                        onTap: widget.revealSolution
                            ? null
                            : () => widget.onSelectAnswer?.call(sym),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: borderColor,
                              width: isSelected ||
                                      (widget.revealSolution && isCorrectOption)
                                  ? 1.8
                                  : 1,
                            ),
                          ),
                          child: Text(
                            sym,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: fgColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (widget.revealSolution) ...[
              const SizedBox(height: 12),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: _showFullLatinSolution,
                      activeColor: AppColors.accent,
                      onChanged: (v) =>
                          setState(() => _showFullLatinSolution = v ?? false),
                    ),
                    GestureDetector(
                      onTap: () => setState(
                        () => _showFullLatinSolution = !_showFullLatinSolution,
                      ),
                      child: const Text(
                        'Show complete 5x5 solution',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              _explanationBox(
                title: 'Solution Path',
                body: puzzle.analysis.steps.isNotEmpty
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(
                          puzzle.analysis.steps.length,
                          (idx) => Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${idx + 1}. ',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.muted,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    puzzle.analysis.steps[idx],
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      height: 1.45,
                                      color: AppColors.foreground,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          'Cell ${formatCellCoordinate(puzzle.target.row, puzzle.target.col)} is uniquely determined to be ${puzzle.answer} by row and column uniqueness of symbols A-E.',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
              ),
            ],
          ],
        );
    }
  }

  Widget _explanationBox({required String title, required Widget body}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.foreground,
            ),
          ),
          const SizedBox(height: 4),
          body,
        ],
      ),
    );
  }
}
