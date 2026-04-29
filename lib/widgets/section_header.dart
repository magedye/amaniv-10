import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

// ---------------------------------------------------------------------------
// SectionHeader — Bold section divider
// ---------------------------------------------------------------------------
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.action,
  });

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: title,
      child: Padding(
        padding: kSectionHeaderPadding,
        child: Row(
          children: [
            Container(
              width: 5,
              height: 24,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [kCyberTeal, kCyberBlue],
                ),
                borderRadius: BorderRadius.circular(99),
                boxShadow: glowShadow(kCyberTeal, blur: 12, spread: -1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: kTitleLarge(color: kTextPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (action != null) action!,
          ],
        ),
      ),
    );
  }
}
