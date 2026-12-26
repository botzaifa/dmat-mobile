import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dmat_mobile/engines/exam/exam_generator.dart';
import 'package:dmat_mobile/engines/exam/exam_grading.dart';
import 'package:dmat_mobile/engines/exam/exam_timer.dart';
import 'package:dmat_mobile/engines/exam/exam_types.dart';
import 'package:dmat_mobile/engines/figure_sequences/figure_sequences_generator.dart';
import 'package:dmat_mobile/engines/figure_sequences/figure_sequences_serialize.dart';
import 'package:dmat_mobile/engines/figure_sequences/figure_sequences_types.dart';
import 'package:dmat_mobile/engines/latin_squares/latin_squares_generator.dart';
import 'package:dmat_mobile/engines/latin_squares/latin_squares_solver.dart';
import 'package:dmat_mobile/engines/latin_squares/latin_squares_types.dart';
import 'package:dmat_mobile/engines/math_equations/math_equations_generator.dart';
import 'package:dmat_mobile/engines/math_equations/math_equations_verifier.dart';
import 'package:dmat_mobile/engines/subject_module/subject_module_generator.dart';
import 'package:dmat_mobile/engines/subject_module/subject_module_types.dart';
import 'package:dmat_mobile/main.dart';
import 'package:dmat_mobile/models/platform_module.dart';
import 'package:dmat_mobile/services/feedback_service.dart';
import 'package:dmat_mobile/services/storage_service.dart';

