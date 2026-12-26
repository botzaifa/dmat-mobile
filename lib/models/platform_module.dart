enum StudyDifficulty {
  easy,
  medium,
  hard,
}

extension StudyDifficultyX on StudyDifficulty {
  String get id => name;

  String get label {
    switch (this) {
      case StudyDifficulty.easy:
        return 'Easy';
      case StudyDifficulty.medium:
        return 'Medium';
      case StudyDifficulty.hard:
        return 'Hard';
    }
  }

  static StudyDifficulty fromString(String? raw) {
    switch (raw) {
      case 'easy':
        return StudyDifficulty.easy;
      case 'hard':
        return StudyDifficulty.hard;
      default:
        return StudyDifficulty.medium;
    }
  }
}

enum PracticeModeChoice {
  untimed,
  timed,
}

class PlatformModuleInfo {
  const PlatformModuleInfo({
    required this.id,
    required this.title,
    required this.shortLabel,
    required this.category,
    required this.shortDescription,
    required this.meta,
    required this.questionFormat,
    required this.sessionLengthLabel,
  });

  final String id;
  final String title;
  final String shortLabel;
  final String category;
  final String shortDescription;
  final String meta;
  final String questionFormat;
  final String sessionLengthLabel;
}

const List<PlatformModuleInfo> platformModules = [
  PlatformModuleInfo(
    id: 'figure-sequences',
    title: 'Figure Sequences',
    shortLabel: 'Figures',
    category: 'Abstract Reasoning',
    shortDescription:
        'Continue 4x4 coloured matrix sequences across 4 given frames by identifying both missing target matrices (Image 1 & Image 2).',
    meta: '4x4 matrices · 20 questions',
    questionFormat: '4x4 Matrix Sequence · 2 Targets (3 Options Each)',
    sessionLengthLabel: '20 Questions · 3 Difficulty Levels',
  ),
  PlatformModuleInfo(
    id: 'mathematical-equations',
    title: 'Mathematical Equations',
    shortLabel: 'Maths',
    category: 'Quantitative Reasoning',
    shortDescription:
        'Solve coupled systems of equations with unknowns A-D (integers 1-20) using substitution and elimination.',
    meta: 'Integers 1-20 · 20 questions',
    questionFormat: 'Integer Systems (1-20) · 5 Options',
    sessionLengthLabel: '20 Questions · 3 Difficulty Levels',
  ),
  PlatformModuleInfo(
    id: 'latin-squares',
    title: 'Latin Squares',
    shortLabel: 'Latin',
    category: 'Logical Deduction',
    shortDescription:
        'Deduce the missing symbol in a 5x5 grid of A-E where every symbol appears exactly once per row and column.',
    meta: '5x5 grid · 20 questions',
    questionFormat: '5x5 Symbolic Grid · Single Target',
    sessionLengthLabel: '20 Questions · 3 Difficulty Levels',
  ),
  PlatformModuleInfo(
    id: 'subject-module',
    title: 'Subject Module',
    shortLabel: 'Subject',
    category: 'Subject Aptitude',
    shortDescription:
        'Passage-based and diagram-supported tasks (options a-d) with multidisciplinary Basic Tasks and Bachelor-level Advanced Tasks across Chemistry, Physics, Computer Science, Electrical Engineering, and Mechanical Engineering.',
    meta: '5 STEM fields · Basic & Advanced',
    questionFormat: 'Stimulus Passage & Diagrams · 4 Options (a-d)',
    sessionLengthLabel: '5 Disciplines · Basic & Advanced',
  ),
];

class AppLinks {
  AppLinks._();

  static const String baseUrl = 'https://dmat.botzaifa.com';
  static const String privacyUrl = '$baseUrl/privacy';
  static const String termsUrl = '$baseUrl/terms';
  static const String feedbackApiUrl = '$baseUrl/api/feedback';
  static const String developerWebsite = 'https://botzaifa.com';
  static const String developerGithub = 'https://github.com/botzaifa';
  static const String developerLinkedin = 'https://www.linkedin.com/in/botzaifa/';
  static const String developerX = 'https://x.com/botzaifa';
  static const String feedbackRecipientEmail = 'workwithhuzi@gmail.com';
}
