import 'package:material_ui/material_ui.dart';

import '../../models/platform_module.dart';
import '../../services/feedback_service.dart';
import '../../theme/app_colors.dart';
import '../../utils/url_helper.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String? _topic;
  bool _submitting = false;
  bool _success = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final validationErr = validateFeedback(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      topic: _topic,
      message: _msgCtrl.text,
    );
    if (validationErr != null) {
      setState(() => _error = validationErr);
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    final res = await submitFeedback(
      name: _nameCtrl.text,
      email: _emailCtrl.text,
      topic: _topic!,
      message: _msgCtrl.text,
    );

    if (!mounted) return;
    if (res.ok) {
      _nameCtrl.clear();
      _emailCtrl.clear();
      _msgCtrl.clear();
      setState(() {
        _submitting = false;
        _success = true;
        _topic = null;
      });
    } else {
      setState(() {
        _submitting = false;
        _error = res.error ?? 'Something went wrong while sending feedback.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        const Text(
          'Feedback & Bug Reports',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'If you notice an issue with a generated question, run into a layout bug, or want to suggest an improvement, leave a note here.',
          style: TextStyle(fontSize: 13.5, height: 1.5, color: AppColors.muted),
        ),
        const SizedBox(height: 18),

        // Form Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: _success
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.successSoft,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.successBorder),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppColors.success,
                          size: 26,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Feedback received',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Thank you for helping improve dMAT Practice. Your message has been sent to Huzaifa Khan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: () => setState(() => _success = false),
                        child: const Text('Send another message'),
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Send Feedback',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Spotted a question issue, missing feature, or suggestion? Let us know below.',
                      style: TextStyle(fontSize: 12.5, color: AppColors.muted),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 14),
                    const Text(
                      'Name',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameCtrl,
                      enabled: !_submitting,
                      decoration: const InputDecoration(hintText: 'Your name'),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Email',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailCtrl,
                      enabled: !_submitting,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'you@example.com',
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Topic',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...feedbackTopics.map((opt) {
                      final selected = _topic == opt;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: _submitting
                              ? null
                              : () => setState(() => _topic = opt),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.accentSoft.withValues(alpha: 0.55)
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selected
                                    ? AppColors.accent
                                    : AppColors.border,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.accent
                                          : AppColors.borderStrong,
                                      width: 2,
                                    ),
                                  ),
                                  child: selected
                                      ? Center(
                                          child: Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.accent,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  opt,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: selected
                                        ? AppColors.foreground
                                        : AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 6),
                    const Text(
                      'Message',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.foreground,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _msgCtrl,
                      enabled: !_submitting,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText:
                            'Describe what you noticed, which module you were using, or what you would like to see added...',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.dangerBorder),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _submitting ? null : _handleSubmit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        _submitting ? 'Sending...' : 'Send Feedback ->',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 16),

        // Direct Contact & Legal Links Card (opens dmat.botzaifa.com/* in browser)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Direct Contact & Legal',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'dMAT Practice is built and maintained by Huzaifa Khan (botzaifa).',
                style: TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              _linkTile(
                context,
                title: 'Privacy Policy',
                subtitle: 'dmat.botzaifa.com/privacy',
                url: AppLinks.privacyUrl,
              ),
              _linkTile(
                context,
                title: 'Terms & Conditions',
                subtitle: 'dmat.botzaifa.com/terms',
                url: AppLinks.termsUrl,
              ),
              _linkTile(
                context,
                title: 'Developer Website',
                subtitle: 'botzaifa.com',
                url: AppLinks.developerWebsite,
              ),
              _linkTile(
                context,
                title: 'Email',
                subtitle: AppLinks.feedbackRecipientEmail,
                url: 'mailto:${AppLinks.feedbackRecipientEmail}',
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _socialChip(context, 'GitHub ↗', AppLinks.developerGithub),
                  _socialChip(
                    context,
                    'LinkedIn ↗',
                    AppLinks.developerLinkedin,
                  ),
                  _socialChip(context, 'X ↗', AppLinks.developerX),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _linkTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String url,
  }) {
    return InkWell(
      onTap: () => openExternalUrl(context, url),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _socialChip(BuildContext context, String label, String url) {
    return GestureDetector(
      onTap: () => openExternalUrl(context, url),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.foreground,
        ),
      ),
    );
  }
}
