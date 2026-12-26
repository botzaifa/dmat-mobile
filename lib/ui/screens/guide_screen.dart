import 'package:material_ui/material_ui.dart';

import '../../models/platform_module.dart';
import '../../theme/app_colors.dart';
import '../../utils/url_helper.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({
    super.key,
    required this.onOpenModule,
    required this.onOpenExam,
    required this.onOpenFeedback,
  });

  final ValueChanged<String> onOpenModule;
  final VoidCallback onOpenExam;
  final VoidCallback onOpenFeedback;

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  int? _openFaqIdx = 0;

  static const _faqItems = [
    (
      q: 'What sections are in the dMAT Core Module?',
      a: 'The dMAT Core Module evaluates general analytical and quantitative reasoning across three sections: Figure Sequences, Mathematical Equations, and Latin Squares. The official Core Module has an overall duration of 90 minutes shared across its sections.',
    ),
    (
      q: 'What is the dMAT Subject Module?',
      a: 'Alongside the 90-minute Core Module, the dMAT includes a 90-minute Subject Module taken after a 30-minute break. In the official preparatory materials, it covers multidisciplinary Basic Tasks and specialized Advanced Tasks across Chemistry, Physics, Computer Science, Electrical Engineering, and Mechanical Engineering with 4 answer options (a-d).',
    ),
    (
      q: 'Are the practice questions static or dynamically generated?',
      a: 'All questions on dMAT Practice are generated programmatically on your device and mathematically verified rather than pulled from a small fixed list. Your app remembers previously seen questions locally so consecutive 20-question sets and mock exams remain fresh.',
    ),
    (
      q: 'What is the difference between Untimed Practice, Timed Practice, and the Mock Examination?',
      a: 'Untimed Practice gives immediate feedback and step-by-step explanations after every question. Timed Practice lets you configure your own countdown duration for a module drill and withholds solutions until submission. The Mock Examinations simulate the 90-minute Core Module, 90-minute Subject Module, or Full Examination with a 30-minute break.',
    ),
    (
      q: 'Do I need an account to use dMAT Practice?',
      a: 'No. dMAT Practice runs completely on your device without accounts or sign-in. Active sessions, seen question signatures, and past scores are stored locally on your device.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
      children: [
        const Text(
          'dMAT Preparation Guide & FAQ',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'A practical overview of the Digital Master Test (dMAT) structure, Core and Subject Module formats, and how to combine untimed drills, timed sets, and mock examinations.',
          style: TextStyle(fontSize: 13.5, height: 1.5, color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        const Text(
          'dMAT Examination Structure',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 12),

        // Core Module card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Core Module',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  Text(
                    '90 min · Live',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Assesses cross-disciplinary reasoning across three sections sharing one 90-minute timeframe:',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 10),
              _moduleBullet(
                'Figure Sequences',
                '4 given + 2 missing 4x4 coloured matrices with movement, acceleration, rotation, and color rules.',
                () => widget.onOpenModule('figure-sequences'),
              ),
              const SizedBox(height: 8),
              _moduleBullet(
                'Mathematical Equations',
                'Integer systems (A-D from 1 to 20) solved by substitution and elimination.',
                () => widget.onOpenModule('mathematical-equations'),
              ),
              const SizedBox(height: 8),
              _moduleBullet(
                'Latin Squares',
                '5x5 symbolic deduction (A-E) with α-ε / 1-5 step paths.',
                () => widget.onOpenModule('latin-squares'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Subject Module card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderStrong),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subject Module',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  Text(
                    '90 min · Live',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Assesses bachelor-level subject knowledge and scientific reading across passage-plus-diagram tasks (options a-d), taken after a 30-minute break:',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 10),
              _moduleBullet(
                'Basic Tasks',
                'Foundational tasks across Chemistry, Physics, Computer Science, Electrical Engineering, and Mechanical Engineering.',
                () => widget.onOpenModule('subject-module'),
              ),
              const SizedBox(height: 8),
              _moduleBullet(
                'Advanced Tasks',
                'Specialized tasks per chosen discipline, including circuits, spectroscopy, logic gates, eigenvalues, and thermodynamics.',
                () => widget.onOpenModule('subject-module'),
              ),
              const SizedBox(height: 10),
              const Text(
                'Note: during the official exam, written notes are not permitted and unanswered questions should be guessed.',
                style: TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Recommended Preparation Workflow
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
                'Recommended Preparation Workflow',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 14),
              _workflowStep(
                '1.',
                'Build Accuracy Untimed',
                'Start with Easy and Medium untimed sets in each module to master deduction patterns and review step-by-step solutions immediately.',
              ),
              const SizedBox(height: 12),
              _workflowStep(
                '2.',
                'Add Custom Timed Drills',
                'Switch to Timed Practice inside any module to practice pacing, marking uncertain questions, and withholding solutions until submission.',
              ),
              const SizedBox(height: 12),
              _workflowStep(
                '3.',
                'Take 90-Min Mock Exams',
                'Simulate full Core or Subject Module endurance on a single 90-minute clock and track section-wise accuracy over time.',
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton(
                    onPressed: widget.onOpenExam,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Open 90-Min Mock Exam ->'),
                  ),
                  GestureDetector(
                    onTap: widget.onOpenFeedback,
                    child: const Text(
                      'Missing something? Send feedback ->',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // FAQ Accordion
        const Text(
          'Frequently Asked Questions',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: List.generate(_faqItems.length, (idx) {
              final item = _faqItems[idx];
              final isOpen = _openFaqIdx == idx;
              final isLast = idx == _faqItems.length - 1;
              return Container(
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : const Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: InkWell(
                  onTap: () =>
                      setState(() => _openFaqIdx = isOpen ? null : idx),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.q,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.foreground,
                                ),
                              ),
                            ),
                            Icon(
                              isOpen
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              color: AppColors.muted,
                            ),
                          ],
                        ),
                        if (isOpen) ...[
                          const SizedBox(height: 8),
                          Text(
                            item.a,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.5,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 16),

        // External Legal & Web Links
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
                'Legal & Web Portal',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _extLink(
                    context,
                    'Privacy Policy ↗',
                    AppLinks.privacyUrl,
                  ),
                  _extLink(
                    context,
                    'Terms & Conditions ↗',
                    AppLinks.termsUrl,
                  ),
                  _extLink(
                    context,
                    'dmat.botzaifa.com ↗',
                    AppLinks.baseUrl,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _moduleBullet(String title, String desc, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: RichText(
        text: TextSpan(
          style: const TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.muted,
          ),
          children: [
            TextSpan(
              text: title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
            TextSpan(text: ': $desc'),
          ],
        ),
      ),
    );
  }

  Widget _workflowStep(String numLabel, String title, String desc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          numLabel,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.foreground,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          desc,
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.45,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }

  Widget _extLink(BuildContext context, String label, String url) {
    return GestureDetector(
      onTap: () => openExternalUrl(context, url),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.accent,
        ),
      ),
    );
  }
}
