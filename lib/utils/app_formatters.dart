import 'package:flutter/material.dart';

String arabicDomain(String value) {
  const map = {
    'identity': 'الهوية',
    'devices': 'الأجهزة',
    'apps': 'التطبيقات',
    'communication': 'التواصل',
    'network': 'الشبكة',
    'data': 'البيانات',
    'human': 'السلوك',
    'physical': 'الحماية المادية',
    'incident_response': 'الاستجابة',
  };
  return map[value] ?? value;
}

String arabicPriority(String value) {
  const map = {
    'critical': 'حرج',
    'high': 'عال',
    'medium': 'متوسط',
    'low': 'منخفض',
  };
  return map[value] ?? value;
}

String arabicStatus(String value) {
  const map = {
    'compliant': 'مكتمل',
    'partial': 'جزئي',
    'non-compliant': 'غير مطبق',
    'not_assessed': 'غير مطبق',
  };
  return map[value] ?? value;
}

Color statusColor(String status) {
  switch (status) {
    case 'compliant':
      return const Color(0xFF34D399);
    case 'partial':
      return const Color(0xFFFBBF24);
    case 'non-compliant':
    case 'not_assessed':
      return const Color(0xFFF87171);
    default:
      return Colors.blueGrey;
  }
}

String arabicEffort(String value) {
  const map = {
    'low': 'سهل',
    'medium': 'متوسط',
    'high': 'صعب',
  };
  return map[value] ?? value;
}

String arabicComplexity(String value) {
  const map = {
    'low': 'بسيط',
    'medium': 'متوسط',
    'high': 'معقد',
  };
  return map[value] ?? value;
}

String arabicLevel(String value) {
  const map = {
    'technical': 'تقني',
    'behavioral': 'سلوكي',
    'strategic': 'استراتيجي',
    'essential': 'تقني',
    'optional': 'سلوكي',
    'advanced': 'استراتيجي',
    'Technical': 'تقني',
    'Behavioral': 'سلوكي',
    'Strategic': 'استراتيجي',
  };
  return map[value] ?? value;
}

String arabicControlType(String value) {
  const map = {
    'preventive': 'وقائي',
    'detective': 'كاشف',
    'corrective': 'تصحيحي',
    'governance': 'حوكمة',
    'technical': 'تقني',
    'behavioral': 'سلوكي',
    'process': 'إجرائي',
  };
  return map[value] ?? value;
}

String arabicPlatform(String value) {
  const map = {
    'all': 'الكل',
    'mobile': 'الجوال',
    'desktop': 'سطح المكتب',
    'web': 'الويب',
    'cloud': 'السحابة',
    'network': 'الشبكة',
    'physical': 'مادي',
  };
  return map[value] ?? value;
}

Color priorityColor(String priority) {
  switch (priority) {
    case 'critical':
      return const Color(0xFFF87171);
    case 'high':
      return const Color(0xFFFBBF24);
    case 'medium':
      return const Color(0xFFF97316);
    case 'low':
      return const Color(0xFF34D399);
    default:
      return Colors.blueGrey;
  }
}

Color domainColor(String domain) {
  const colors = {
    'identity': Color(0xFFFFD11A),
    'devices': Color(0xFFFF66C4),
    'apps': Color(0xFF38D6E8),
    'communication': Color(0xFF2DD4BF),
    'network': Color(0xFFA78BFA),
    'data': Color(0xFF60A5FA),
    'human': Color(0xFFFF8A5B),
    'physical': Color(0xFF34D399),
    'incident_response': Color(0xFFF87171),
  };
  return colors[domain] ?? const Color(0xFF2DD4BF);
}

Color levelColor(String level) {
  switch (level) {
    case 'technical':
    case 'essential':
      return const Color(0xFF2DD4BF);
    case 'behavioral':
    case 'optional':
      return const Color(0xFFFF8A5B);
    case 'strategic':
    case 'advanced':
      return const Color(0xFFA78BFA);
    default:
      return Colors.blueGrey;
  }
}
