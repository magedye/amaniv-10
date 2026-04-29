import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_formatters.dart';
import '../widgets/control_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/progress_row.dart';
import '../widgets/section_header.dart';
import 'control_detail_screen.dart';
import 'domain_controls_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        if (controller.loading) {
          return const Scaffold(
            backgroundColor: kBackground,
            body: _LoadingHome(),
          );
        }
        if (controller.error != null) {
          return Scaffold(
            body: EmptyState(
              title: 'تعذر تحميل البيانات',
              subtitle: controller.error,
              icon: LucideIcons.alertTriangle,
            ),
          );
        }

        final suggestedControls = controller.controls
            .where((control) =>
                control.effectiveStatus == 'non-compliant' &&
                (control.priority == 'critical' || control.priority == 'high'))
            .take(6)
            .toList(growable: false);

        return Scaffold(
          body: RefreshIndicator(
            color: kCyberTeal,
            backgroundColor: kCardBg,
            onRefresh: controller.loadData,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SafeArea(
                    bottom: false,
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const _BrandHeader(),
                              const SizedBox(height: 18),
                              _HeroCards(controller: controller),
                              const SizedBox(height: 24),
                              _DomainGrid(controller: controller),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (suggestedControls.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: SectionHeader(
                          title: 'الخطوات المقترحة',
                        ),
                      ),
                    ),
                  ),
                if (suggestedControls.isNotEmpty)
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final control = suggestedControls[index];
                        return Center(
                          heightFactor: 1,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1240),
                            child: ControlCard(
                              control: control,
                              onTap: () => _openDetail(context, control.id),
                            ),
                          ),
                        );
                      },
                      childCount: suggestedControls.length,
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: const SectionHeader(title: 'ملخص المجالات'),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: kCardBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: kBorder),
                        ),
                        child: Column(
                          children: [
                            for (final item
                                in controller.dashboardProgress.take(6))
                              ProgressRow(
                                domain: item.domain,
                                count: item.total,
                                rate: item.completionRate,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, String controlId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ControlDetailScreen(controlId: controlId),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('Amani', style: kTitleLarge(color: kTextPrimary)),
            Text('أماني', style: kLabel(color: kTextSecondary)),
          ],
        ),
        const SizedBox(width: 10),
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: kCyberTeal.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kCyberTeal.withValues(alpha: 0.36)),
          ),
          child: const Icon(
            LucideIcons.shieldCheck,
            color: kCyberTeal,
            size: 19,
          ),
        ),
      ],
    );
  }
}

