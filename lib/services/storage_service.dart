import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../engines/exam/exam_generator.dart';
import '../engines/exam/exam_types.dart';
import '../engines/figure_sequences/figure_sequences_types.dart';
import '../engines/latin_squares/latin_squares_types.dart';
import '../engines/math_equations/math_equations_types.dart';
import '../engines/subject_module/subject_module_types.dart';

class StorageKeys {
  StorageKeys._();

  static const fsSeen = 'dmat_fs_seen_signatures_v2';
  static const fsHistory = 'dmat_fs_session_history_v1';
  static const fsActive = 'dmat_fs_active_session_v2';

  static const meSeen = 'dmat_me_seen_signatures_v1';
  static const meHistory = 'dmat_me_session_history_v1';
  static const meActive = 'dmat_me_active_session_v1';

  static const lsSeen = 'dmat_ls_seen_signatures_v1';
  static const lsHistory = 'dmat_ls_session_history_v1';
  static const lsActive = 'dmat_ls_active_session_v1';

  static const smSeen = 'dmat_sm_seen_signatures_v1';
  static const smHistory = 'dmat_sm_session_history_v1';
  static const smActive = 'dmat_sm_active_session_v1';

  static const examActiveMock = 'dmat_exam_active_mock_v1';
  static const examActiveFull = 'dmat_exam_active_full_v1';
  static const examHistory = 'dmat_exam_history_v1';
  static const prefHaptics = 'dmat_pref_haptics_v1';
  static const prefDefaultTimedMinutes = 'dmat_pref_default_timed_minutes_v1';
  static String examActiveTimed(ExamModuleId id) =>
      'dmat_exam_active_timed_v1_${id.id}';
}

