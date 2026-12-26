import 'package:material_ui/material_ui.dart';

import '../../engines/figure_sequences/figure_sequences_types.dart';
import '../../theme/app_colors.dart';
import 'figure_matrix_widget.dart';

class SequenceStripWidget extends StatelessWidget {
  const SequenceStripWidget({
    super.key,
    required this.sequence,
    required this.targets,
    required this.image1Options,
    required this.image2Options,
    required this.selectedAnswer,
    required this.correctAnswer,
    this.onSelectAnswer,
    this.isConfirmed = false,
  });

  final List<MatrixSpec> sequence;
  final List<MatrixSpec> targets;
  final List<MatrixSpec> image1Options;
  final List<MatrixSpec> image2Options;
  final String? selectedAnswer;
  final String correctAnswer;
  final ValueChanged<String>? onSelectAnswer;
  final bool isConfirmed;

  void _handlePickSlot(
    int slot,
    String choice,
    String? currentImg1,
    String? currentImg2,
  ) {
    if (isConfirmed || onSelectAnswer == null) return;
    final next1 = slot == 1 ? choice : currentImg1;
    final next2 = slot == 2 ? choice : currentImg2;
    final encoded = formatPartialFigurePair(next1, next2);
    if (encoded != null) onSelectAnswer!(encoded);
  }

  @override
  Widget build(BuildContext context) {
    final parsedSelected = parseFigurePairAnswer(selectedAnswer);
    final parsedCorrect = parseFigurePairAnswer(correctAnswer);

    final img1IsCorrect =
        isConfirmed && parsedSelected.image1 == parsedCorrect.image1;
    final img2IsCorrect =
        isConfirmed && parsedSelected.image2 == parsedCorrect.image2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 4 given matrices in a balanced 4-column strip
        Row(
          children: List.generate(sequence.length * 2 - 1, (i) {
            if (i.isOdd) return const SizedBox(width: 8);
            final idx = i ~/ 2;
            return Expanded(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                    child: FigureMatrixWidget(matrix: sequence[idx]),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${idx + 1}',
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        // Image 1 and Image 2 columns with vertical 3-matrix option stacks underneath
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildTargetColumn(
                slot: 1,
                options: image1Options,
                chosen: parsedSelected.image1,
                correctChoice: parsedCorrect.image1,
                targetMatrix: targets[0],
                slotCorrect: img1IsCorrect,
                onPick: (choice) => _handlePickSlot(
                  1,
                  choice,
                  parsedSelected.image1,
                  parsedSelected.image2,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTargetColumn(
                slot: 2,
                options: image2Options,
                chosen: parsedSelected.image2,
                correctChoice: parsedCorrect.image2,
                targetMatrix: targets[1],
                slotCorrect: img2IsCorrect,
                onPick: (choice) => _handlePickSlot(
                  2,
                  choice,
                  parsedSelected.image1,
                  parsedSelected.image2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTargetColumn({
    required int slot,
    required List<MatrixSpec> options,
    required String? chosen,
    required String? correctChoice,
    required MatrixSpec targetMatrix,
    required bool slotCorrect,
    required ValueChanged<String> onPick,
  }) {
    final label = slot == 1 ? 'Image 1' : 'Image 2';
    final MatrixSpec? previewMatrix = isConfirmed
        ? targetMatrix
        : (chosen != null ? options[int.parse(chosen) - 1] : null);

    Color topBorderColor = AppColors.danger.withValues(alpha: 0.8);
    Color topBgColor = AppColors.dangerSoft.withValues(alpha: 0.55);
    Color topBadgeColor = AppColors.danger;

    if (isConfirmed) {
      topBorderColor = slotCorrect ? AppColors.success : AppColors.accent;
      topBgColor = slotCorrect
          ? AppColors.successSoft.withValues(alpha: 0.55)
          : AppColors.accentSoft.withValues(alpha: 0.55);
      topBadgeColor = slotCorrect ? AppColors.success : AppColors.accent;
    } else if (chosen != null) {
      topBorderColor = AppColors.accent;
      topBgColor = AppColors.accentSoft.withValues(alpha: 0.4);
      topBadgeColor = AppColors.accent;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Target Slot
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: topBgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: topBorderColor, width: 2),
            ),
            child: previewMatrix != null
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      FigureMatrixWidget(matrix: previewMatrix),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            isConfirmed ? 'M$correctChoice' : 'M$chosen',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: topBadgeColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '?',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger,
                        ),
                      ),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.danger.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$label Options',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(height: 8),
        ...List.generate(matrixOptionLabels.length, (optIdx) {
          final choice = matrixOptionLabels[optIdx];
          final optionSpec = options[optIdx];
          final isSelected = chosen == choice;
          final isCorrectOption = correctChoice == choice;

          Color borderColor = AppColors.borderStrong;
          double borderWidth = 1;
          Color cardBg = AppColors.surface;
          Color badgeBg = AppColors.surfaceMuted;
          Color badgeFg = AppColors.muted;
          double opacity = 1.0;

          if (!isConfirmed) {
            if (isSelected) {
              borderColor = AppColors.accent;
              borderWidth = 2;
              cardBg = AppColors.accentSoft.withValues(alpha: 0.45);
              badgeBg = AppColors.accent;
              badgeFg = Colors.white;
            }
          } else {
            if (isCorrectOption) {
              borderColor = AppColors.success;
              borderWidth = 2;
              cardBg = AppColors.successSoft.withValues(alpha: 0.45);
              badgeBg = AppColors.success;
              badgeFg = Colors.white;
            } else if (isSelected && !slotCorrect) {
              borderColor = AppColors.danger;
              borderWidth = 2;
              cardBg = AppColors.dangerSoft.withValues(alpha: 0.45);
              badgeBg = AppColors.danger;
              badgeFg = Colors.white;
            } else {
              borderColor = AppColors.border;
              cardBg = AppColors.surfaceMuted.withValues(alpha: 0.45);
              opacity = 0.58;
            }
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Opacity(
              opacity: opacity,
              child: InkWell(
                onTap: isConfirmed ? null : () => onPick(choice),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor, width: borderWidth),
                  ),
                  child: Column(
                    children: [
                      FigureMatrixWidget(matrix: optionSpec),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          'Matrix $choice',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: badgeFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
