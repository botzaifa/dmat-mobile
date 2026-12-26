import 'package:material_ui/material_ui.dart';

import '../../engines/subject_module/subject_module_types.dart';
import '../../theme/app_colors.dart';
import 'subject_diagram_widget.dart';

class StimulusRendererWidget extends StatelessWidget {
  const StimulusRendererWidget({
    super.key,
    required this.blocks,
    this.compact = false,
  });

  final List<StimulusBlock> blocks;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final spacing = compact ? 10.0 : 14.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(blocks.length, (idx) {
        final block = blocks[idx];
        final isLast = idx == blocks.length - 1;
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : spacing),
          child: _buildBlock(block),
        );
      }),
    );
  }

  Widget _buildBlock(StimulusBlock block) {
    switch (block.kind) {
      case 'paragraph':
        return Text(
          block.text ?? '',
          style: TextStyle(
            fontSize: 14,
            height: 1.55,
            color: AppColors.foreground.withValues(alpha: 0.9),
          ),
        );

      case 'bullets':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: block.items
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 7, right: 8, left: 4),
                        child: Icon(
                          Icons.circle,
                          size: 5,
                          color: AppColors.foreground,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppColors.foreground.withValues(alpha: 0.9),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );

      case 'formula':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: block.lines
                .map(
                  (line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.foreground,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        );

      case 'code':
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              block.lines.join('\n'),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                height: 1.5,
                color: AppColors.foreground,
              ),
            ),
          ),
        );

      case 'table':
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
            color: AppColors.surface,
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: TableBorder.symmetric(
                inside: const BorderSide(color: AppColors.border, width: 0.75),
              ),
              children: [
                TableRow(
                  decoration:
                      const BoxDecoration(color: AppColors.surfaceMuted),
                  children: block.headers
                      .map(
                        (h) => Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Text(
                            h,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.foreground,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                ...block.rows.map(
                  (row) => TableRow(
                    children: row
                        .map(
                          (cell) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Text(
                              cell,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 12,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        );

      case 'diagram':
        return SubjectDiagramWidget(
          spec: block.spec!,
          compact: compact,
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
