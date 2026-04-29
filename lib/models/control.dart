class ControlUi {
  const ControlUi({
    required this.collapsed,
    required this.expanded,
  });

  final List<String> collapsed;
  final List<String> expanded;

  factory ControlUi.fromJson(Map<String, dynamic>? json) {
    return ControlUi(
      collapsed: _stringList(json?['collapsed']),
      expanded: _stringList(json?['expanded']),
    );
  }
}

class Control {
  const Control({
    required this.id,
    required this.title,
    required this.titleAr,
    required this.description,
    required this.descriptionAr,
    required this.domain,
    required this.platformEnvironment,
    required this.controlType,
    required this.controlLevel,
    required this.priority,
    required this.effort,
    required this.complexity,
    required this.riskScore,
    required this.userStatus,
    required this.quickWin,
    required this.tags,
    required this.threats,
    required this.threatsAr,
    required this.auditSteps,
    required this.auditStepsAr,
    required this.fixSteps,
    required this.fixStepsAr,
    required this.family,
    required this.parent,
    required this.duplicateCandidate,
    required this.duplicateGroup,
    required this.isGrouped,
    required this.recommendationScore,
    required this.uxLabel,
    required this.excluded,
    required this.ui,
    this.localStatus,
    this.localExcluded = false,
    this.isExpanded = false,
  });

  final String id;
  final String title;
  final String titleAr;
  final String description;
  final String descriptionAr;
  final String domain;
  final String platformEnvironment;
  final String controlType;
  final String controlLevel;
  final String priority;
  final String effort;
  final String complexity;
  final int riskScore;
  final String userStatus;
  final bool quickWin;
  final List<String> tags;
  final List<String> threats;
  final List<String> threatsAr;
  final List<String> auditSteps;
  final List<String> auditStepsAr;
  final List<String> fixSteps;
  final List<String> fixStepsAr;
  final String family;
  final String? parent;
  final bool duplicateCandidate;
  final String? duplicateGroup;
  final bool isGrouped;
  final double? recommendationScore;
  final String uxLabel;
  final bool excluded;
  final ControlUi ui;

  final String? localStatus;
  final bool localExcluded;
  final bool isExpanded;

  String get displayTitle => titleAr.trim().isNotEmpty ? titleAr : title;
  String get displayDescription =>
      descriptionAr.trim().isNotEmpty ? descriptionAr : description;
  List<String> get displayThreats => threatsAr.isNotEmpty ? threatsAr : threats;
  List<String> get displayAuditSteps =>
      auditStepsAr.isNotEmpty ? auditStepsAr : auditSteps;
  List<String> get displayFixSteps =>
      fixStepsAr.isNotEmpty ? fixStepsAr : fixSteps;
  String get effectiveStatus => _normalizedStatus(
        (localStatus == null || localStatus!.isEmpty)
            ? userStatus
            : localStatus!,
      );
  bool get effectiveExcluded => excluded || localExcluded;

  factory Control.fromJson(Map<String, dynamic> json) {
    return Control(
      id: _string(json['id']),
      title: _string(json['title']),
      titleAr: _string(json['title_ar'], fallback: _string(json['title'])),
      description: _string(json['description']),
      descriptionAr: _string(json['description_ar']),
      domain: _string(json['domain']),
      platformEnvironment: _string(json['platform_environment']),
      controlType: _string(json['control_type']),
      controlLevel: _string(json['control_level']),
      priority: _string(json['priority']),
      effort: _string(json['effort']),
      complexity: _string(json['complexity']),
      riskScore: _int(json['risk_score']),
      userStatus: _string(json['user_status'], fallback: 'not_assessed'),
      quickWin: _bool(json['quick_win']),
      tags: _stringList(json['tags']),
      threats: _stringList(json['threats']),
      threatsAr: _stringList(json['threats_ar']),
      auditSteps: _stringList(json['audit_steps']),
      auditStepsAr: _stringList(json['audit_steps_ar']),
      fixSteps: _stringList(json['fix_steps']),
      fixStepsAr: _stringList(json['fix_steps_ar']),
      family: _string(json['family']),
      parent: _nullableString(json['parent']),
      duplicateCandidate: _bool(json['duplicate_candidate']),
      duplicateGroup: _nullableString(json['duplicate_group']),
      isGrouped: _bool(json['is_grouped']),
      recommendationScore: _nullableDouble(json['recommendation_score']),
      uxLabel: _string(json['ux_label'], fallback: 'later'),
      excluded: _bool(json['excluded']),
      ui: ControlUi.fromJson(json['ui'] is Map<String, dynamic>
          ? json['ui'] as Map<String, dynamic>
          : null),
      localStatus: _nullableString(json['local_status']),
      localExcluded: _bool(json['local_excluded']),
    );
  }

