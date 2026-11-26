import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_preferences.dart';
import '../models/history_entry.dart';
import '../models/report_submission.dart';

/// Small, dependency-light persistence layer for preferences, scan history and
/// queued reports.
///
/// The blueprint calls for offline history; the volume of data here is small
/// (a local list of cached product summaries), so JSON in shared preferences
/// keeps the build simple and avoids a code-generation step.
class LocalStore {
  LocalStore(this._prefs);

  static const _prefsKey = 'halal_lens.preferences';
  static const _historyKey = 'halal_lens.history';
  static const _reportsKey = 'halal_lens.reports';
  static const _maxHistory = 300;

  final SharedPreferences _prefs;

  static Future<LocalStore> open() async =>
      LocalStore(await SharedPreferences.getInstance());

  AppPreferences loadPreferences() {
    final raw = _prefs.getString(_prefsKey);
    if (raw == null) return const AppPreferences();
    try {
      return AppPreferences.fromJson(
        (jsonDecode(raw) as Map).cast<String, dynamic>(),
      );
    } catch (_) {
      return const AppPreferences();
    }
  }

  Future<void> savePreferences(AppPreferences preferences) =>
      _prefs.setString(_prefsKey, jsonEncode(preferences.toJson()));

  List<HistoryEntry> loadHistory() {
    final raw = _prefs.getString(_historyKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((e) => HistoryEntry.fromJson(e.cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<HistoryEntry> entries) {
    final trimmed = entries.take(_maxHistory).toList();
    return _prefs.setString(
      _historyKey,
      jsonEncode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  List<ReportSubmission> loadReports() {
    final raw = _prefs.getString(_reportsKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((e) => ReportSubmission.fromJson(e.cast<String, dynamic>()))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveReports(List<ReportSubmission> reports) => _prefs.setString(
    _reportsKey,
    jsonEncode(reports.map((r) => r.toJson()).toList()),
  );
}
