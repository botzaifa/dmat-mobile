import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/platform_module.dart';
import '../../services/storage_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/url_helper.dart';
import '../widgets/brand_mark.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.storage,
    required this.onOpenGuide,
    required this.onOpenFeedback,
  });

  final StorageService storage;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenFeedback;

  static const _timedPresets = [10, 15, 20, 25, 30];

  Future<void> _confirmClear(
    BuildContext context, {
    required String title,
    required String message,
    required Future<void> Function() action,
    required String doneMessage,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        content: Text(
          message,
          style: const TextStyle(
            fontSize: 14,
            height: 1.45,
            color: AppColors.muted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.muted),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await action();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(doneMessage)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storage,
      builder: (context, _) {
        final fsCount = storage.getSeenFigureSignatures().length;
        final meCount = storage.getSeenMathSignatures().length;
        final lsCount = storage.getSeenLatinSignatures().length;
        final smCount = storage.getSeenSubjectSignatures().length;
        final examCount = storage.getExamHistory().length;
        final totalItems = fsCount + meCount + lsCount + smCount + examCount;
        final haptics = storage.hapticsEnabled;
        final defaultMinutes = storage.defaultTimedMinutes;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: AppColors.foreground,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Manage study preferences, resources, local data, and links.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 20),

            // Study Preferences
            _sectionCard(
              title: 'Study Preferences',
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Default timed practice duration',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Used as the starting timer for Core module timed drills.',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _timedPresets.map((mins) {
                      final selected = mins == defaultMinutes;
                      return ChoiceChip(
                        label: Text('$mins min'),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppColors.accentSoft,
                        backgroundColor: AppColors.surfaceMuted,
                        side: BorderSide(
                          color: selected
                              ? AppColors.accent
                              : AppColors.border,
                        ),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w500,
                          color: selected
                              ? AppColors.accent
                              : AppColors.foreground,
                        ),
                        onSelected: (_) {
                          if (haptics) HapticFeedback.selectionClick();
                          storage.setDefaultTimedMinutes(mins);
                        },
                      );
                    }).toList(),
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                SwitchListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  title: const Text(
                    'Haptic feedback',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  subtitle: const Text(
                    'Subtle vibration when switching tabs and options.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                  activeThumbColor: AppColors.accent,
                  activeTrackColor: AppColors.accentBorder,
                  value: haptics,
                  onChanged: (val) {
                    storage.setHapticsEnabled(val);
                    if (val) HapticFeedback.selectionClick();
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Resources & Support
            _sectionCard(
              title: 'Resources & Support',
              children: [
                _actionTile(
                  icon: Icons.menu_book_outlined,
                  title: 'Preparation Guide & FAQ',
                  subtitle: 'Exam structure, strategies, and common questions',
                  trailing: Icons.chevron_right_rounded,
                  onTap: onOpenGuide,
                ),
                const Divider(height: 1, color: AppColors.border),
                _actionTile(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Feedback & Bug Reports',
                  subtitle: 'Send suggestions or report a question issue',
                  trailing: Icons.chevron_right_rounded,
                  onTap: onOpenFeedback,
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Local Data & Storage
            _sectionCard(
              title: 'Local Data & Progress',
              subtitle:
                  'Everything is stored on this device only. No account or cloud sync is used.',
              children: [
                _dataRow(
                  context,
                  label: '1. Figure Sequences',
                  countText: '$fsCount seen',
                  enabled: fsCount > 0 || storage.getActiveFigureSession() != null,
                  onClear: () => _confirmClear(
                    context,
                    title: 'Clear Figure Sequences data?',
                    message:
                        'This deletes your seen Figure Sequences signatures, active session, and session history on this device.',
                    action: storage.clearFigureLocalData,
                    doneMessage: 'Figure Sequences local data cleared.',
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                _dataRow(
                  context,
                  label: '2. Mathematical Equations',
                  countText: '$meCount seen',
                  enabled: meCount > 0 || storage.getActiveMathSession() != null,
                  onClear: () => _confirmClear(
                    context,
                    title: 'Clear Mathematical Equations data?',
                    message:
                        'This deletes your seen Mathematical Equations signatures, active session, and session history on this device.',
                    action: storage.clearMathLocalData,
                    doneMessage: 'Mathematical Equations local data cleared.',
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                _dataRow(
                  context,
                  label: '3. Latin Squares',
                  countText: '$lsCount seen',
                  enabled: lsCount > 0 || storage.getActiveLatinSession() != null,
                  onClear: () => _confirmClear(
                    context,
                    title: 'Clear Latin Squares data?',
                    message:
                        'This deletes your seen Latin Squares signatures, active session, and session history on this device.',
                    action: storage.clearLatinLocalData,
                    doneMessage: 'Latin Squares local data cleared.',
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                _dataRow(
                  context,
                  label: '4. Subject Module',
                  countText: '$smCount seen',
                  enabled:
                      smCount > 0 || storage.getActiveSubjectSession() != null,
                  onClear: () => _confirmClear(
                    context,
                    title: 'Clear Subject Module data?',
                    message:
                        'This deletes your seen Subject Module items, active session, and session history on this device.',
                    action: storage.clearSubjectLocalData,
                    doneMessage: 'Subject Module local data cleared.',
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                _dataRow(
                  context,
                  label: 'Mock Exam History',
                  countText: examCount == 1 ? '1 attempt' : '$examCount attempts',
                  enabled: examCount > 0,
                  onClear: () => _confirmClear(
                    context,
                    title: 'Clear Mock Exam history?',
                    message:
                        'This deletes all saved mock examination and timed drill score summaries on this device.',
                    action: storage.clearExamHistory,
                    doneMessage: 'Mock exam history cleared.',
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: OutlinedButton.icon(
                    onPressed: totalItems > 0 ||
                            storage.getActiveMockExamSession() != null ||
                            storage.getActiveFullExamFlow() != null
                        ? () => _confirmClear(
                              context,
                              title: 'Reset all local progress?',
                              message:
                                  'This removes all active sessions, seen question signatures, and score history across every module. Your preferences stay intact.',
                              action: storage.clearAllLocalData,
                              doneMessage: 'All local progress reset.',
                            )
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      disabledForegroundColor: AppColors.borderStrong,
                      side: BorderSide(
                        color: totalItems > 0
                            ? AppColors.dangerBorder
                            : AppColors.border,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text(
                      'Reset All Local Progress',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Legal & External Links
            _sectionCard(
              title: 'Legal & Links',
              children: [
                _actionTile(
                  icon: Icons.public_rounded,
                  title: 'Open Web Platform',
                  subtitle: 'dmat.botzaifa.com',
                  trailing: Icons.open_in_new_rounded,
                  onTap: () => openExternalUrl(context, AppLinks.baseUrl),
                ),
                const Divider(height: 1, color: AppColors.border),
                _actionTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  subtitle: 'dmat.botzaifa.com/privacy',
                  trailing: Icons.open_in_new_rounded,
                  onTap: () => openExternalUrl(context, AppLinks.privacyUrl),
                ),
                const Divider(height: 1, color: AppColors.border),
                _actionTile(
                  icon: Icons.description_outlined,
                  title: 'Terms & Conditions',
                  subtitle: 'dmat.botzaifa.com/terms',
                  trailing: Icons.open_in_new_rounded,
                  onTap: () => openExternalUrl(context, AppLinks.termsUrl),
                ),
                const Divider(height: 1, color: AppColors.border),
                _actionTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Developer: Huzaifa Khan',
                  subtitle: 'botzaifa.com',
                  trailing: Icons.open_in_new_rounded,
                  onTap: () =>
                      openExternalUrl(context, AppLinks.developerWebsite),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // About
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  BrandMark(size: 42),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'dMAT Practice · v1.0.0',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Completely free · No sign-up · Zero user data stored',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Developed by Huzaifa Khan (botzaifa.com)',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionCard({
    required String title,
    String? subtitle,
    required List<Widget> children,
  }) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 14, 16, subtitle != null ? 10 : 8),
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
                if (subtitle != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),
          ...children,
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required IconData trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: AppColors.accent, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.foreground,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: AppColors.muted),
      ),
      trailing: Icon(trailing, size: 18, color: AppColors.muted),
      onTap: onTap,
    );
  }

  Widget _dataRow(
    BuildContext context, {
    required String label,
    required String countText,
    required bool enabled,
    required VoidCallback onClear,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
                Text(
                  countText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: enabled ? onClear : null,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
              disabledForegroundColor: AppColors.borderStrong,
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text(
              'Clear',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
