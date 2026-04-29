import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../engine/recommendation_engine.dart';
import '../engine/scoring_engine.dart';
import '../models/app_data.dart';
import '../models/app_settings.dart';
import '../models/control.dart';
import '../models/learning_path.dart';
import '../services/app_data_service.dart';
import '../services/local_storage_service.dart';

class DashboardProgress {
  const DashboardProgress({
    required this.domain,
    required this.total,
    required this.compliant,
    required this.partial,
    required this.nonCompliant,
    required this.notAssessed,
    required this.excluded,
    required this.completionRate,
  });

  final String domain;
  final int total;
  final int compliant;
  final int partial;
  final int nonCompliant;
  final int notAssessed;
  final int excluded;
  final double completionRate;
}

class AppController extends ChangeNotifier {
  final _dataService = AppDataService.instance;
  final _storage = LocalStorageService.instance;
  final _scoringEngine = ScoringEngine();
  final _recommendationEngine = RecommendationEngine();

  AppData? _appData;
  List<Control> _controls = [];
  final Map<String, Control> _controlOverrides = {};
  List<Control> _filteredControls = [];
  List<DashboardProgress> _dashboardProgress = [];
  RecommendationResult _recommendations = const RecommendationResult(
    criticalNow: [],
    quickWins: [],
    nextSteps: [],
  );

  bool _loading = false;
  String? _error;
  double _securityScore = 0;
  AppSettings _settings = const AppSettings();

  String? _domainFilter;
  String? _priorityFilter;
  String? _statusFilter;
  String? _levelFilter;
  String? _effortFilter;
  String? _complexityFilter;
  String? _typeFilter;
  String? _platformFilter;
  String _completionView = 'all';

  bool get loading => _loading;
  String? get error => _error;
  double get securityScore => _securityScore;
  AppSettings get settings => _settings;
  List<Control> get controls => _controls;
  List<Control> get filteredControls => _filteredControls;
  List<DashboardProgress> get dashboardProgress => _dashboardProgress;
  RecommendationResult get recommendations => _recommendations;
  String? get domainFilter => _domainFilter;
  String? get priorityFilter => _priorityFilter;
  String? get statusFilter => _statusFilter;
  String? get levelFilter => _levelFilter;
  String? get effortFilter => _effortFilter;
  String? get complexityFilter => _complexityFilter;
  String? get typeFilter => _typeFilter;
  String? get platformFilter => _platformFilter;
  String get completionView => _completionView;

  List<String> get domains =>
      _controls.map((c) => c.domain).toSet().toList()..sort();
  List<String> get priorities => const ['critical', 'high', 'medium', 'low'];
  List<String> get statuses => const ['non-compliant', 'partial', 'compliant'];
  List<String> get levels => _distinct((control) => control.controlLevel);
  List<String> get efforts => _distinct((control) => control.effort);
  List<String> get complexities => _distinct((control) => control.complexity);
  List<String> get controlTypes => _distinct((control) => control.controlType);
  List<String> get platforms =>
      _distinct((control) => control.platformEnvironment);

  Map<String, Control> get _byId =>
      {for (final control in _controls) control.id: control};

  List<Control> get starterPack {
    final byId = _byId;
    return (_appData?.starterPack ?? const [])
        .map((control) => byId[control.id])
        .whereType<Control>()
        .toList(growable: false);
  }

  BeginnerPath? get beginnerPath {
    final path = _appData?.beginnerPath;
    if (path == null) return null;
    final byId = _byId;
    return path.copyWithSteps(path.steps
        .map((control) => byId[control.id])
        .whereType<Control>()
        .toList());
  }

  List<LearningPath> get learningPaths {
    final byId = _byId;
    return (_appData?.learningPaths ?? const [])
        .map((path) => path.copyWithSteps(path.steps
            .map((control) => byId[control.id])
            .whereType<Control>()
            .toList()))
        .toList(growable: false);
  }

  Map<String, int> get statusCounts {
    final counts = {
      'compliant': 0,
      'partial': 0,
      'non-compliant': 0,
      'excluded': 0,
    };
    for (final control in _controls) {
      if (control.effectiveExcluded) {
        counts['excluded'] = counts['excluded']! + 1;
      } else {
        counts[control.effectiveStatus] =
            (counts[control.effectiveStatus] ?? 0) + 1;
      }
    }
    return counts;
  }

