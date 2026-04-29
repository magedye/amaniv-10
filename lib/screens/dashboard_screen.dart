import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/cyber_stat_card.dart';
import '../widgets/score_circle.dart';
import '../widgets/section_header.dart';

// ---------------------------------------------------------------------------
// DashboardScreen — Domain cards + stats
// ---------------------------------------------------------------------------
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        final counts = controller.statusCounts;

        return Scaffold(
          appBar: AppBar(
            title: const Text('لوحة التحكم'),
          ),
          body: ListView(
            padding: kScreenPadding,
            children: [
              // Score hero
              Center(
                child: ScoreCircle(
                  score: controller.securityScore,
                  size: 160,
                ),
              ),
              const SizedBox(height: kSpacingLg),

              // Stats row
              LayoutBuilder(
                builder: (context, constraints) {
                  int crossCount = constraints.maxWidth > 600 ? 3 : 2;
                  return GridView.count(
                    crossAxisCount: crossCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.6,
                    children: [
                      CyberStatCard(
                        label: 'مطبق',
                        count: counts['compliant'] ?? 0,
                        color: kGlowSuccess,
                        icon: LucideIcons.checkCircle2,
                      ),
                      CyberStatCard(
                        label: 'جزئي',
                        count: counts['partial'] ?? 0,
                        color: kGlowWarning,
                        icon: LucideIcons.loader,
                      ),
                      CyberStatCard(
                        label: 'غير مطبق',
                        count: counts['non-compliant'] ?? 0,
                        color: kGlowDanger,
                        icon: LucideIcons.xCircle,
                      ),
                      CyberStatCard(
                        label: 'غير مقيّم',
                        count: counts['not_assessed'] ?? 0,
                        color: kTextMuted,
                        icon: LucideIcons.helpCircle,
                      ),
                      CyberStatCard(
                        label: 'مستثنى',
                        count: counts['excluded'] ?? 0,
                        color: kCyberPurple,
                        icon: LucideIcons.eyeOff,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: kSpacingLg),

              // Domain progress cards
              SectionHeader(title: 'تقدم المجالات'),
              const SizedBox(height: kSpacingSm),
              for (final item in controller.dashboardProgress)
                _DomainCard(item: item),
              const SizedBox(height: kSpacingMd),
              Text(
                'النسبة مبنية على الضوابط غير المستثناة وحالة كل ضابط.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: kLabel(color: kTextMuted),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DomainCard extends StatelessWidget {
  const _DomainCard({required this.item});

  final dynamic item; // DashboardProgress

  Color get _color {
    if (item.completionRate >= 80) return kGlowSuccess;
    if (item.completionRate >= 50) return kGlowWarning;
    if (item.completionRate >= 30) return kCyberOrange;
    return kGlowDanger;
  }

  @override
  Widget build(BuildContext context) {
    final domainLabel = arabicDomain(item.domain);
    final percentLabel = '${item.completionRate.toStringAsFixed(0)}%';

    return Semantics(
      label: '$domainLabel، ${item.total} ضابط، نسبة التقدم $percentLabel',
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: kCardPadding,
        decoration: premiumCardDecoration(
          accent: _color,
          radius: kRadiusLg,
          lifted: false,
        ),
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
                  '${item.total} ضابط',
                  style: kLabel(color: kTextSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (item.completionRate.clamp(0, 100)) / 100,
                minHeight: 8,
                color: _color,
                backgroundColor: kBorderDim,
              ),
            ),
            const SizedBox(height: kSpacingSm),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  percentLabel,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _color,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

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
