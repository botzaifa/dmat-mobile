import 'package:material_ui/material_ui.dart';
import '../../theme/app_colors.dart';

class MathFormulaText extends StatelessWidget {
  const MathFormulaText({
    super.key,
    required this.text,
    this.fontSize = 20,
    this.fontWeight = FontWeight.w500,
    this.color = AppColors.foreground,
  });

  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;

  static final RegExp _singleLetterRegex =
      RegExp(r'(?<![A-Za-z])([A-Za-z])(?![A-Za-z])');

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    int lastEnd = 0;

    for (final match in _singleLetterRegex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      final ch = match.group(1)!;
      final isUpper = ch.codeUnitAt(0) >= 65 && ch.codeUnitAt(0) <= 90;
      spans.add(
        TextSpan(
          text: ch,
          style: TextStyle(
            fontFamily: isUpper ? 'monospace' : 'serif',
            fontStyle: isUpper ? FontStyle.normal : FontStyle.italic,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        children: spans,
      ),
    );
  }
}

class EquationDisplayWidget extends StatelessWidget {
  const EquationDisplayWidget({
    super.key,
    required this.equations,
    required this.target,
    this.domainNote,
    this.compact = false,
  });

  final List<String> equations;
  final String target;
  final String? domainNote;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 20,
            vertical: compact ? 14 : 18,
          ),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(equations.length, (idx) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: idx == equations.length - 1 ? 0 : 10,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '(${idx + 1})',
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.muted,
                              ),
                            ),
                            const SizedBox(width: 12),
                            MathFormulaText(
                              text: equations[idx],
                              fontSize: compact ? 17 : 21,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              if (domainNote != null) ...[
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 10),
                Text(
                  domainNote!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 10 : 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.accentSoft.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.accentBorder),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              const Text(
                'What number does',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.accent,
                ),
              ),
              MathFormulaText(
                text: target,
                fontSize: compact ? 18 : 22,
                fontWeight: FontWeight.w700,
              ),
              const Text(
                'correspond to?',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
