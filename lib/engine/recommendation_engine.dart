import '../models/control.dart';

class RecommendationItem {
  const RecommendationItem({
    required this.control,
    required this.score,
    required this.reason,
  });

  final Control control;
  final double score;
  final String reason;
}

class RecommendationResult {
  const RecommendationResult({
    required this.criticalNow,
    required this.quickWins,
    required this.nextSteps,
  });

  final List<RecommendationItem> criticalNow;
  final List<RecommendationItem> quickWins;
  final List<RecommendationItem> nextSteps;

  bool get isEmpty =>
      criticalNow.isEmpty && quickWins.isEmpty && nextSteps.isEmpty;
}

class RecommendationEngine {
  static const _priorityWeights = {
    'critical': 4.0,
    'high': 3.0,
    'medium': 2.0,
    'low': 1.0,
  };

  static const _effortWeights = {
    'low': 1.0,
    'medium': 1.35,
    'high': 1.8,
  };

  RecommendationResult build(List<Control> controls) {
    final candidates = controls
        .where((control) =>
            control.effectiveStatus != 'compliant' &&
            !control.effectiveExcluded)
        .map((control) => RecommendationItem(
              control: control,
              score: _score(control),
              reason: _reason(control),
            ))
        .toList()
      ..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        return b.control.riskScore.compareTo(a.control.riskScore);
      });

    return RecommendationResult(
      criticalNow: candidates
          .where((item) =>
              item.control.priority == 'critical' &&
              item.control.effectiveStatus == 'non-compliant')
          .take(12)
          .toList(),
      quickWins: const [],
      nextSteps: candidates
          .where((item) =>
              item.control.priority == 'high' &&
              item.control.effectiveStatus == 'non-compliant')
          .take(18)
          .toList(),
    );
  }

  double _score(Control control) {
    if (control.recommendationScore != null &&
        control.recommendationScore! > 0) {
      return control.recommendationScore!;
    }
    final priorityWeight = _priorityWeights[control.priority] ?? 1.0;
    final effortWeight = _effortWeights[control.effort] ?? 1.5;
    return (control.riskScore * priorityWeight) / effortWeight;
  }

  String _reason(Control control) {
    if (control.riskScore >= 45) {
      return 'يؤثر مباشرة على مستوى الأمان ويستحق المعالجة مبكراً.';
    }
    if (control.riskScore >= 40) {
      return 'يقلل خطراً مهماً في حساب درجة الأمان.';
    }
    return 'خطوة مناسبة لتحسين الأمان تدريجياً.';
  }
}
