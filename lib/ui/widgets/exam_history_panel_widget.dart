import 'package:material_ui/material_ui.dart';

import '../../engines/exam/exam_timer.dart';
import '../../engines/exam/exam_types.dart';
import '../../theme/app_colors.dart';

class ExamHistoryPanelWidget extends StatelessWidget {
  const ExamHistoryPanelWidget({
    super.key,
    required this.history,
    required this.onClearHistory,
    this.title = 'Performance History',
    this.subtitle =
        'Stored locally on your device across completed timed sessions and mock examinations.',
    this.emptyMessage = 'No completed timed or mock examination attempts yet.',
  });

  final List<ExamHistorySummary> history;
  final VoidCallback onClearHistory;
  final String title;
  final String subtitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              emptyMessage,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      );
    }

    final latest = history.first;
    final previous = history.length > 1 ? history[1] : null;
    final bestAccuracy =
        history.map((h) => h.accuracy).reduce((a, b) => a > b ? a : b);
    final deltaVsPrev =
        previous != null ? latest.accuracy - previous.accuracy : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onClearHistory,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text(
                  'Clear history',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _statBox(
                  label: 'Latest',
                  value: '${latest.accuracy}%',
                  extra: deltaVsPrev != null
                      ? (deltaVsPrev > 0
                          ? '+$deltaVsPrev%'
                          : '$deltaVsPrev%')
                      : null,
                  extraColor: deltaVsPrev == null
                      ? AppColors.muted
                      : deltaVsPrev > 0
                          ? AppColors.success
                          : deltaVsPrev < 0
                              ? AppColors.danger
                              : AppColors.muted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statBox(
                  label: 'Best',
                  value: '$bestAccuracy%',
                  valueColor: AppColors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _statBox(
                  label: 'Attempts',
                  value: '${history.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          ...history.take(12).map((item) {
            final dt = DateTime.fromMillisecondsSinceEpoch(item.submittedAt);
            final dateLabel =
                '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
            return Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                      ),
                      Text(
                        '${item.accuracy}%',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$dateLabel · ${item.difficulty.label} · ${item.correctCount}/${item.totalQuestions} · ${formatElapsedReadable(item.timeTakenMs)}${item.autoSubmitted ? ' · Auto-submitted' : ''}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                  if (item.sectionPerformance.length > 1) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: item.sectionPerformance
                          .map(
                            (sec) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                '${sec.sectionTitle.split(' ').first}: ${sec.accuracy}%',
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 10.5,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _statBox({
    required String label,
    required String value,
    Color valueColor = AppColors.foreground,
    String? extra,
    Color extraColor = AppColors.muted,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
              if (extra != null) ...[
                const SizedBox(width: 4),
                Text(
                  extra,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: extraColor,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
