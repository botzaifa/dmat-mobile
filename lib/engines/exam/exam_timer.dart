import 'dart:math';

import '../subject_module/subject_module_generator.dart';
import 'exam_types.dart';

const int coreMockDurationMinutes = 90;
const int subjectMockDurationMinutes = 90;
const int coreToSubjectBreakMinutes = 30;
const int defaultTimedPracticeMinutes = 25;

class ExamSectionBlueprint {
  const ExamSectionBlueprint({
    required this.moduleId,
    required this.title,
    required this.questionCount,
  });
  final ExamModuleId moduleId;
  final String title;
  final int questionCount;
}

class ExamModuleBlockBlueprint {
  const ExamModuleBlockBlueprint({
    required this.id,
    required this.title,
    required this.durationMinutes,
    required this.sections,
    this.breakAfterMinutes,
  });

  final String id;
  final String title;
  final int durationMinutes;
  final List<ExamSectionBlueprint> sections;
  final int? breakAfterMinutes;
}

const ExamModuleBlockBlueprint coreModuleBlueprint = ExamModuleBlockBlueprint(
  id: 'core',
  title: 'dMAT Core Module Examination',
  durationMinutes: coreMockDurationMinutes,
  sections: [
    ExamSectionBlueprint(
      moduleId: ExamModuleId.figureSequences,
      title: 'Figure Sequences',
      questionCount: 20,
    ),
    ExamSectionBlueprint(
      moduleId: ExamModuleId.mathematicalEquations,
      title: 'Mathematical Equations',
      questionCount: 20,
    ),
    ExamSectionBlueprint(
      moduleId: ExamModuleId.latinSquares,
      title: 'Latin Squares',
      questionCount: 20,
    ),
  ],
  breakAfterMinutes: coreToSubjectBreakMinutes,
);

const ExamModuleBlockBlueprint subjectModuleBlueprint =
    ExamModuleBlockBlueprint(
  id: 'subject',
  title: 'dMAT Subject Module Examination',
  durationMinutes: subjectMockDurationMinutes,
  sections: [
    ExamSectionBlueprint(
      moduleId: ExamModuleId.subjectModule,
      title: 'Subject Module (Basic & Advanced Tasks)',
      questionCount: subjectMockQuestionCount,
    ),
  ],
);

int getRemainingMs(int deadlineAt, [int? now]) {
  final current = now ?? DateTime.now().millisecondsSinceEpoch;
  return max(0, deadlineAt - current);
}

bool isSessionExpired(int deadlineAt, [int? now]) {
  final current = now ?? DateTime.now().millisecondsSinceEpoch;
  return current >= deadlineAt;
}

int computeTimeTakenMs(int startedAt, int durationMs, int submittedAt) {
  return min(durationMs, max(0, submittedAt - startedAt));
}

String formatDurationClock(int ms) {
  final totalSeconds = max(0, (ms / 1000).ceil());
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');

  if (hours > 0) {
    final hh = hours.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }
  return '$mm:$ss';
}

String formatElapsedReadable(int ms) {
  final totalSeconds = max(0, (ms / 1000).round());
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) return '${hours}h ${minutes}m ${seconds}s';
  if (minutes > 0) return '${minutes}m ${seconds}s';
  return '${seconds}s';
}
