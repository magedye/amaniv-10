import 'control.dart';

class LearningPath {
  const LearningPath({
    required this.id,
    required this.goal,
    required this.steps,
  });

  final String id;
  final String goal;
  final List<Control> steps;

  factory LearningPath.fromJson(Map<String, dynamic> json) {
    return LearningPath(
      id: _string(json['id']),
      goal: _string(json['goal']),
      steps: _controls(json['steps']),
    );
  }

  LearningPath copyWithSteps(List<Control> updatedSteps) {
    return LearningPath(id: id, goal: goal, steps: updatedSteps);
  }
}

class BeginnerPath {
  const BeginnerPath({
    required this.title,
    required this.steps,
  });

  final String title;
  final List<Control> steps;

  factory BeginnerPath.fromJson(Map<String, dynamic> json) {
    return BeginnerPath(
      title: _string(json['title'], fallback: 'الخطوات المقترحة'),
      steps: _controls(json['steps']),
    );
  }

  BeginnerPath copyWithSteps(List<Control> updatedSteps) {
    return BeginnerPath(title: title, steps: updatedSteps);
  }
}

List<Control> _controls(dynamic value) {
  if (value is! List) return const [];
  return value
      .whereType<Map<String, dynamic>>()
      .map(Control.fromJson)
      .toList(growable: false);
}

String _string(dynamic value, {String fallback = ''}) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}
