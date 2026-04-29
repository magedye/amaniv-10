import 'package:flutter/material.dart';

import '../utils/app_formatters.dart';
import '../../theme/app_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(status);
    final label = arabicStatus(status);
    return Semantics(
      label: 'الحالة: $label',
      child: Tooltip(
        message: label,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: kSpacingSm,
            vertical: 5,
          ),
          decoration: subtlePanelDecoration(accent: color, radius: 999),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: glowShadow(color, blur: 8, spread: -1),
                ),
              ),
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
