import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../../engines/figure_sequences/figure_sequences_types.dart';
import '../../engines/latin_squares/latin_squares_types.dart';
import '../../engines/subject_module/subject_module_types.dart';
import '../../models/platform_module.dart';
import '../../theme/app_colors.dart';
import '../../utils/url_helper.dart';
import '../widgets/figure_matrix_widget.dart';
import '../widgets/subject_diagram_widget.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({
    super.key,
    required this.onOpenModule,
    required this.onOpenExam,
    required this.onOpenGuide,
    required this.onOpenFeedback,
  });

  final ValueChanged<String> onOpenModule;
  final VoidCallback onOpenExam;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenFeedback;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  String? _openInfoId;

  static const _guarantees = [
    'Completely free',
    'No sign-up',
    'Zero user data stored',
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Hero section
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Free dMAT Core practice and 90-minute mock exams.',
                style: TextStyle(
                  fontSize: 26,
                  height: 1.18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.4,
                  color: AppColors.foreground,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Untimed practice sets and timed drills right on your device.',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton(
                    onPressed: widget.onOpenExam,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Start 90-Min Mock Exam  ->',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: widget.onOpenGuide,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.foreground,
                      side: const BorderSide(color: AppColors.borderStrong),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Exam Guide',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _guarantees
                    .map(
                      (item) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentSoft,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.accentBorder),
                        ),
                        child: Text(
                          '✓  $item',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
              _HeroPreviewCard(onOpenModule: widget.onOpenModule),
            ],
          ),
        ),

        // Modules section
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Modules',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.foreground,
                    ),
                  ),
                  Text(
                    'Tap i for details',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderStrong),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ...platformModules.map(
                      (mod) => _buildModuleRow(
                        id: mod.id,
                        title: mod.title,
                        meta: mod.meta,
                        description: mod.shortDescription,
                        actionLabel: 'Practice',
                        isExamAction: false,
                        onAction: () => widget.onOpenModule(mod.id),
                        showBottomBorder: true,
                      ),
                    ),
                    _buildModuleRow(
                      id: 'core-mock-exam',
                      title: 'Core Mock Exam',
                      meta: '60 questions · 90 min',
                      description:
                          'Timed simulation combining all three Core sections on one 90-minute countdown with section-wise results.',
                      actionLabel: 'Start Exam',
                      isExamAction: true,
                      onAction: widget.onOpenExam,
                      showBottomBorder: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              const Text(
                'Completely free with no sign-up and no server-side user tracking.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _inlineLink('Guide & FAQ', widget.onOpenGuide, accent: true),
                  _inlineLink('Feedback', widget.onOpenFeedback),
                  _inlineLink(
                    'Privacy Policy ↗',
                    () => openExternalUrl(context, AppLinks.privacyUrl),
                  ),
                  _inlineLink(
                    'Terms ↗',
                    () => openExternalUrl(context, AppLinks.termsUrl),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _inlineLink(
    String label,
    VoidCallback onTap, {
    bool accent = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: accent ? AppColors.accent : AppColors.foreground,
        ),
      ),
    );
  }

  Widget _buildModuleRow({
    required String id,
    required String title,
    required String meta,
    required String description,
    required String actionLabel,
    required bool isExamAction,
    required VoidCallback onAction,
    required bool showBottomBorder,
  }) {
    final isOpen = _openInfoId == id;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: showBottomBorder
            ? const Border(bottom: BorderSide(color: AppColors.border))
            : null,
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
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.foreground,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => setState(
                            () => _openInfoId = isOpen ? null : id,
                          ),
                          child: Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isOpen
                                  ? AppColors.accent
                                  : AppColors.surfaceMuted,
                              border: Border.all(
                                color: isOpen
                                    ? AppColors.accent
                                    : AppColors.borderStrong,
                              ),
                            ),
                            child: Text(
                              'i',
                              style: TextStyle(
                                fontFamily: 'serif',
                                fontStyle: FontStyle.italic,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isOpen ? Colors.white : AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      meta,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isExamAction ? AppColors.foreground : AppColors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                child: Text(
                  '$actionLabel ->',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          if (isOpen) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeroPreviewCard extends StatefulWidget {
  const _HeroPreviewCard({required this.onOpenModule});
  final ValueChanged<String> onOpenModule;

  @override
  State<_HeroPreviewCard> createState() => _HeroPreviewCardState();
}

class _HeroPreviewCardState extends State<_HeroPreviewCard> {
  int _activeIndex = 0;
  bool _paused = false;
  Timer? _timer;

  static const _sections = [
    (
      id: 'figure-sequences',
      title: 'Figure Sequences',
      shortLabel: 'Figures',
      meta: '4x4 · 2 missing',
    ),
    (
      id: 'mathematical-equations',
      title: 'Mathematical Equations',
      shortLabel: 'Maths',
      meta: 'A-C · 1-20',
    ),
    (
      id: 'latin-squares',
      title: 'Latin Squares',
      shortLabel: 'Latin',
      meta: '5x5 · A-E',
    ),
    (
      id: 'subject-module',
      title: 'Subject Module',
      shortLabel: 'Subject',
      meta: '5 STEM fields · a-d',
    ),
  ];

  static const List<MatrixSpec> _sampleFigures = [
    MatrixSpec(figures: [
      MatrixFigure(
          shape: MatrixShape.triangle,
          color: MatrixColor.pink,
          row: 1,
          col: 0,
          angle: 90),
      MatrixFigure(
          shape: MatrixShape.circle,
          color: MatrixColor.black,
          row: 3,
          col: 3,
          angle: 0),
    ]),
    MatrixSpec(figures: [
      MatrixFigure(
          shape: MatrixShape.triangle,
          color: MatrixColor.yellow,
          row: 1,
          col: 1,
          angle: 180),
      MatrixFigure(
          shape: MatrixShape.circle,
          color: MatrixColor.green,
          row: 3,
          col: 2,
          angle: 0),
    ]),
    MatrixSpec(figures: [
      MatrixFigure(
          shape: MatrixShape.triangle,
          color: MatrixColor.pink,
          row: 1,
          col: 2,
          angle: 270),
      MatrixFigure(
          shape: MatrixShape.circle,
          color: MatrixColor.black,
          row: 3,
          col: 1,
          angle: 0),
    ]),
    MatrixSpec(figures: [
      MatrixFigure(
          shape: MatrixShape.triangle,
          color: MatrixColor.yellow,
          row: 1,
          col: 3,
          angle: 0),
      MatrixFigure(
          shape: MatrixShape.circle,
          color: MatrixColor.green,
          row: 3,
          col: 0,
          angle: 0),
    ]),
  ];

  static const List<List<String?>> _sampleLatinGrid = [
    ['A', null, 'C', null, 'E'],
    [null, 'C', null, 'E', null],
    ['C', 'D', null, null, 'B'],
    [null, null, 'A', null, 'C'],
    [null, 'A', null, 'C', null],
  ];

  static const SubjectDiagramSpec _sampleCircuit = SubjectDiagramSpec(
    kind: 'circuit_parallel',
    resistors: [30, 60],
  );

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 3800), (_) {
      if (!_paused && mounted) {
        setState(() {
          _activeIndex = (_activeIndex + 1) % _sections.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _sections[_activeIndex];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () => widget.onOpenModule(current.id),
                child: Text(
                  '${_activeIndex + 1}. ${current.title}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.foreground,
                  ),
                ),
              ),
              Text(
                current.meta,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          SizedBox(
            height: 205,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: KeyedSubtree(
                key: ValueKey(current.id),
                child: _buildPreviewContent(current.id),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_sections.length, (idx) {
              final sec = _sections[idx];
              final active = idx == _activeIndex;
              return Expanded(
                child: Padding(
                  padding:
                      EdgeInsets.only(right: idx == _sections.length - 1 ? 0 : 6),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _paused = true;
                        _activeIndex = idx;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? AppColors.accentSoft : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: active
                              ? AppColors.accentBorder
                              : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        '${idx + 1}. ${sec.shortLabel}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                          color: active ? AppColors.accent : AppColors.muted,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewContent(String id) {
    if (id == 'figure-sequences') {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: List.generate(11, (i) {
              if (i.isOdd) return const SizedBox(width: 5);
              final idx = i ~/ 2;
              if (idx < _sampleFigures.length) {
                return Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: FigureMatrixWidget(matrix: _sampleFigures[idx]),
                  ),
                );
              }
              final label = idx == 4 ? 'Img 1' : 'Img 2';
              return Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.accentSoft.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.accentBorder),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          '?',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Row(
            children: [1, 2, 3].map((n) {
              final active = n == 2;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: n == 3 ? 0 : 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    decoration: BoxDecoration(
                      color: active ? AppColors.accentSoft : AppColors.background,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: active ? AppColors.accent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      'Matrix $n',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active ? AppColors.accent : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    }

    if (id == 'mathematical-equations') {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '3 × C = A',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        color: AppColors.foreground,
                      ),
                    ),
                    Text('(1)', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                  ],
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '2 × B = 4 × C',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        color: AppColors.foreground,
                      ),
                    ),
                    Text('(2)', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                  ],
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'A + B + C = 18',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        color: AppColors.foreground,
                      ),
                    ),
                    Text('(3)', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.accentSoft.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.accentBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Find C:',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.foreground,
                  ),
                ),
                Row(
                  children: [2, 3, 4, 6, 9].map((val) {
                    final active = val == 3;
                    return Container(
                      width: 26,
                      height: 26,
                      margin: const EdgeInsets.only(left: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: active ? AppColors.accent : AppColors.surface,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: active ? AppColors.accent : AppColors.border,
                        ),
                      ),
                      child: Text(
                        '$val',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColors.foreground,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (id == 'latin-squares') {
      return Center(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderStrong),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(latinGridSize, (r) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(latinGridSize, (c) {
                  final cell = _sampleLatinGrid[r][c];
                  final isTarget = r == 2 && c == 2;
                  return Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isTarget
                          ? AppColors.dangerSoft
                          : cell != null
                              ? AppColors.surface
                              : AppColors.surfaceMuted.withValues(alpha: 0.6),
                      border: isTarget
                          ? Border.all(color: AppColors.danger, width: 1.8)
                          : Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: Text(
                      isTarget ? '?' : (cell ?? ''),
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isTarget ? AppColors.danger : AppColors.foreground,
                      ),
                    ),
                  );
                }),
              );
            }),
          ),
        ),
      );
    }

    // subject-module
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SubjectDiagramWidget(spec: _sampleCircuit, compact: true),
        const SizedBox(height: 10),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Total parallel resistance R_eq of 30 Ω and 60 Ω:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.foreground,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: const [
            ('a)', '15 Ω', false),
            ('b)', '20 Ω', true),
            ('c)', '45 Ω', false),
            ('d)', '90 Ω', false),
          ].map((opt) {
            return Expanded(
              child: Container(
                margin: EdgeInsets.only(right: opt.$1 == 'd)' ? 0 : 5),
                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
                decoration: BoxDecoration(
                  color: opt.$3 ? AppColors.accentSoft : AppColors.background,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: opt.$3 ? AppColors.accent : AppColors.border,
                  ),
                ),
                child: Text(
                  '${opt.$1} ${opt.$2}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    fontWeight: opt.$3 ? FontWeight.w700 : FontWeight.w500,
                    color: opt.$3 ? AppColors.accent : AppColors.muted,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