class _HeroCards extends StatelessWidget {
  const _HeroCards({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 940) {
          return SizedBox(
            height: 336,
            child: Row(
              children: [
                Expanded(child: _ProgressSummaryCard(controller: controller)),
                const SizedBox(width: 20),
                Expanded(
                    child: _OverallScoreCard(score: controller.securityScore)),
                const SizedBox(width: 20),
                Expanded(
                  child: _DomainSnapshotCard(
                    items: controller.dashboardProgress,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _OverallScoreCard(score: controller.securityScore),
            const SizedBox(height: 14),
            _ProgressSummaryCard(controller: controller),
            const SizedBox(height: 14),
            _DomainSnapshotCard(items: controller.dashboardProgress),
          ],
        );
      },
    );
  }
}

class _ProgressSummaryCard extends StatelessWidget {
  const _ProgressSummaryCard({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final counts = controller.statusCounts;
    final total = controller.controls.length;
    final completed = (counts['compliant'] ?? 0) + (counts['partial'] ?? 0);
    final progress = total == 0 ? 0.0 : completed / total;
    double priorityRate(String priority) {
      final controls = controller.controls
          .where((control) =>
              control.priority == priority && !control.effectiveExcluded)
          .toList(growable: false);
      if (controls.isEmpty) return 0;
      return controls
              .where((control) => control.effectiveStatus == 'compliant')
              .length /
          controls.length;
    }

    return _DashboardCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'تقدمك',
            style: kTitleLarge(color: kCyberPurple).copyWith(fontSize: 21),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              text: 'أكملت ',
              children: [
                TextSpan(
                  text: '$completed',
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(text: ' من أصل $total عنصر'),
              ],
            ),
            style: kBody(color: kTextSecondary).copyWith(fontSize: 15),
          ),
          const SizedBox(height: 14),
          _LinearMeter(value: progress, color: kCyberPurple),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _TierGauge(
                  label: arabicPriority('critical'),
                  value: priorityRate('critical'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TierGauge(
                  label: arabicPriority('high'),
                  value: priorityRate('high'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TierGauge(
                  label: arabicPriority('medium'),
                  value: priorityRate('medium'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'تابع تطبيق الضوابط وابدأ بالتوصيات السريعة لرفع نسبة أماني.',
            style: kBody(color: kTextSecondary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _OverallScoreCard extends StatelessWidget {
  const _OverallScoreCard({required this.score});

  final double score;

  Color get _scoreColor {
    if (score < 40) return kGlowDanger;
    if (score < 70) return kGlowWarning;
    return kGlowSuccess;
  }

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0.0, 100.0);
    final color = _scoreColor;

    return _DashboardCard(
      highlighted: true,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.42)),
              boxShadow: glowShadow(color, blur: 22, spread: 1),
            ),
            child: Icon(LucideIcons.shieldCheck, color: color, size: 30),
          ),
          const SizedBox(height: 22),
          Text(
            '${clamped.toStringAsFixed(0)}%',
            style: const TextStyle(
              color: kTextPrimary,
              fontSize: 62,
              fontWeight: FontWeight.w900,
              height: 0.95,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'النسبة الإجمالية للتطبيق',
            style: kTitleMedium(color: kTextPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'Amani | أماني',
            style: kLabel(color: kTextSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 22),
          _LinearMeter(value: clamped / 100, color: color, height: 10),
        ],
      ),
    );
  }
}

class _DomainSnapshotCard extends StatelessWidget {
  const _DomainSnapshotCard({required this.items});

  final List<DashboardProgress> items;

  @override
  Widget build(BuildContext context) {
    return _DashboardCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'حالة المجالات',
            style: kTitleMedium(color: kTextPrimary).copyWith(fontSize: 18),
          ),
          const SizedBox(height: 13),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                'لا توجد بيانات متاحة',
                style: kBody(color: kTextSecondary),
              ),
            )
          else
            for (final item in items.take(9)) ...[
              _DomainMiniRow(item: item),
              const SizedBox(height: 9),
            ],
        ],
      ),
    );
  }
}

class _DomainMiniRow extends StatelessWidget {
  const _DomainMiniRow({required this.item});

  final DashboardProgress item;

