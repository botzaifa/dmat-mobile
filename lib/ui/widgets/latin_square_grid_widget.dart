import 'package:material_ui/material_ui.dart';

import '../../engines/latin_squares/latin_squares_types.dart';
import '../../theme/app_colors.dart';

class LatinSquareGridWidget extends StatelessWidget {
  const LatinSquareGridWidget({
    super.key,
    required this.puzzle,
    this.isConfirmed = false,
    this.isCorrect = false,
    this.compact = false,
    this.showFullSolution = false,
    this.showCoordinates = true,
  });

  final LatinSquarePuzzle puzzle;
  final bool isConfirmed;
  final bool isCorrect;
  final bool compact;
  final bool showFullSolution;
  final bool showCoordinates;

  @override
  Widget build(BuildContext context) {
    final cellSize = compact ? 42.0 : 52.0;
    final fontSize = compact ? 15.0 : 19.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showCoordinates)
          Padding(
            padding: const EdgeInsets.only(left: 22, bottom: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: latinColumnLabels
                  .map(
                    (label) => SizedBox(
                      width: cellSize,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (showCoordinates)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: latinRowLabels
                      .map(
                        (label) => SizedBox(
                          width: 16,
                          height: cellSize,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              label,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderStrong, width: 2),
                color: AppColors.border,
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(latinGridSize, (r) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(latinGridSize, (c) {
                      final isTarget =
                          r == puzzle.target.row && c == puzzle.target.col;
                      final cell = puzzle.grid[r][c];
                      final solutionSymbol = puzzle.solution[r][c];

                      Color bg = AppColors.surfaceMuted.withValues(alpha: 0.65);
                      Color fg = Colors.transparent;
                      Color? ringColor;
                      String displayValue = '';

                      if (isTarget) {
                        if (isConfirmed) {
                          displayValue = puzzle.answer;
                          bg = isCorrect
                              ? AppColors.successSoft
                              : AppColors.accentSoft;
                          fg = isCorrect ? AppColors.success : AppColors.accent;
                          ringColor =
                              isCorrect ? AppColors.success : AppColors.accent;
                        } else {
                          displayValue = '?';
                          bg = AppColors.dangerSoft;
                          fg = AppColors.danger;
                          ringColor = AppColors.danger;
                        }
                      } else if (cell != null) {
                        displayValue = cell;
                        bg = AppColors.surface;
                        fg = AppColors.foreground;
                      } else if (showFullSolution) {
                        displayValue = solutionSymbol;
                        bg = AppColors.surfaceMuted.withValues(alpha: 0.45);
                        fg = AppColors.muted;
                      }

                      return Container(
                        width: cellSize,
                        height: cellSize,
                        decoration: BoxDecoration(
                          color: bg,
                          border: ringColor != null
                              ? Border.all(color: ringColor, width: 2)
                              : Border.all(color: AppColors.border, width: 0.5),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          displayValue,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: fontSize,
                            fontWeight: FontWeight.w600,
                            color: fg,
                          ),
                        ),
                      );
                    }),
                  );
                }),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
