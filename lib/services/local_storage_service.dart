import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/control.dart';

class LocalStorageService {
  static final LocalStorageService instance = LocalStorageService._();
  LocalStorageService._();

  static const _statusesKey = 'amani_user_statuses';
  static const _excludedKey = 'amani_excluded';
  static const _settingsKey = 'amani_settings';
  static const _controlOverridesKey = 'amani_control_overrides';

  Future<Map<String, String>> loadStatuses() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_statusesKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return {};
    return decoded.map((key, value) => MapEntry(key, value.toString()));
  }

  Future<Map<String, bool>> loadExcluded() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_excludedKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return {};
    return decoded.map((key, value) =>
        MapEntry(key, value == true || value.toString() == 'true'));
  }

  Future<AppSettings?> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return null;
    return AppSettings.fromJson(decoded);
  }

  Future<List<Control>> loadControlOverrides() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_controlOverridesKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Control.fromJson)
        .toList(growable: false);
  }

  Future<void> saveStatuses(Map<String, String> statuses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_statusesKey, jsonEncode(statuses));
  }

  Future<void> saveExcluded(Map<String, bool> excluded) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_excludedKey, jsonEncode(excluded));
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<void> saveControlOverrides(List<Control> controls) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _controlOverridesKey,
      jsonEncode(controls.map((control) => control.toJson()).toList()),
    );
  }

  Future<void> resetAssessment() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_statusesKey);
    await prefs.remove(_excludedKey);
  }
}
