import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../models/control.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_formatters.dart';
import '../widgets/control_card.dart';
import '../widgets/section_header.dart';
import 'control_detail_screen.dart';

// ---------------------------------------------------------------------------
// LearningPathsScreen — Redesigned paths
// ---------------------------------------------------------------------------
class LearningPathsScreen extends StatelessWidget {
  const LearningPathsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('المسارات التعليمية')),
          body: ListView(
            padding: const EdgeInsets.only(bottom: kSpacingLg),
            children: [
              if (controller.beginnerPath != null) ...[
                SectionHeader(title: controller.beginnerPath!.title),
                for (final control in controller.beginnerPath!.steps)
                  ControlCard(
                    control: control,
                    onTap: () => _open(context, control),
                  ),
              ],
              const SectionHeader(title: 'المسارات المتقدمة'),
              for (final path in controller.learningPaths)
                _PathCard(path: path),
            ],
          ),
        );
      },
    );
  }

  void _open(BuildContext context, Control control) {
    Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => ControlDetailScreen(controlId: control.id)),
    );
  }
}

class _PathCard extends StatefulWidget {
  const _PathCard({required this.path});

  final dynamic path;

  @override
  State<_PathCard> createState() => _PathCardState();
}

class _PathCardState extends State<_PathCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${widget.path.goal}، ${widget.path.steps.length} خطوات',
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: kSpacingMd, vertical: 6),
        decoration: premiumCardDecoration(
          accent: kCyberTeal,
          radius: kRadiusLg,
          lifted: false,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(kRadiusLg),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(
              horizontal: kSpacingMd,
              vertical: kSpacingXs,
            ),
            collapsedBackgroundColor: kCardBg,
            backgroundColor: kElevated,
            iconColor: kCyberTeal,
            collapsedIconColor: kTextMuted,
            onExpansionChanged: (v) => setState(() => _expanded = v),
            title: Text(
              widget.path.goal,
              style: kTitleMedium(color: kTextPrimary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${widget.path.steps.length} خطوات',
              style: kLabel(color: kTextSecondary),
            ),
            trailing: AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(LucideIcons.chevronDown, size: kIconSizeMd),
            ),
            children: [
              const Divider(height: 1, color: kBorder),
              for (final control in widget.path.steps)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: kSpacingMd,
                    vertical: 2,
                  ),
                  title: Text(
                    control.displayTitle,
                    style: kBody(color: kTextPrimary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    arabicLevel(control.controlLevel),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kLabel(color: levelColor(control.controlLevel)),
                  ),
                  trailing: const Icon(
                    LucideIcons.chevronLeft,
                    size: 18,
                    color: kTextMuted,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) =>
                              ControlDetailScreen(controlId: control.id)),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
