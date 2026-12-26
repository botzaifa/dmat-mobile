import 'dart:math';

import '../figure_sequences/figure_sequences_types.dart';
import 'exam_timer.dart';
import 'exam_types.dart';

CompletedExamResult gradeExamSession(
  ActiveExamSession session, {
  int? submittedAt,
  bool autoSubmitted = false,
}) {
  final rawSubmittedAt = submittedAt ?? DateTime.now().millisecondsSinceEpoch;
  final effectiveSubmittedAt =
      autoSubmitted ? min(rawSubmittedAt, session.deadlineAt) : rawSubmittedAt;
  final timeTakenMs = computeTimeTakenMs(
    session.startedAt,
    session.durationMs,
    effectiveSubmittedAt,
  );

  final markedSet = session.markedIds.toSet();
  final gradedQuestions = session.questions.map((q) {
    final selectedAnswer = session.answers[q.id];
    final isAttempted = q.kind == ExamModuleId.figureSequences
        ? isCompleteFigurePair(selectedAnswer)
        : selectedAnswer != null;
    final isCorrect = isAttempted && selectedAnswer == q.correctAnswer;
    return GradedExamQuestion(
      question: q,
      selectedAnswer: selectedAnswer,
      isAttempted: isAttempted,
      isCorrect: isCorrect,
      isMarked: markedSet.contains(q.id),
    );
  }).toList();

  final totalQuestions = gradedQuestions.length;
  final attemptedCount = gradedQuestions.where((g) => g.isAttempted).length;
  final correctCount = gradedQuestions.where((g) => g.isCorrect).length;
  final incorrectCount =
      gradedQuestions.where((g) => g.isAttempted && !g.isCorrect).length;
  final unansweredCount = totalQuestions - attemptedCount;
  final accuracy =
      totalQuestions > 0 ? ((correctCount / totalQuestions) * 100).round() : 0;

  final sectionPerformance = session.sections.map((sec) {
    final items =
        gradedQuestions.where((g) => g.question.sectionId == sec.id).toList();
    final secTotal = items.length;
    final secAttempted = items.where((g) => g.isAttempted).length;
    final secCorrect = items.where((g) => g.isCorrect).length;
    final secIncorrect =
        items.where((g) => g.isAttempted && !g.isCorrect).length;
    final secUnanswered = secTotal - secAttempted;
    final secAccuracy =
        secTotal > 0 ? ((secCorrect / secTotal) * 100).round() : 0;

    return SectionPerformance(
      sectionId: sec.id,
      sectionTitle: sec.title,
      totalQuestions: secTotal,
      attemptedCount: secAttempted,
      correctCount: secCorrect,
      incorrectCount: secIncorrect,
      unansweredCount: secUnanswered,
      accuracy: secAccuracy,
    );
  }).toList();

  return CompletedExamResult(
    id: session.id,
    mode: session.mode,
    title: session.title,
    difficulty: session.difficulty,
    moduleId: session.moduleId,
    startedAt: session.startedAt,
    submittedAt: effectiveSubmittedAt,
    durationMs: session.durationMs,
    timeTakenMs: timeTakenMs,
    autoSubmitted: autoSubmitted,
    totalQuestions: totalQuestions,
    attemptedCount: attemptedCount,
    correctCount: correctCount,
    incorrectCount: incorrectCount,
    unansweredCount: unansweredCount,
    accuracy: accuracy,
    sectionPerformance: sectionPerformance,
    gradedQuestions: gradedQuestions,
  );
}

ExamHistorySummary toHistorySummary(CompletedExamResult result) =>
    ExamHistorySummary(
      id: result.id,
      mode: result.mode,
      title: result.title,
      difficulty: result.difficulty,
      moduleId: result.moduleId,
      submittedAt: result.submittedAt,
      durationMs: result.durationMs,
      timeTakenMs: result.timeTakenMs,
      autoSubmitted: result.autoSubmitted,
      totalQuestions: result.totalQuestions,
      attemptedCount: result.attemptedCount,
      correctCount: result.correctCount,
      incorrectCount: result.incorrectCount,
      unansweredCount: result.unansweredCount,
      accuracy: result.accuracy,
      sectionPerformance: result.sectionPerformance,
    );
