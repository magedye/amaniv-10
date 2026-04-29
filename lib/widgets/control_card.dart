import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../models/control.dart';
import '../utils/app_formatters.dart';
import 'status_chip.dart';

// ---------------------------------------------------------------------------
// ControlCard — Cybersecurity card with left accent bar + glow
// ---------------------------------------------------------------------------
class ControlCard extends StatefulWidget {
  const ControlCard({
    super.key,
    required this.control,
    required this.onTap,
    this.trailing,
  });

  final Control control;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  State<ControlCard> createState() => _ControlCardState();
}

class _ControlCardState extends State<ControlCard> {
  bool _pressed = false;

  Color get _accent {
    return priorityColor(widget.control.priority);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    final dColor = domainColor(widget.control.domain);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: kSpacingMd,
        vertical: 6,
      ),
      child: Semantics(
        button: true,
        label: 'فتح ${widget.control.displayTitle}',
        child: Tooltip(
          message: widget.control.displayTitle,
          child: GestureDetector(
            onTapDown: (_) {
              setState(() => _pressed = true);
              HapticFeedback.lightImpact();
            },
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: () {
              setState(() => _pressed = false);
              widget.onTap();
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              constraints:
                  const BoxConstraints(minHeight: kControlCardMinHeight),
              transform: Matrix4.identity()
                ..scaleByDouble(_pressed ? 0.98 : 1.0, _pressed ? 0.98 : 1.0,
                    _pressed ? 0.98 : 1.0, 1.0),
              decoration: premiumCardDecoration(accent: accent),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(kRadiusLg),
                child: Row(
                  children: [
                    // left accent bar
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            accent.withValues(alpha: 0.95),
                            accent.withValues(alpha: 0.36),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: kCardPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        arabicDomain(widget.control.domain),
                                        style: kLabel(color: dColor).copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: kSpacingXs),
                                      Text(
                                        widget.control.displayTitle,
                                        style:
                                            kTitleMedium(color: kTextPrimary),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                if (widget.trailing != null) widget.trailing!,
                              ],
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: kSpacingSm,
                              runSpacing: 6,
                              children: [
                                _Badge(
                                  label:
                                      arabicPriority(widget.control.priority),
                                  color: priorityColor(widget.control.priority),
                                  icon: Icons.priority_high,
                                ),
                                StatusChip(
                                    status: widget.control.effectiveStatus),
                                if (widget.control.effectiveExcluded)
                                  const _Badge(
                                    label: 'مستثنى',
                                    color: kTextMuted,
                                    icon: Icons.visibility_off_outlined,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, required this.icon});

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Tooltip(
        message: label,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: kSpacingSm,
            vertical: kSpacingXs,
          ),
          decoration: subtlePanelDecoration(accent: color, radius: kRadiusSm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 3,
                height: 14,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: kSpacingXs),
              Icon(icon, size: 13, color: color.withValues(alpha: 0.85)),
              const SizedBox(width: kSpacingXs),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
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