  Control copyWith({
    String? id,
    String? title,
    String? titleAr,
    String? description,
    String? descriptionAr,
    String? domain,
    String? platformEnvironment,
    String? controlType,
    String? controlLevel,
    String? priority,
    String? effort,
    String? complexity,
    int? riskScore,
    String? userStatus,
    bool? quickWin,
    List<String>? tags,
    List<String>? threats,
    List<String>? threatsAr,
    List<String>? auditSteps,
    List<String>? auditStepsAr,
    List<String>? fixSteps,
    List<String>? fixStepsAr,
    String? family,
    String? parent,
    bool? duplicateCandidate,
    String? duplicateGroup,
    bool? isGrouped,
    double? recommendationScore,
    String? uxLabel,
    bool? excluded,
    ControlUi? ui,
    String? localStatus,
    bool? localExcluded,
    bool? isExpanded,
  }) {
    return Control(
      id: id ?? this.id,
      title: title ?? this.title,
      titleAr: titleAr ?? this.titleAr,
      description: description ?? this.description,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      domain: domain ?? this.domain,
      platformEnvironment: platformEnvironment ?? this.platformEnvironment,
      controlType: controlType ?? this.controlType,
      controlLevel: controlLevel ?? this.controlLevel,
      priority: priority ?? this.priority,
      effort: effort ?? this.effort,
      complexity: complexity ?? this.complexity,
      riskScore: riskScore ?? this.riskScore,
      userStatus: userStatus ?? this.userStatus,
      quickWin: quickWin ?? this.quickWin,
      tags: tags ?? this.tags,
      threats: threats ?? this.threats,
      threatsAr: threatsAr ?? this.threatsAr,
      auditSteps: auditSteps ?? this.auditSteps,
      auditStepsAr: auditStepsAr ?? this.auditStepsAr,
      fixSteps: fixSteps ?? this.fixSteps,
      fixStepsAr: fixStepsAr ?? this.fixStepsAr,
      family: family ?? this.family,
      parent: parent ?? this.parent,
      duplicateCandidate: duplicateCandidate ?? this.duplicateCandidate,
      duplicateGroup: duplicateGroup ?? this.duplicateGroup,
      isGrouped: isGrouped ?? this.isGrouped,
      recommendationScore: recommendationScore ?? this.recommendationScore,
      uxLabel: uxLabel ?? this.uxLabel,
      excluded: excluded ?? this.excluded,
      ui: ui ?? this.ui,
      localStatus: localStatus ?? this.localStatus,
      localExcluded: localExcluded ?? this.localExcluded,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'title_ar': titleAr,
      'description': description,
      'description_ar': descriptionAr,
      'domain': domain,
      'platform_environment': platformEnvironment,
      'control_type': controlType,
      'control_level': controlLevel,
      'priority': priority,
      'effort': effort,
      'complexity': complexity,
      'risk_score': riskScore,
      'user_status': effectiveStatus,
      'quick_win': quickWin,
      'tags': tags,
      'threats': threats,
      'threats_ar': threatsAr,
      'audit_steps': auditSteps,
      'audit_steps_ar': auditStepsAr,
      'fix_steps': fixSteps,
      'fix_steps_ar': fixStepsAr,
      'family': family,
      'parent': parent,
      'duplicate_candidate': duplicateCandidate,
      'duplicate_group': duplicateGroup,
      'is_grouped': isGrouped,
      'recommendation_score': recommendationScore,
      'ux_label': uxLabel,
      'excluded': excluded,
      'local_status': localStatus,
      'local_excluded': localExcluded,
      'ui': {
        'collapsed': ui.collapsed,
        'expanded': ui.expanded,
      },
    };
  }
}

String _string(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  final text = value.toString().trim();
  return text.isEmpty ? fallback : text;
}

String? _nullableString(dynamic value) {
  final text = _string(value);
  if (text.isEmpty || text == 'null') return null;
  return text;
}

int _int(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double? _nullableDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

bool _bool(dynamic value) {
  if (value is bool) return value;
  final text = value?.toString().toLowerCase().trim();
  return text == 'true' || text == '1' || text == 'yes';
}

String _normalizedStatus(String status) {
  return status == 'not_assessed' || status.trim().isEmpty
      ? 'non-compliant'
      : status;
}

List<String> _stringList(dynamic value) {
  if (value is! List) return const [];
  return value
      .map((item) => item.toString().trim())
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}
