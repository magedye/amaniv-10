import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

// ---------------------------------------------------------------------------
// EmptyState — Shield icon for secure state
// ---------------------------------------------------------------------------
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.inbox_outlined,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: subtitle == null ? title : '$title. $subtitle',
        child: Padding(
          padding: const EdgeInsets.all(kSpacingXl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(kSpacingXl),
              decoration: premiumCardDecoration(
                accent: kCyberTeal,
                radius: kRadiusXl,
                lifted: false,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: kCyberTeal.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                      border:
                          Border.all(color: kCyberTeal.withValues(alpha: 0.24)),
                    ),
                    child: Icon(icon, size: 38, color: kCyberTeal),
                  ),
                  const SizedBox(height: kSpacingMd),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: kTitleMedium(color: kTextPrimary),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: kSpacingSm),
                    Text(
                      subtitle!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: kLabel(color: kTextSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
