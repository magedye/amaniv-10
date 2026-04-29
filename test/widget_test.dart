import 'package:flutter_test/flutter_test.dart';

import 'package:amani_security_coach/models/control.dart';

void main() {
  test('Control model prefers Arabic title', () {
    final control = Control.fromJson({
      'id': 'IAM-05',
      'title': 'Enable MFA',
      'title_ar': 'فعّل المصادقة متعددة العوامل',
      'domain': 'identity',
      'platform_environment': 'cloud',
      'control_type': 'preventive',
      'control_level': 'technical',
      'priority': 'critical',
      'effort': 'low',
      'complexity': 'low',
      'risk_score': 64,
      'user_status': 'not_assessed',
      'quick_win': true,
      'tags': ['identity'],
      'threats': ['Phishing'],
      'audit_steps': ['Check MFA.'],
      'fix_steps': ['Enable MFA.'],
      'family': 'authentication',
      'excluded': false,
      'ui': {
        'collapsed': ['domain', 'title', 'priority'],
        'expanded': ['threats'],
      },
    });

    expect(control.displayTitle, 'فعّل المصادقة متعددة العوامل');
    expect(control.effectiveStatus, 'non-compliant');
  });
}
