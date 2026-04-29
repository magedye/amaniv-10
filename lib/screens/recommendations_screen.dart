import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../engine/recommendation_engine.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_header.dart';
import 'control_detail_screen.dart';

// ---------------------------------------------------------------------------
// RecommendationsScreen — Action Center
// ---------------------------------------------------------------------------
class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        final recommendations = controller.recommendations;
        return Scaffold(
          appBar: AppBar(title: const Text('مركز الإجراءات')),
          body: recommendations.isEmpty
              ? const EmptyState(
                  title: 'نظامك مؤمن حالياً',
                  subtitle: 'كل الضوابط المهمة مطبقة أو مستثناة.',
                  icon: LucideIcons.shieldCheck,
                )
              : ListView(
                  padding: const EdgeInsets.only(bottom: kSpacingLg),
                  children: [
                    _ActionSection(
                      title: 'مهم الآن',
                      items: recommendations.criticalNow,
                      accent: kGlowDanger,
                      glowColor: kGlowDanger,
                      icon: LucideIcons.alertTriangle,
                    ),
                    _ActionSection(
                      title: 'الخطوات التالية',
                      items: [
                        ...recommendations.quickWins,
                        ...recommendations.nextSteps,
                      ],
                      accent: kCyberBlue,
                      glowColor: kCyberBlue,
                      icon: LucideIcons.arrowRightCircle,
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _ActionSection extends StatelessWidget {
  const _ActionSection({
    required this.title,
    required this.items,
    required this.accent,
    required this.glowColor,
    required this.icon,
  });

  final String title;
  final List<RecommendationItem> items;
  final Color accent;
  final Color glowColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title),
        for (final item in items)
          _ActionCard(
            item: item,
            accent: accent,
            glowColor: glowColor,
            icon: icon,
          ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.item,
    required this.accent,
    required this.glowColor,
    required this.icon,
  });

  final RecommendationItem item;
  final Color accent;
  final Color glowColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final control = item.control;

    return Semantics(
      label: '${control.displayTitle}. ${item.reason}',
      button: true,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(horizontal: kSpacingMd, vertical: 6),
        child: Container(
          decoration: premiumCardDecoration(accent: accent),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(kRadiusLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // top accent bar
                Container(height: 3, color: accent),
                Padding(
                  padding: kCardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(kSpacingSm),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, size: kIconSizeMd, color: accent),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  control.displayTitle,
                                  style: kTitleMedium(color: kTextPrimary),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: kSpacingSm,
                                  runSpacing: kSpacingXs,
                                  children: [
                                    _MiniBadge(
                                      label: arabicDomain(control.domain),
                                      color: kTextSecondary,
                                    ),
                                    _MiniBadge(
                                      label: arabicLevel(control.controlLevel),
                                      color: levelColor(control.controlLevel),
                                    ),
                                    _MiniBadge(
                                      label:
                                          'درجة ${item.score.toStringAsFixed(0)}',
                                      color: kCyberTeal,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.reason,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: kBody(color: kTextSecondary),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Tooltip(
                          message: 'فتح إجراء ${control.displayTitle}',
                          child: FilledButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ControlDetailScreen(
                                    controlId: item.control.id),
                              ),
                            ),
                            icon: const Icon(LucideIcons.arrowLeft, size: 16),
                            label: const Text('الإجراء'),
                            style: FilledButton.styleFrom(
                              backgroundColor: accent.withValues(alpha: 0.15),
                              foregroundColor: accent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: kSpacingSm, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 140),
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
      ),
    );
  }
}