void main() {
  group('Latin Squares engine', () {
    test('generates valid 20-puzzle sessions across easy, medium, and hard', () {
      for (final diff in StudyDifficulty.values) {
        final puzzles = generateLatinSessionPuzzles(diff);
        expect(puzzles.length, 20);
        for (final p in puzzles) {
          final flatSol = p.solution
              .expand((r) => r)
              .map((s) => latinSymbols.indexOf(s))
              .toList();
          final flatClues = p.grid
              .expand((r) => r)
              .map((s) => s == null ? -1 : latinSymbols.indexOf(s))
              .toList();
          final targetIdx = p.target.row * latinGridSize + p.target.col;
          final expected = latinSymbols.indexOf(p.answer);

          expect(isValidCompleteLatinSquare(flatSol), isTrue);
          expect(isTargetUniquelyDetermined(flatClues, targetIdx, expected), isTrue);
        }
      }
    });
  });

  group('Figure Sequences engine', () {
    test('generates 20 non-overlapping 4x4 paired-target questions per difficulty', () {
      for (final diff in StudyDifficulty.values) {
        final questions = generateFigureSessionQuestions(diff);
        expect(questions.length, 20);
        for (final q in questions) {
          expect(q.sequence.length, 4);
          expect(q.targets.length, 2);
          expect(q.image1Options.length, 3);
          expect(q.image2Options.length, 3);
          expect(isCompleteFigurePair(q.answer), isTrue);
          for (final frame in [...q.sequence, ...q.targets]) {
            expect(hasOverlap(frame.figures), isFalse);
          }
        }
      }
    });
  });

  group('Mathematical Equations engine', () {
    test('generates 20 independently verified questions per difficulty', () {
      for (final diff in StudyDifficulty.values) {
        final questions = generateMathSessionQuestions(diff);
        expect(questions.length, 20);
        for (final q in questions) {
          expect(q.options.length, 5);
          expect(q.options.toSet().length, 5);
          for (final opt in q.options) {
            expect(opt >= 1 && opt <= 20, isTrue);
          }
          final ver = verifyQuestionIndependently(
            variables: q.variables,
            equations: q.equations,
            targetExpr: q.targetExpr,
            expectedValue: q.correctValue,
            positiveIntegersOnly: q.positiveIntegersOnly,
          );
          expect(ver.valid, isTrue, reason: ver.reason);
        }
      }
    });
  });

  group('Subject Module engine', () {
    test('all 15 unit builders generate valid stimuli and 4 options a-d', () {
      expect(allSubjectUnitBuilders.length, 15);
      for (final builder in allSubjectUnitBuilders) {
        final bundle = builder();
        expect(bundle.unit.stimulus, isNotEmpty);
        expect(bundle.questions, isNotEmpty);
        for (final q in bundle.questions) {
          expect(q.options.length, 4);
          expect(subjectOptionLabels.contains(q.answer), isTrue);
        }
      }
    });

    test('generateSubjectSessionData builds mixed 30-question mock set', () {
      final data = generateSubjectSessionData(
        tier: SubjectTierFilter.mixed,
        discipline: SubjectDisciplineFilter.all,
        targetQuestionCount: 30,
      );
      expect(data.questions.length, 30);
      expect(data.units, isNotEmpty);
    });
  });

  group('Exam engine & grading', () {
    test('wall-clock timers and Core/Subject mock generators work cleanly', () {
      expect(formatDurationClock(90 * 60 * 1000), '01:30:00');
      expect(formatDurationClock(65 * 1000), '01:05');

      final core = createCoreMockExamSession(difficulty: ExamDifficultyChoice.mixed);
      expect(core.questions.length, 60);
      expect(core.sections.length, 3);

      final subject = createSubjectMockExamSession();
      expect(subject.questions.length, 30);
      expect(subject.sections.length, 1);

      final answers = <String, String>{};
      for (int i = 0; i < 10; i++) {
        answers[core.questions[i].id] = core.questions[i].correctAnswer;
      }
      final graded = gradeExamSession(
        core.copyWith(answers: answers),
        submittedAt: core.startedAt + 5000,
      );
      expect(graded.correctCount, 10);
      expect(graded.attemptedCount, 10);
      expect(graded.unansweredCount, 50);
    });
  });

  group('Feedback validation', () {
    test('rejects invalid input and accepts valid payload', () {
      expect(
        validateFeedback(
          name: '',
          email: 'test@example.com',
          topic: feedbackTopics.first,
          message: 'Valid message length here.',
        ),
        isNotNull,
      );
      expect(
        validateFeedback(
          name: 'Huzaifa',
          email: 'test@example.com',
          topic: feedbackTopics.first,
          message: 'Valid message length here.',
        ),
        isNull,
      );
    });
  });

  group('App widget smoke test', () {
    testWidgets('renders Overview and navigates bottom tabs without footer',
        (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final storage = await StorageService.init();

      await tester.pumpWidget(DmatPracticeApp(storage: storage));
      await tester.pumpAndSettle();

      expect(find.text('dMAT Practice'), findsOneWidget);
      expect(
        find.text('Free dMAT Core practice and 90-minute mock exams.'),
        findsOneWidget,
      );
      expect(find.byType(NavigationBar), findsOneWidget);

      // Navigate to Practice Hub tab (index 1)
      await tester.tap(find.byIcon(Icons.grid_view_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Practice Modules'), findsOneWidget);

      // Navigate to Mock Exam tab (index 2)
      await tester.tap(find.byIcon(Icons.timer_outlined));
      await tester.pumpAndSettle();
      expect(find.text('dMAT Mock Examinations'), findsOneWidget);

      // Navigate to Settings tab (index 3)
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Study Preferences'), findsOneWidget);
      expect(find.text('Preparation Guide & FAQ'), findsOneWidget);
      expect(find.text('Feedback & Bug Reports'), findsOneWidget);

      // Open Guide from Settings
      await tester.ensureVisible(find.text('Preparation Guide & FAQ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preparation Guide & FAQ'));
      await tester.pumpAndSettle();
      expect(find.text('dMAT Preparation Guide & FAQ'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Open Feedback from Settings
      await tester.ensureVisible(find.text('Feedback & Bug Reports'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feedback & Bug Reports'));
      await tester.pumpAndSettle();
      expect(find.text('Feedback & Bug Reports'), findsAtLeastNWidgets(1));
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Scroll back up so hidden top and bottom navbars reappear
      await tester.drag(find.byType(ListView).first, const Offset(0, 400));
      await tester.pumpAndSettle();

      // Switch back to Home tab and confirm scroll-to-hide/show
      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, 300));
      await tester.pumpAndSettle();
    });
  });
}
