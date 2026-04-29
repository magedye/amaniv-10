import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_theme.dart';
import '../utils/app_formatters.dart';

class StatusSelector extends StatelessWidget {
  const StatusSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const statuses = ['compliant', 'partial', 'non-compliant'];

    return Semantics(
      label: 'اختيار حالة التطبيق',
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: subtlePanelDecoration(radius: 14),
        child: Wrap(
          spacing: kSpacingSm,
          runSpacing: kSpacingSm,
          children: statuses.map((status) {
            final selected = value == status;
            final color = statusColor(status);
            final label = arabicStatus(status);

            return Semantics(
              button: true,
              selected: selected,
              label: label,
              child: Tooltip(
                message: label,
                child: InkWell(
                  borderRadius: BorderRadius.circular(kRadiusSm),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onChanged(status);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    constraints: const BoxConstraints(minHeight: kMinTapTarget),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: selected
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                color.withValues(alpha: 0.24),
                                color.withValues(alpha: 0.10),
                              ],
                            )
                          : null,
                      color:
                          selected ? null : kElevated.withValues(alpha: 0.32),
                      borderRadius: BorderRadius.circular(kRadiusSm),
                      border: Border.all(
                        color:
                            selected ? color : kBorder.withValues(alpha: 0.80),
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.20),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ]
                          : const [],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          selected
                              ? Icons.radio_button_checked
                              : Icons.circle_outlined,
                          color: selected ? color : kTextMuted,
                          size: kIconSizeSm,
                        ),
                        const SizedBox(width: 7),
                        Container(
                          width: 2,
                          height: 18,
                          decoration: BoxDecoration(
                            color:
                                color.withValues(alpha: selected ? 0.95 : 0.40),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(width: 7),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 160),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected ? color : kTextSecondary,
                              fontWeight:
                                  selected ? FontWeight.w900 : FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
