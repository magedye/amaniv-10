import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../utils/app_formatters.dart';

// ---------------------------------------------------------------------------
// ProgressRow — Domain progress with gradient bar
// ---------------------------------------------------------------------------
class ProgressRow extends StatelessWidget {
  const ProgressRow({
    super.key,
    required this.domain,
    required this.count,
    required this.rate,
  });

  final String domain;
  final int count;
  final double rate;

  Color get _barColor {
    if (rate >= 80) return kGlowSuccess;
    if (rate >= 50) return kGlowWarning;
    if (rate >= 30) return kCyberOrange;
    return kGlowDanger;
  }

  @override
  Widget build(BuildContext context) {
    final color = _barColor;
    final value = (rate.clamp(0, 100)) / 100;
    final domainLabel = arabicDomain(domain);
    final percentLabel = '${rate.toStringAsFixed(0)}%';

    return Semantics(
      label: '$domainLabel، $count ضابط، نسبة التقدم $percentLabel',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: kSpacingSm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTapTarget),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      domainLabel,
                      style: kTitleMedium(color: kTextPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '$count ضابط',
                    style: kLabel(color: kTextSecondary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    percentLabel,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: kSpacingSm),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  color: color,
                  backgroundColor: kBorderDim,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