  @override
  Widget build(BuildContext context) {
    final color = _domainColor(item.domain);
    final domainLabel = arabicDomain(item.domain);

    return Semantics(
      label: '$domainLabel، ${item.completionRate.toStringAsFixed(0)}%',
      child: Row(
        children: [
          Icon(_domainIcon(item.domain), size: kIconSizeSm, color: color),
          const SizedBox(width: kSpacingSm),
          Expanded(
            flex: 8,
            child: Text(
              domainLabel,
              maxLines: 1,
              style: kBody(color: kTextPrimary).copyWith(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 7,
            child: _LinearMeter(
              value: item.completionRate / 100,
              color: color,
              height: 8,
            ),
          ),
        ],
      ),
    );
  }
}

class _DomainGrid extends StatelessWidget {
  const _DomainGrid({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final items = controller.dashboardProgress;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 980
            ? 3
            : constraints.maxWidth >= 640
                ? 2
                : 1;
        const gap = 18.0;
        final width = (constraints.maxWidth - (gap * (columns - 1))) / columns;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'مجالات أماني',
                style: kTitleLarge(color: kTextPrimary),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final item in items)
                  SizedBox(
                    width: width,
                    child: _DomainCard(
                      item: item,
                      onTap: () {
                        controller.clearColumnFilters(keepDomain: false);
                        controller.setDomainFilter(item.domain);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DomainControlsScreen(
                              domain: item.domain,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DomainCard extends StatelessWidget {
  const _DomainCard({
    required this.item,
    required this.onTap,
  });

  final DashboardProgress item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _domainColor(item.domain);
    final status = _domainStatus(item.completionRate);
    final domainLabel = arabicDomain(item.domain);

    return Material(
      color: Colors.transparent,
      child: Semantics(
        button: true,
        label: '$domainLabel، $status، ${item.total} عنصر',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Ink(
            height: 114,
            decoration: premiumCardDecoration(accent: color, radius: 14),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 78,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_domainIcon(item.domain), size: 48, color: color),
                        const SizedBox(height: kSpacingSm),
                        Text(
                          '${item.total} عنصر',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: color,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                domainLabel,
                                style: kTitleMedium(color: color).copyWith(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: kSpacingSm),
                            Text(
                              status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: kLabel(color: kTextMuted).copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: kSpacingSm),
                        Text(
                          _domainDescription(item.domain),
                          style: kBody(color: kTextSecondary).copyWith(
                            fontSize: 15,
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard({
    required this.child,
    this.highlighted = false,
  });

  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 290),
      padding: const EdgeInsets.all(16),
      decoration: premiumCardDecoration(
        accent: highlighted ? kCyberTeal : null,
        radius: 14,
      ),
      child: child,
    );
  }
}

class _LinearMeter extends StatelessWidget {
  const _LinearMeter({
    required this.value,
    required this.color,
    this.height = 8,
  });

  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeOutCubic,
        builder: (context, animatedValue, _) {
          return LinearProgressIndicator(
            value: animatedValue,
            minHeight: height,
            color: color,
            backgroundColor: Colors.white.withValues(alpha: 0.16),
          );
        },
      ),
    );
  }
}

class _TierGauge extends StatelessWidget {
  const _TierGauge({
    required this.label,
    required this.value,
  });

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 94,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: subtlePanelDecoration(radius: 13),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 62,
            height: 34,
            child: CustomPaint(
              painter: _ArcGaugePainter(value: value.clamp(0.0, 1.0)),
            ),
          ),
          const Spacer(),
          Text(
            label,
            style: kBody(color: kTextPrimary).copyWith(fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  const _ArcGaugePainter({required this.value});

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 3.0;
    final rect = Rect.fromLTWH(
      strokeWidth,
      strokeWidth,
      size.width - (strokeWidth * 2),
      (size.height * 2) - (strokeWidth * 2),
    );
    final trackPaint = Paint()
      ..color = kTextSecondary.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    final valuePaint = Paint()
      ..color = kCyberTeal
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);
    canvas.drawArc(rect, math.pi, math.pi * value, false, valuePaint);
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}

Color _domainColor(String domain) {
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
  return colors[domain] ?? kCyberTeal;
}

IconData _domainIcon(String domain) {
  const icons = {
    'identity': LucideIcons.keyRound,
    'devices': LucideIcons.smartphone,
    'apps': LucideIcons.layoutGrid,
    'communication': LucideIcons.messagesSquare,
    'network': LucideIcons.network,
    'data': LucideIcons.database,
    'human': LucideIcons.user,
    'physical': LucideIcons.building2,
    'incident_response': LucideIcons.siren,
  };
  return icons[domain] ?? LucideIcons.shield;
}

String _domainDescription(String domain) {
  const descriptions = {
    'identity': 'حماية الحسابات وكلمات المرور وتسجيل الدخول.',
    'devices': 'تأمين الجوالات والحواسيب والأجهزة الشخصية.',
    'apps': 'تقليل مخاطر التطبيقات والصلاحيات والتتبع.',
    'communication': 'الحفاظ على خصوصية الرسائل والتواصل.',
    'network': 'تعزيز أمان الشبكات والاتصال بالإنترنت.',
    'data': 'حماية البيانات والنسخ الاحتياطي والمشاركة.',
    'human': 'رفع الوعي وتقليل أخطاء الاستخدام اليومية.',
    'physical': 'حماية الوصول المادي والأجهزة في الواقع.',
    'incident_response': 'الاستعداد للتعامل مع الحوادث والتعافي.',
  };
  return descriptions[domain] ?? 'ضوابط أمان مخصصة لهذا المجال.';
}

String _domainStatus(double completionRate) {
  if (completionRate <= 0) return 'لم يبدأ بعد';
  if (completionRate < 40) return 'قيد التحسين';
  if (completionRate < 80) return 'تقدم جيد';
  return 'مكتمل تقريباً';
}

class _LoadingHome extends StatelessWidget {
  const _LoadingHome();

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _BrandHeader(),
                      const SizedBox(height: 18),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 940;
                          if (isWide) {
                            return SizedBox(
                              height: 336,
                              child: Row(
                                children: const [
                                  Expanded(child: _SkeletonDashboardCard()),
                                  SizedBox(width: 20),
                                  Expanded(child: _SkeletonDashboardCard()),
                                  SizedBox(width: 20),
                                  Expanded(child: _SkeletonDashboardCard()),
                                ],
                              ),
                            );
                          }

                          return const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _SkeletonDashboardCard(),
                              SizedBox(height: 14),
                              _SkeletonDashboardCard(),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SkeletonDashboardCard extends StatelessWidget {
  const _SkeletonDashboardCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 290,
      decoration: BoxDecoration(
        color: const Color(0xFF222831),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}
