import 'package:material_ui/material_ui.dart';

import '../../models/platform_module.dart';
import '../../theme/app_colors.dart';

class TimedModeControlsWidget extends StatelessWidget {
  const TimedModeControlsWidget({
    super.key,
    required this.mode,
    required this.onModeChange,
    required this.durationMinutes,
    required this.onDurationChange,
    this.presets = const [10, 15, 20, 25, 30],
    this.durationNote =
        'Choose a custom time limit for this 20-question drill (not an official dMAT section limit).',
  });

  final PracticeModeChoice mode;
  final ValueChanged<PracticeModeChoice> onModeChange;
  final int durationMinutes;
  final ValueChanged<int> onDurationChange;
  final List<int> presets;
  final String durationNote;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Practice Mode',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _modeCard(
                selected: mode == PracticeModeChoice.untimed,
                title: 'Untimed Practice',
                subtitle:
                    'No time limit · Immediate feedback & step-by-step explanations.',
                onTap: () => onModeChange(PracticeModeChoice.untimed),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _modeCard(
                selected: mode == PracticeModeChoice.timed,
                title: 'Timed Practice',
                subtitle:
                    'Custom countdown · Navigate & mark · Results on submission.',
                onTap: () => onModeChange(PracticeModeChoice.timed),
              ),
            ),
          ],
        ),
        if (mode == PracticeModeChoice.timed) ...[
          const SizedBox(height: 12),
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
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Configure Practice Duration',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.accentBorder),
                      ),
                      child: Text(
                        '$durationMinutes min',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  durationNote,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: presets.map((mins) {
                    final active = durationMinutes == mins;
                    return InkWell(
                      onTap: () => onDurationChange(mins),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: active ? AppColors.accent : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: active
                                ? AppColors.accent
                                : AppColors.borderStrong,
                          ),
                        ),
                        child: Text(
                          '$mins min',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : AppColors.foreground,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Custom:',
                      style: TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                    Expanded(
                      child: Slider(
                        value: durationMinutes.clamp(1, 90).toDouble(),
                        min: 1,
                        max: 90,
                        divisions: 89,
                        activeColor: AppColors.accent,
                        onChanged: (v) => onDurationChange(v.round()),
                      ),
                    ),
                    Text(
                      '$durationMinutes m',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _modeCard({
    required bool selected,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accentSoft.withValues(alpha: 0.6)
              : AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.foreground,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.35,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
