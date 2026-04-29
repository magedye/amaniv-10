import '../models/control.dart';

class ScoringEngine {
  static const statusValues = {
    'compliant': 1.0,
    'partial': 0.5,
    'non-compliant': 0.0,
    'not_assessed': 0.0,
  };

  double calculateSecurityScore(List<Control> controls) {
    final included = controls.where((control) => !control.effectiveExcluded);
    var totalRisk = 0.0;
    var achieved = 0.0;

    for (final control in included) {
      final risk = control.riskScore.toDouble();
      final statusValue = statusValues[control.effectiveStatus] ?? 0.0;
      totalRisk += risk;
      achieved += risk * statusValue;
    }

    if (totalRisk == 0) return 0;
    return (achieved / totalRisk) * 100;
  }
}
