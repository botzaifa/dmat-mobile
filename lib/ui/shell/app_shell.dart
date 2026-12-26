import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/storage_service.dart';
import '../../theme/app_colors.dart';
import '../screens/exam_workspace_screen.dart';
import '../screens/feedback_screen.dart';
import '../screens/guide_screen.dart';
import '../screens/overview_screen.dart';
import '../screens/practice/figure_sequences_screen.dart';
import '../screens/practice/latin_squares_screen.dart';
import '../screens/practice/math_equations_screen.dart';
import '../screens/practice/subject_module_screen.dart';
import '../screens/practice_hub_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/brand_mark.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.storage});
  final StorageService storage;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tabIndex = 0;
  bool _barsVisible = true;
  double _scrollDeltaAccum = 0;

  void _selectTab(int idx) {
    if (widget.storage.hapticsEnabled && idx != _tabIndex) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _tabIndex = idx;
      _barsVisible = true;
      _scrollDeltaAccum = 0;
    });
  }

  void _openModule(String moduleId) {
    Widget page;
    switch (moduleId) {
      case 'figure-sequences':
        page = FigureSequencesScreen(
          storage: widget.storage,
          onOpenFeedback: _openFeedback,
        );
        break;
      case 'mathematical-equations':
        page = MathEquationsScreen(
          storage: widget.storage,
          onOpenFeedback: _openFeedback,
        );
        break;
      case 'latin-squares':
        page = LatinSquaresScreen(
          storage: widget.storage,
          onOpenFeedback: _openFeedback,
        );
        break;
      case 'subject-module':
        page = SubjectModuleScreen(
          storage: widget.storage,
          onOpenFeedback: _openFeedback,
        );
        break;
      default:
        return;
    }

    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _openGuide() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => Scaffold(
          appBar: AppBar(
            title: const Text('Guide & FAQ'),
          ),
          body: SafeArea(
            top: false,
            child: GuideScreen(
              onOpenModule: (moduleId) {
                Navigator.of(ctx).pop();
                _openModule(moduleId);
              },
              onOpenExam: () {
                Navigator.of(ctx).pop();
                _selectTab(2);
              },
              onOpenFeedback: () {
                Navigator.of(ctx).pop();
                _openFeedback();
              },
            ),
          ),
        ),
      ),
    );
  }

  void _openFeedback() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            title: const Text('Feedback'),
          ),
          body: const SafeArea(
            top: false,
            child: FeedbackScreen(),
          ),
        ),
      ),
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    // Ignore tiny nested scroll views like code blocks or modal sheets
    if (notification.depth > 1) return false;

    final pixels = notification.metrics.pixels;
    final maxExtent = notification.metrics.maxScrollExtent;

    // Short non-scrollable or top-of-page views always show bars
    if (maxExtent <= 24 || pixels <= 8) {
      _scrollDeltaAccum = 0;
      if (!_barsVisible) {
        setState(() => _barsVisible = true);
      }
      return false;
    }

    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta;
      if (delta == null || delta == 0) return false;

      // Reset accumulator on direction reversal
      if ((delta > 0 && _scrollDeltaAccum < 0) ||
          (delta < 0 && _scrollDeltaAccum > 0)) {
        _scrollDeltaAccum = 0;
      }
      _scrollDeltaAccum += delta;

      if (_scrollDeltaAccum > 18 && _barsVisible) {
        setState(() => _barsVisible = false);
        _scrollDeltaAccum = 0;
      } else if (_scrollDeltaAccum < -10 && !_barsVisible) {
        setState(() => _barsVisible = true);
        _scrollDeltaAccum = 0;
      }
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    final pages = [
      OverviewScreen(
        onOpenModule: _openModule,
        onOpenExam: () => _selectTab(2),
        onOpenGuide: _openGuide,
        onOpenFeedback: _openFeedback,
      ),
      PracticeHubScreen(
        storage: widget.storage,
        onOpenModule: _openModule,
        onOpenExam: () => _selectTab(2),
      ),
      ExamWorkspaceScreen(
        storage: widget.storage,
        onOpenModule: _openModule,
        onOpenGuide: _openGuide,
        onOpenFeedback: _openFeedback,
        onOpenHome: () => _selectTab(0),
      ),
      SettingsScreen(
        storage: widget.storage,
        onOpenGuide: _openGuide,
        onOpenFeedback: _openFeedback,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Keep status bar background clean when top bar collapses
          Container(
            height: topInset,
            color: _barsVisible ? AppColors.surface : AppColors.background,
          ),
          // Animated collapsible top bar
          ClipRect(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.bottomCenter,
              heightFactor: _barsVisible ? 1.0 : 0.0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _barsVisible ? 1.0 : 0.0,
                child: Container(
                  height: 56,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      bottom: BorderSide(color: AppColors.border, width: 1),
                    ),
                  ),
                  child: const Row(
                    children: [
                      BrandMark(size: 30),
                      SizedBox(width: 10),
                      Text(
                        'dMAT Practice',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          color: AppColors.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Main body expands to occupy the full viewport when bars hide
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              removeBottom: true,
              child: NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: IndexedStack(
                  index: _tabIndex,
                  children: pages,
                ),
              ),
            ),
          ),
          // Animated collapsible bottom navbar
          ClipRect(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              heightFactor: _barsVisible ? 1.0 : 0.0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _barsVisible ? 1.0 : 0.0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.border, width: 1),
                    ),
                  ),
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    child: NavigationBar(
                      height: 58,
                      selectedIndex: _tabIndex,
                      onDestinationSelected: _selectTab,
                      labelBehavior:
                          NavigationDestinationLabelBehavior.alwaysHide,
                      destinations: const [
                        NavigationDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: 'Home',
                          tooltip: 'Home',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.grid_view_outlined),
                          selectedIcon: Icon(Icons.grid_view_rounded),
                          label: 'Practice',
                          tooltip: 'Practice Modules',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.timer_outlined),
                          selectedIcon: Icon(Icons.timer_rounded),
                          label: 'Mock',
                          tooltip: 'Mock Examinations',
                        ),
                        NavigationDestination(
                          icon: Icon(Icons.settings_outlined),
                          selectedIcon: Icon(Icons.settings_rounded),
                          label: 'Settings',
                          tooltip: 'Settings',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Keep system navigation bar inset clean when bottom bar collapses
          Container(
            height: bottomInset,
            color: _barsVisible ? AppColors.surface : AppColors.background,
          ),
        ],
      ),
    );
  }
}
