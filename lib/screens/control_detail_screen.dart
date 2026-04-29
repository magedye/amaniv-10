import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_formatters.dart';
import '../widgets/status_selector.dart';
import 'control_editor_screen.dart';

// ---------------------------------------------------------------------------
// ControlDetailScreen — Cyber detail with domain header
// ---------------------------------------------------------------------------
class ControlDetailScreen extends StatelessWidget {
  const ControlDetailScreen({super.key, required this.controlId});

  final String controlId;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        final control = controller.controlById(controlId);
        if (control == null) {
          return const Scaffold(
            body: Center(
                child: Text('الضابط غير موجود',
                    style: TextStyle(color: kTextPrimary))),
          );
        }
        final settings = controller.settings;

        return Scaffold(
          backgroundColor: kBackground,
          appBar: AppBar(
            title: Text(
              control.displayTitle,
              style: const TextStyle(fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (settings.enableControlEditing)
                IconButton(
                  tooltip: 'تعديل الضابط',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ControlEditorScreen(control: control),
                    ),
                  ),
                  icon: const Icon(LucideIcons.pencil, size: 18),
                ),
            ],
          ),
          body: ListView(
            padding: kScreenPadding,
            children: [
              // Domain header card
              Semantics(
                label: control.displayTitle,
                header: true,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: premiumCardDecoration(
                      accent: domainColor(control.domain)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        control.displayTitle,
                        style: kTitleLarge(color: kTextPrimary),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: kSpacingSm),
                      Text(
                        control.displayDescription,
                        style:
                            kBody(color: kTextSecondary).copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: kSpacingSm,
                        runSpacing: kSpacingSm,
                        children: [
                          _DetailChip(
                            icon: LucideIcons.folder,
                            label: arabicDomain(control.domain),
                            color: domainColor(control.domain),
                          ),
                          _DetailChip(
                            icon: LucideIcons.clock,
                            label: arabicEffort(control.effort),
                          ),
                          _DetailChip(
                            icon: LucideIcons.flag,
                            label: arabicPriority(control.priority),
                            color: priorityColor(control.priority),
                          ),
                          if (control.effectiveExcluded)
                            _DetailChip(
                              icon: LucideIcons.eyeOff,
                              label: 'مستثنى',
                              color: kTextMuted,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: kSpacingMd),

              // Status selector
              Container(
                padding: kCardPadding,
                decoration: premiumCardDecoration(lifted: false),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('حالة التطبيق',
                        style: kTitleMedium(color: kTextPrimary)),
                    const SizedBox(height: 12),
                    StatusSelector(
                      value: control.effectiveStatus,
                      onChanged: (status) {
                        HapticFeedback.mediumImpact();
                        controller.updateStatus(control.id, status);
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          LucideIcons.eyeOff,
                          size: 16,
                          color: kTextMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'استثناء من التقييم',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: kLabel(color: kTextSecondary),
                          ),
                        ),
                        Switch(
                          value: control.effectiveExcluded,
                          activeThumbColor: kTextSecondary,
                          activeTrackColor:
                              kTextSecondary.withValues(alpha: 0.25),
                          inactiveTrackColor: kBorder,
                          onChanged: (_) {
                            HapticFeedback.mediumImpact();
                            controller.toggleExclude(control.id);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: kSpacingMd),

              // Detail sections
              if (settings.showThreats)
                _ListSection(
                  title: 'المخاطر المحتملة',
                  items: control.displayThreats,
                  icon: LucideIcons.alertTriangle,
                  accent: kGlowDanger,
                ),
              if (settings.showAuditSteps)
                _ListSection(
                  title: 'طريقة التحقق',
                  items: control.displayAuditSteps,
                  icon: LucideIcons.clipboardCheck,
                  accent: kCyberBlue,
                ),
              if (settings.showFixSteps)
                _ListSection(
                  title: 'خطوات المعالجة',
                  items: control.displayFixSteps,
                  icon: LucideIcons.wrench,
                  accent: kGlowSuccess,
                ),
              if (settings.showTags) _Tags(tags: control.tags),
              if (settings.showRiskScore)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: kCardPadding,
                  decoration:
                      premiumCardDecoration(accent: kCyberTeal, lifted: false),
                  child: Row(
                    children: [
                      Icon(LucideIcons.gauge, color: kCyberTeal),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(
                        'درجة الخطر',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: kTitleMedium(color: kTextPrimary),
                      )),
                      Text('${control.riskScore}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: kTextPrimary,
                          )),
                    ],
                  ),
                ),
              const SizedBox(height: kSpacingLg),
            ],
          ),
        );
      },
    );
  }
}

class _DetailChip extends StatelessWidget {
  const _DetailChip({
    required this.icon,
    required this.label,
    this.color,
  });

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? kTextSecondary;
    return Tooltip(
      message: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: subtlePanelDecoration(accent: c, radius: kRadiusSm),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: c),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListSection extends StatelessWidget {
  const _ListSection({
    required this.title,
    required this.items,
    required this.icon,
    required this.accent,
  });

  final String title;
  final List<String> items;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Semantics(
      label: title,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: premiumCardDecoration(accent: accent, lifted: false),
        child: Padding(
          padding: kCardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(kSpacingSm),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: kTitleMedium(color: kTextPrimary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(item, style: kBody(color: kTextSecondary)),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tags extends StatelessWidget {
  const _Tags({required this.tags});

  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الوسوم والكلمات المفتاحية',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: kTitleMedium(color: kTextPrimary),
          ),
          const SizedBox(height: kSpacingSm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in tags)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: kElevated.withValues(alpha: 0.76),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: kBorder.withValues(alpha: 0.86)),
                  ),
                  child: Text(
                    tag,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kLabel(color: kTextSecondary),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
