import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/app_data.dart';

class AppDataService {
  static final AppDataService instance = AppDataService._();
  AppDataService._();

  AppData? _cache;

  Future<AppData> loadAppData() async {
    if (_cache != null) return _cache!;

    try {
      final raw = await rootBundle.loadString('assets/data/amani-ui-ready.json',
          cache: true);
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Root JSON is not an object');
      }
      _cache = AppData.fromJson(_trimJson(decoded));
      return _cache!;
    } catch (error) {
      throw AppDataException('تعذر تحميل بيانات AMANI المحلية: $error');
    }
  }

  dynamic _trimJson(dynamic value) {
    if (value is String) return value.trim();
    if (value is List) return value.map(_trimJson).toList(growable: false);
    if (value is Map<String, dynamic>) {
      return value.map((key, child) => MapEntry(key.trim(), _trimJson(child)));
    }
    return value;
  }
}

class AppDataException implements Exception {
  const AppDataException(this.message);
  final String message;

  @override
  String toString() => message;
}
