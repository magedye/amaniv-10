import 'app_settings.dart';
import 'control.dart';
import 'dashboard_data.dart';
import 'learning_path.dart';

class AppData {
  const AppData({
    required this.dashboard,
    required this.settings,
    required this.learningPaths,
    required this.standaloneControls,
    required this.starterPack,
    required this.beginnerPath,
    required this.uxLabels,
    required this.summary,
  });

  final DashboardData dashboard;
  final AppSettings settings;
  final List<LearningPath> learningPaths;
  final List<Control> standaloneControls;
  final List<Control> starterPack;
  final BeginnerPath beginnerPath;
  final Map<String, List<String>> uxLabels;
  final Map<String, dynamic> summary;

  List<Control> get controls => [
        for (final path in learningPaths) ...path.steps,
        ...standaloneControls,
      ];

  factory AppData.fromJson(Map<String, dynamic> json) {
    return AppData(
      dashboard: DashboardData.fromJson(_map(json['dashboard'])),
      settings: AppSettings.fromJson(_map(json['settings'])),
      learningPaths: _learningPaths(json['learning_paths']),
      standaloneControls: _controls(json['standalone_controls']),
      starterPack: _controls(json['starter_pack']),
      beginnerPath: BeginnerPath.fromJson(_map(json['beginner_path'])),
      uxLabels: _labelMap(json['ux_labels']),
      summary: Map<String, dynamic>.from(_map(json['summary'])),
    );
  }
}

Map<String, dynamic> _map(dynamic value) {
  return value is Map<String, dynamic> ? value : <String, dynamic>{};
}

List<LearningPath> _learningPaths(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map<String, dynamic>>()
      .map(LearningPath.fromJson)
      .toList(growable: false);
}

List<Control> _controls(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map<String, dynamic>>()
      .map(Control.fromJson)
      .toList(growable: false);
}

Map<String, List<String>> _labelMap(dynamic value) {
  if (value is! Map<String, dynamic>) return const {};
  return value.map((key, list) {
    final ids = list is List
        ? list.map((item) => item.toString()).toList(growable: false)
        : <String>[];
    return MapEntry(key, ids);
  });
}