class StorageService extends ChangeNotifier {
  StorageService._(this._prefs);
  final SharedPreferences _prefs;

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService._(prefs);
  }

  T? _readJson<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  List<T> _readJsonList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(fromJson)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Set<String> _readSeen(String key) {
    final list = _prefs.getStringList(key);
    if (list == null) return <String>{};
    return list.toSet();
  }

  Future<void> _appendSeen(String key, List<String> signatures) async {
    if (signatures.isEmpty) return;
    final current = _readSeen(key);
    current.addAll(signatures);
    final list = current.toList();
    if (list.length > 1500) {
      await _prefs.setStringList(key, list.sublist(list.length - 1500));
    } else {
      await _prefs.setStringList(key, list);
    }
    notifyListeners();
  }

  // ---------------- Figure Sequences ----------------
  Set<String> getSeenFigureSignatures() => _readSeen(StorageKeys.fsSeen);
  Future<void> recordSeenFigureSignatures(List<String> sigs) =>
      _appendSeen(StorageKeys.fsSeen, sigs);
  FigureSessionState? getActiveFigureSession() =>
      _readJson(StorageKeys.fsActive, FigureSessionState.fromJson);
  Future<void> saveActiveFigureSession(FigureSessionState? session) async {
    if (session == null) {
      await _prefs.remove(StorageKeys.fsActive);
    } else {
      await _prefs.setString(StorageKeys.fsActive, jsonEncode(session.toJson()));
    }
    notifyListeners();
  }

  List<CompletedFigureSessionSummary> getFigureHistory() => _readJsonList(
        StorageKeys.fsHistory,
        CompletedFigureSessionSummary.fromJson,
      );
  Future<void> saveCompletedFigureSession(
    CompletedFigureSessionSummary summary,
  ) async {
    final list = [summary, ...getFigureHistory()].take(30).toList();
    await _prefs.setString(
      StorageKeys.fsHistory,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> clearFigureLocalData() async {
    await _prefs.remove(StorageKeys.fsSeen);
    await _prefs.remove(StorageKeys.fsHistory);
    await _prefs.remove(StorageKeys.fsActive);
    notifyListeners();
  }

  // ---------------- Math Equations ----------------
  Set<String> getSeenMathSignatures() => _readSeen(StorageKeys.meSeen);
  Future<void> recordSeenMathSignatures(List<String> sigs) =>
      _appendSeen(StorageKeys.meSeen, sigs);
  MathSessionState? getActiveMathSession() =>
      _readJson(StorageKeys.meActive, MathSessionState.fromJson);
  Future<void> saveActiveMathSession(MathSessionState? session) async {
    if (session == null) {
      await _prefs.remove(StorageKeys.meActive);
    } else {
      await _prefs.setString(StorageKeys.meActive, jsonEncode(session.toJson()));
    }
    notifyListeners();
  }

  List<CompletedMathSessionSummary> getMathHistory() => _readJsonList(
        StorageKeys.meHistory,
        CompletedMathSessionSummary.fromJson,
      );
  Future<void> saveCompletedMathSession(
    CompletedMathSessionSummary summary,
  ) async {
    final list = [summary, ...getMathHistory()].take(30).toList();
    await _prefs.setString(
      StorageKeys.meHistory,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> clearMathLocalData() async {
    await _prefs.remove(StorageKeys.meSeen);
    await _prefs.remove(StorageKeys.meHistory);
    await _prefs.remove(StorageKeys.meActive);
    notifyListeners();
  }

  // ---------------- Latin Squares ----------------
  Set<String> getSeenLatinSignatures() => _readSeen(StorageKeys.lsSeen);
  Future<void> recordSeenLatinSignatures(List<String> sigs) =>
      _appendSeen(StorageKeys.lsSeen, sigs);
  LatinPracticeSessionState? getActiveLatinSession() =>
      _readJson(StorageKeys.lsActive, LatinPracticeSessionState.fromJson);
  Future<void> saveActiveLatinSession(LatinPracticeSessionState? session) async {
    if (session == null) {
      await _prefs.remove(StorageKeys.lsActive);
    } else {
      await _prefs.setString(StorageKeys.lsActive, jsonEncode(session.toJson()));
    }
    notifyListeners();
  }

  List<CompletedLatinSessionSummary> getLatinHistory() => _readJsonList(
        StorageKeys.lsHistory,
        CompletedLatinSessionSummary.fromJson,
      );
  Future<void> saveCompletedLatinSession(
    CompletedLatinSessionSummary summary,
  ) async {
    final list = [summary, ...getLatinHistory()].take(30).toList();
    await _prefs.setString(
      StorageKeys.lsHistory,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> clearLatinLocalData() async {
    await _prefs.remove(StorageKeys.lsSeen);
    await _prefs.remove(StorageKeys.lsHistory);
    await _prefs.remove(StorageKeys.lsActive);
    notifyListeners();
  }

  // ---------------- Subject Module ----------------
  Set<String> getSeenSubjectSignatures() => _readSeen(StorageKeys.smSeen);
  Future<void> recordSeenSubjectSignatures(List<String> sigs) =>
      _appendSeen(StorageKeys.smSeen, sigs);
  SubjectSessionState? getActiveSubjectSession() =>
      _readJson(StorageKeys.smActive, SubjectSessionState.fromJson);
  Future<void> saveActiveSubjectSession(SubjectSessionState? session) async {
    if (session == null) {
      await _prefs.remove(StorageKeys.smActive);
    } else {
      await _prefs.setString(StorageKeys.smActive, jsonEncode(session.toJson()));
    }
    notifyListeners();
  }

  List<CompletedSubjectSessionSummary> getSubjectHistory() => _readJsonList(
        StorageKeys.smHistory,
        CompletedSubjectSessionSummary.fromJson,
      );
  Future<void> saveCompletedSubjectSession(
    CompletedSubjectSessionSummary summary,
  ) async {
    final list = [summary, ...getSubjectHistory()].take(30).toList();
    await _prefs.setString(
      StorageKeys.smHistory,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> clearSubjectLocalData() async {
    await _prefs.remove(StorageKeys.smSeen);
    await _prefs.remove(StorageKeys.smHistory);
    await _prefs.remove(StorageKeys.smActive);
    notifyListeners();
  }

  // ---------------- Exam & Timed Sessions ----------------
  ActiveExamSession? getActiveMockExamSession() =>
      _readJson(StorageKeys.examActiveMock, ActiveExamSession.fromJson);
  Future<void> saveActiveMockExamSession(ActiveExamSession? session) async {
    if (session == null) {
      await _prefs.remove(StorageKeys.examActiveMock);
    } else {
      await _prefs.setString(
        StorageKeys.examActiveMock,
        jsonEncode(session.toJson()),
      );
    }
    notifyListeners();
  }

  FullExamFlowState? getActiveFullExamFlow() =>
      _readJson(StorageKeys.examActiveFull, FullExamFlowState.fromJson);
  Future<void> saveActiveFullExamFlow(FullExamFlowState? flow) async {
    if (flow == null) {
      await _prefs.remove(StorageKeys.examActiveFull);
    } else {
      await _prefs.setString(
        StorageKeys.examActiveFull,
        jsonEncode(flow.toJson()),
      );
    }
    notifyListeners();
  }

  ActiveExamSession? getActiveTimedSession(ExamModuleId id) =>
      _readJson(StorageKeys.examActiveTimed(id), ActiveExamSession.fromJson);
  Future<void> saveActiveTimedSession(
    ExamModuleId id,
    ActiveExamSession? session,
  ) async {
    final key = StorageKeys.examActiveTimed(id);
    if (session == null) {
      await _prefs.remove(key);
    } else {
      await _prefs.setString(key, jsonEncode(session.toJson()));
    }
    notifyListeners();
  }

  List<ExamHistorySummary> getExamHistory() =>
      _readJsonList(StorageKeys.examHistory, ExamHistorySummary.fromJson);
  Future<void> saveExamHistorySummary(ExamHistorySummary summary) async {
    final list = [summary, ...getExamHistory()].take(40).toList();
    await _prefs.setString(
      StorageKeys.examHistory,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> clearExamHistory() async {
    await _prefs.remove(StorageKeys.examHistory);
    notifyListeners();
  }

  // ---------------- Preferences ----------------
  bool get hapticsEnabled => _prefs.getBool(StorageKeys.prefHaptics) ?? true;
  Future<void> setHapticsEnabled(bool value) async {
    await _prefs.setBool(StorageKeys.prefHaptics, value);
    notifyListeners();
  }

  int get defaultTimedMinutes =>
      _prefs.getInt(StorageKeys.prefDefaultTimedMinutes) ?? 25;
  Future<void> setDefaultTimedMinutes(int minutes) async {
    await _prefs.setInt(StorageKeys.prefDefaultTimedMinutes, minutes);
    notifyListeners();
  }

  Future<void> clearAllLocalData() async {
    await _prefs.remove(StorageKeys.fsSeen);
    await _prefs.remove(StorageKeys.fsHistory);
    await _prefs.remove(StorageKeys.fsActive);
    await _prefs.remove(StorageKeys.meSeen);
    await _prefs.remove(StorageKeys.meHistory);
    await _prefs.remove(StorageKeys.meActive);
    await _prefs.remove(StorageKeys.lsSeen);
    await _prefs.remove(StorageKeys.lsHistory);
    await _prefs.remove(StorageKeys.lsActive);
    await _prefs.remove(StorageKeys.smSeen);
    await _prefs.remove(StorageKeys.smHistory);
    await _prefs.remove(StorageKeys.smActive);
    await _prefs.remove(StorageKeys.examActiveMock);
    await _prefs.remove(StorageKeys.examActiveFull);
    await _prefs.remove(StorageKeys.examHistory);
    for (final mod in ExamModuleId.values) {
      await _prefs.remove(StorageKeys.examActiveTimed(mod));
    }
    notifyListeners();
  }

  SeenSignatureCallbacks get seenCallbacks => SeenSignatureCallbacks(
        getSeen: (moduleId) {
          switch (moduleId) {
            case ExamModuleId.figureSequences:
              return getSeenFigureSignatures();
            case ExamModuleId.mathematicalEquations:
              return getSeenMathSignatures();
            case ExamModuleId.latinSquares:
              return getSeenLatinSignatures();
            case ExamModuleId.subjectModule:
              return getSeenSubjectSignatures();
          }
        },
        recordSeen: (moduleId, sigs) {
          switch (moduleId) {
            case ExamModuleId.figureSequences:
              recordSeenFigureSignatures(sigs);
              break;
            case ExamModuleId.mathematicalEquations:
              recordSeenMathSignatures(sigs);
              break;
            case ExamModuleId.latinSquares:
              recordSeenLatinSignatures(sigs);
              break;
            case ExamModuleId.subjectModule:
              recordSeenSubjectSignatures(sigs);
              break;
          }
        },
      );
}
