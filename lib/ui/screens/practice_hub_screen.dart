import 'package:material_ui/material_ui.dart';

import '../../models/platform_module.dart';
import '../../services/storage_service.dart';
import '../../theme/app_colors.dart';

class PracticeHubScreen extends StatelessWidget {
  const PracticeHubScreen({
    super.key,
    required this.storage,
    required this.onOpenModule,
    required this.onOpenExam,
  });

  final StorageService storage;
  final ValueChanged<String> onOpenModule;
  final VoidCallback onOpenExam;

  bool _hasActiveSession(String moduleId) {
    switch (moduleId) {
      case 'figure-sequences':
        return storage.getActiveFigureSession() != null;
      case 'mathematical-equations':
        return storage.getActiveMathSession() != null;
      case 'latin-squares':
        return storage.getActiveLatinSession() != null;
      case 'subject-module':
        return storage.getActiveSubjectSession() != null;
      default:
        return false;
    }
  }

  int _seenCount(String moduleId) {
    switch (moduleId) {
      case 'figure-sequences':
        return storage.getSeenFigureSignatures().length;
      case 'mathematical-equations':
        return storage.getSeenMathSignatures().length;
      case 'latin-squares':
        return storage.getSeenLatinSignatures().length;
      case 'subject-module':
        return storage.getSeenSubjectSignatures().length;
      default:
        return 0;
    }
  }

  IconData _moduleIcon(String moduleId) {
    switch (moduleId) {
      case 'figure-sequences':
        return Icons.grid_view_rounded;
      case 'mathematical-equations':
        return Icons.calculate_outlined;
      case 'latin-squares':
        return Icons.apps_rounded;
      case 'subject-module':
        return Icons.science_outlined;
      default:
        return Icons.school_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: storage,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
          children: [
            const Text(
              'Practice Modules',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.foreground,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Select a module for untimed study with instant step-by-step explanations or custom timed drills.',
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 18),
            ...List.generate(platformModules.length, (idx) {
              final mod = platformModules[idx];
              final hasActive = _hasActiveSession(mod.id);
              final seen = _seenCount(mod.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => onOpenModule(mod.id),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: hasActive
                            ? AppColors.accentBorder
                            : AppColors.borderStrong,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.accentSoft,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.accentBorder),
                              ),
                              child: Icon(
                                _moduleIcon(mod.id),
                                size: 20,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${idx + 1}. ${mod.title}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.foreground,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    mod.category,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasActive)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accentSoft,
                                  borderRadius: BorderRadius.circular(6),
                                  border:
                                      Border.all(color: AppColors.accentBorder),
                                ),
                                child: const Text(
                                  'In Progress',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.accent,
                                  ),
                                ),
                              )
                            else
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.muted,
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          mod.shortDescription,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.45,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _metaTag(mod.questionFormat),
                            _metaTag(mod.sessionLengthLabel),
                            if (seen > 0) _metaTag('$seen completed locally'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accentSoft.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.accentBorder),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ready for a full timed run?',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Launch the 90-minute Core Mock, Subject Mock, or Full dMAT Exam.',
                          style: TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: onOpenExam,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.foreground,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Mock Exam'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _metaTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 10.5,
          color: AppColors.muted,
        ),
      ),
    );
  }
}