  Control? controlById(String id) => _byId[id];

  Future<void> loadData() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _dataService.loadAppData();
      final statuses = await _storage.loadStatuses();
      final excluded = await _storage.loadExcluded();
      final localSettings = await _storage.loadSettings();
      final controlOverrides = await _storage.loadControlOverrides();

      _appData = data;
      _settings = localSettings ?? data.settings;
      _controlOverrides
        ..clear()
        ..addEntries(
            controlOverrides.map((control) => MapEntry(control.id, control)));
      final merged = data.controls
          .map((control) => control.copyWith(
                localStatus: statuses[control.id] ?? control.userStatus,
                localExcluded: excluded[control.id] ?? false,
              ))
          .toList(growable: true);
      for (var index = 0; index < merged.length; index++) {
        final override = _controlOverrides[merged[index].id];
        if (override != null) {
          merged[index] = override.copyWith(
            localStatus: statuses[override.id] ?? override.effectiveStatus,
            localExcluded: excluded[override.id] ?? override.localExcluded,
          );
        }
      }
      final existingIds = merged.map((control) => control.id).toSet();
      merged.addAll(_controlOverrides.values
          .where((control) => !existingIds.contains(control.id)));
      _controls = merged;

      _rebuildDerived();
    } catch (error) {
      _error = error.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> updateStatus(String controlId, String status) async {
    final index = _controls.indexWhere((control) => control.id == controlId);
    if (index == -1 || _controls[index].effectiveStatus == status) return;

    final updated = [..._controls];
    updated[index] = updated[index].copyWith(localStatus: status);
    _controls = updated;
    await _storage.saveStatuses(
        {for (final control in _controls) control.id: control.effectiveStatus});
    _rebuildDerived();
    notifyListeners();
  }

  Future<void> toggleExclude(String controlId) async {
    final index = _controls.indexWhere((control) => control.id == controlId);
    if (index == -1) return;

    final updated = [..._controls];
    updated[index] =
        updated[index].copyWith(localExcluded: !updated[index].localExcluded);
    _controls = updated;
    await _storage.saveExcluded(
        {for (final control in _controls) control.id: control.localExcluded});
    _rebuildDerived();
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings settings) async {
    if (_settings.toJson().toString() == settings.toJson().toString()) return;
    _settings = settings;
    await _storage.saveSettings(settings);
    notifyListeners();
  }

  Future<void> saveControl(Control control) async {
    final index = _controls.indexWhere((item) => item.id == control.id);
    final updatedControl = control.copyWith(
      localStatus: control.effectiveStatus,
      localExcluded: control.localExcluded,
    );
    if (index == -1) {
      _controls = [..._controls, updatedControl];
    } else {
      final updated = [..._controls];
      updated[index] = updatedControl;
      _controls = updated;
    }
    _controlOverrides[updatedControl.id] = updatedControl;
    await _storage.saveControlOverrides(_controlOverrides.values.toList());
    _rebuildDerived();
    notifyListeners();
  }

  String exportControlsJson() {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert({
      'app': 'Amani',
      'version': 1,
      'controls': _controls.map((control) => control.toJson()).toList(),
    });
  }

  Future<void> importControlsJson(String raw) async {
    final decoded = jsonDecode(raw);
    final list =
        decoded is Map<String, dynamic> ? decoded['controls'] : decoded;
    if (list is! List) {
      throw const FormatException('ملف الضوابط غير صالح');
    }
    final controls = list
        .whereType<Map<String, dynamic>>()
        .map(Control.fromJson)
        .where((control) => control.id.trim().isNotEmpty)
        .toList(growable: false);
    if (controls.isEmpty) {
      throw const FormatException('لا توجد ضوابط صالحة للاستيراد');
    }
    _controls = controls;
    _controlOverrides
      ..clear()
      ..addEntries(controls.map((control) => MapEntry(control.id, control)));
    await _storage.saveControlOverrides(_controlOverrides.values.toList());
    _rebuildDerived();
    notifyListeners();
  }

  Future<void> resetLocalAssessment() async {
    await _storage.resetAssessment();
    _controls = _controls
        .map((control) => control.copyWith(
            localStatus: 'non-compliant', localExcluded: false))
        .toList(growable: false);
    _rebuildDerived();
    notifyListeners();
  }

  void setDomainFilter(String? value) {
    if (_domainFilter == value) return;
    _domainFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setPriorityFilter(String? value) {
    if (_priorityFilter == value) return;
    _priorityFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setStatusFilter(String? value) {
    if (_statusFilter == value) return;
    _statusFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setLevelFilter(String? value) {
    if (_levelFilter == value) return;
    _levelFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setEffortFilter(String? value) {
    if (_effortFilter == value) return;
    _effortFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setComplexityFilter(String? value) {
    if (_complexityFilter == value) return;
    _complexityFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setTypeFilter(String? value) {
    if (_typeFilter == value) return;
    _typeFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setPlatformFilter(String? value) {
    if (_platformFilter == value) return;
    _platformFilter = value;
    applyFilters();
    notifyListeners();
  }

  void setCompletionView(String value) {
    if (_completionView == value) return;
    _completionView = value;
    applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _domainFilter = null;
    _priorityFilter = null;
    _statusFilter = null;
    _levelFilter = null;
    _effortFilter = null;
    _complexityFilter = null;
    _typeFilter = null;
    _platformFilter = null;
    _completionView = 'all';
    applyFilters();
    notifyListeners();
  }

  void clearColumnFilters({bool keepDomain = true}) {
    if (!keepDomain) _domainFilter = null;
    _priorityFilter = null;
    _statusFilter = null;
    _levelFilter = null;
    _effortFilter = null;
    _complexityFilter = null;
    _typeFilter = null;
    _platformFilter = null;
    _completionView = 'all';
    applyFilters();
    notifyListeners();
  }

  void applyFilters() {
    _filteredControls = _controls.where((control) {
      if (_domainFilter != null && control.domain != _domainFilter) {
        return false;
      }
      if (_completionView == 'remaining' &&
          control.effectiveStatus == 'compliant') {
        return false;
      }
      if (_completionView == 'completed' &&
          control.effectiveStatus != 'compliant') {
        return false;
      }
      if (_priorityFilter != null && control.priority != _priorityFilter) {
        return false;
      }
      if (_statusFilter != null && control.effectiveStatus != _statusFilter) {
        return false;
      }
      if (_levelFilter != null && control.controlLevel != _levelFilter) {
        return false;
      }
      if (_effortFilter != null && control.effort != _effortFilter) {
        return false;
      }
      if (_complexityFilter != null &&
          control.complexity != _complexityFilter) {
        return false;
      }
      if (_typeFilter != null && control.controlType != _typeFilter) {
        return false;
      }
      if (_platformFilter != null &&
          control.platformEnvironment != _platformFilter) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  void calculateScore() {
    _securityScore = _scoringEngine.calculateSecurityScore(_controls);
  }

  void buildDashboardProgress() {
    final grouped = <String, List<Control>>{};
    for (final control in _controls) {
      grouped.putIfAbsent(control.domain, () => []).add(control);
    }

    _dashboardProgress = grouped.entries.map((entry) {
      final controls = entry.value;
      final included =
          controls.where((control) => !control.effectiveExcluded).toList();
      final completionRate = included.isEmpty
          ? 0.0
          : (included.where((c) => c.effectiveStatus == 'compliant').length /
                  included.length) *
              100;
      return DashboardProgress(
        domain: entry.key,
        total: controls.length,
        compliant:
            included.where((c) => c.effectiveStatus == 'compliant').length,
        partial: included.where((c) => c.effectiveStatus == 'partial').length,
        nonCompliant:
            included.where((c) => c.effectiveStatus == 'non-compliant').length,
        notAssessed:
            included.where((c) => c.effectiveStatus == 'not_assessed').length,
        excluded: controls.where((c) => c.effectiveExcluded).length,
        completionRate: completionRate,
      );
    }).toList()
      ..sort((a, b) => a.domain.compareTo(b.domain));
  }

  void buildRecommendations() {
    _recommendations = _recommendationEngine.build(_controls);
  }

  void _rebuildDerived() {
    applyFilters();
    calculateScore();
    buildDashboardProgress();
    buildRecommendations();
  }

  List<String> _distinct(String Function(Control control) read) {
    final values = _controls
        .map(read)
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
    return values;
  }
}
