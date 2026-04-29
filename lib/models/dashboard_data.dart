class DashboardData {
  const DashboardData({
    required this.totalControls,
    required this.domains,
  });

  final int totalControls;
  final List<DashboardDomain> domains;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final domainsJson = json['domains'];
    return DashboardData(
      totalControls: _int(json['total_controls']),
      domains: domainsJson is List
          ? domainsJson
              .whereType<Map<String, dynamic>>()
              .map(DashboardDomain.fromJson)
              .toList(growable: false)
          : const [],
    );
  }
}

class DashboardDomain {
  const DashboardDomain({
    required this.name,
    required this.count,
    required this.completionRate,
  });

  final String name;
  final int count;
  final double completionRate;

  factory DashboardDomain.fromJson(Map<String, dynamic> json) {
    return DashboardDomain(
      name: json['name']?.toString().trim() ?? '',
      count: _int(json['count']),
      completionRate: _double(json['completion_rate']),
    );
  }
}

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
