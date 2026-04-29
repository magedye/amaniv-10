import 'package:flutter/material.dart';

class AppSettings {
  const AppSettings({
    this.theme = 'system',
    this.language = 'ar',
    this.showRiskScore = false,
    this.showTags = true,
    this.showThreats = true,
    this.showAuditSteps = true,
    this.showFixSteps = true,
    this.showColumnStatus = false,
    this.showColumnLevel = false,
    this.showColumnEffort = false,
    this.showColumnComplexity = false,
    this.showColumnType = false,
    this.showColumnPlatform = false,
    this.showColumnRiskScore = false,
    this.showColumnThreats = false,
    this.showColumnTags = false,
    this.accentColor = '#2DD4BF',
    this.backgroundColor = '#020617',
    this.enableControlEditing = false,
  });

  final String theme;
  final String language;
  final bool showRiskScore;
  final bool showTags;
  final bool showThreats;
  final bool showAuditSteps;
  final bool showFixSteps;
  final bool showColumnStatus;
  final bool showColumnLevel;
  final bool showColumnEffort;
  final bool showColumnComplexity;
  final bool showColumnType;
  final bool showColumnPlatform;
  final bool showColumnRiskScore;
  final bool showColumnThreats;
  final bool showColumnTags;
  final String accentColor;
  final String backgroundColor;
  final bool enableControlEditing;

  ThemeMode get themeMode {
    switch (theme) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  factory AppSettings.fromJson(Map<String, dynamic>? json) {
    return AppSettings(
      theme: _string(json?['theme'], fallback: 'system'),
      language: _string(json?['language'], fallback: 'ar'),
      showRiskScore: _bool(json?['show_risk_score'], fallback: false),
      showTags: _bool(json?['show_tags'], fallback: true),
      showThreats: _bool(json?['show_threats'], fallback: true),
      showAuditSteps: _bool(json?['show_audit_steps'], fallback: true),
      showFixSteps: _bool(json?['show_fix_steps'], fallback: true),
      showColumnStatus: _bool(json?['show_column_status'], fallback: false),
      showColumnLevel: _bool(json?['show_column_level'], fallback: false),
      showColumnEffort: _bool(json?['show_column_effort'], fallback: false),
      showColumnComplexity:
          _bool(json?['show_column_complexity'], fallback: false),
      showColumnType: _bool(json?['show_column_type'], fallback: false),
      showColumnPlatform: _bool(json?['show_column_platform'], fallback: false),
      showColumnRiskScore:
          _bool(json?['show_column_risk_score'], fallback: false),
      showColumnThreats: _bool(json?['show_column_threats'], fallback: false),
      showColumnTags: _bool(json?['show_column_tags'], fallback: false),
      accentColor: _string(json?['accent_color'], fallback: '#2DD4BF'),
      backgroundColor: _string(json?['background_color'], fallback: '#020617'),
      enableControlEditing:
          _bool(json?['enable_control_editing'], fallback: false),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'theme': theme,
      'language': language,
      'show_risk_score': showRiskScore,
      'show_tags': showTags,
      'show_threats': showThreats,
      'show_audit_steps': showAuditSteps,
      'show_fix_steps': showFixSteps,
      'show_column_status': showColumnStatus,
      'show_column_level': showColumnLevel,
      'show_column_effort': showColumnEffort,
      'show_column_complexity': showColumnComplexity,
      'show_column_type': showColumnType,
      'show_column_platform': showColumnPlatform,
      'show_column_risk_score': showColumnRiskScore,
      'show_column_threats': showColumnThreats,
      'show_column_tags': showColumnTags,
      'accent_color': accentColor,
      'background_color': backgroundColor,
      'enable_control_editing': enableControlEditing,
    };
  }

  AppSettings copyWith({
    String? theme,
    String? language,
    bool? showRiskScore,
    bool? showTags,
    bool? showThreats,
    bool? showAuditSteps,
    bool? showFixSteps,
    bool? showColumnStatus,
    bool? showColumnLevel,
    bool? showColumnEffort,
    bool? showColumnComplexity,
    bool? showColumnType,
    bool? showColumnPlatform,
    bool? showColumnRiskScore,
    bool? showColumnThreats,
    bool? showColumnTags,
    String? accentColor,
    String? backgroundColor,
    bool? enableControlEditing,
  }) {
    return AppSettings(
      theme: theme ?? this.theme,
      language: language ?? this.language,
      showRiskScore: showRiskScore ?? this.showRiskScore,
      showTags: showTags ?? this.showTags,
      showThreats: showThreats ?? this.showThreats,
      showAuditSteps: showAuditSteps ?? this.showAuditSteps,
      showFixSteps: showFixSteps ?? this.showFixSteps,
      showColumnStatus: showColumnStatus ?? this.showColumnStatus,
      showColumnLevel: showColumnLevel ?? this.showColumnLevel,
      showColumnEffort: showColumnEffort ?? this.showColumnEffort,
      showColumnComplexity: showColumnComplexity ?? this.showColumnComplexity,
      showColumnType: showColumnType ?? this.showColumnType,
      showColumnPlatform: showColumnPlatform ?? this.showColumnPlatform,
      showColumnRiskScore: showColumnRiskScore ?? this.showColumnRiskScore,
      showColumnThreats: showColumnThreats ?? this.showColumnThreats,
      showColumnTags: showColumnTags ?? this.showColumnTags,
      accentColor: accentColor ?? this.accentColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      enableControlEditing: enableControlEditing ?? this.enableControlEditing,
    );
  }
}

String _string(dynamic value, {required String fallback}) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty ? fallback : text;
}

bool _bool(dynamic value, {required bool fallback}) {
  if (value is bool) return value;
  final text = value?.toString().toLowerCase().trim();
  if (text == 'true') return true;
  if (text == 'false') return false;
  return fallback;
}
