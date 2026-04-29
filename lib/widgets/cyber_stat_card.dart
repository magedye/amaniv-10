import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

// ---------------------------------------------------------------------------
// CyberStatCard — compact stat card with glow accent
// ---------------------------------------------------------------------------
class CyberStatCard extends StatelessWidget {
  const CyberStatCard({
    super.key,
    required this.label,
    required this.count,
    required this.color,
    this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $count',
      child: Container(
        margin: const EdgeInsets.only(bottom: kSpacingSm),
        constraints: const BoxConstraints(minHeight: kStatCardMinHeight),
        decoration: premiumCardDecoration(
          accent: color,
          radius: kRadiusMd,
          lifted: false,
        ),
        child: Padding(
          padding: kCardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (icon != null)
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.only(end: kSpacingSm),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: color.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Icon(icon, size: kIconSizeMd, color: color),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: kSpacingSm),
              Text(
                '$count',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
