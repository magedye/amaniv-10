import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../models/control.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_formatters.dart';
import 'control_detail_screen.dart';

class DomainControlsScreen extends StatelessWidget {
  const DomainControlsScreen({super.key, required this.domain});

  final String domain;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        final progress = controller.dashboardProgress
            .where((item) => item.domain == domain)
            .firstOrNull;
        final domainControls = controller.controls
            .where((control) => control.domain == domain)
            .toList(growable: false);
        final visibleControls = controller.filteredControls
            .where((control) => control.domain == domain)
            .toList(growable: false);
        final total = progress?.total ?? domainControls.length;
        final completed = progress?.compliant ??
            domainControls
                .where((control) => control.effectiveStatus == 'compliant')
                .length;
        final ignored = progress?.excluded ??
            domainControls.where((control) => control.effectiveExcluded).length;
        final percent = total == 0 ? 0 : ((completed / total) * 100).round();
        final color = domainColor(domain);

        return Scaffold(
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1220),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF151A20),
                      borderRadius: BorderRadius.circular(8),
                      border: border3D(accent: color),
                      boxShadow: raised3DShadow(accent: color),
                    ),
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 26, 28, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _DomainHeader(
                                  domain: domain,
                                  color: color,
                                  completed: completed,
                                  total: total,
                                  ignored: ignored,
                                  percent: percent,
                                ),
                                const SizedBox(height: 18),
                                _ControlsToolbar(controller: controller),
                              ],
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(28, 14, 28, 0),
                            child: _ControlsTable(
                              controls: visibleControls,
                              settings: controller.settings,
                              color: color,
                              onOpen: (control) => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ControlDetailScreen(
                                    controlId: control.id,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SliverToBoxAdapter(child: SizedBox(height: 28)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DomainHeader extends StatelessWidget {
  const _DomainHeader({
    required this.domain,
    required this.color,
    required this.completed,
    required this.total,
    required this.ignored,
    required this.percent,
  });

  final String domain;
  final Color color;
  final int completed;
  final int total;
  final int ignored;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(domainIcon(domain), size: 36, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                arabicDomain(domain),
                style: TextStyle(
                  color: kTextPrimary,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              tooltip: 'رجوع',
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(LucideIcons.arrowLeft, color: kTextSecondary),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          domainDescription(domain),
          style: kBody(color: kTextPrimary).copyWith(fontSize: 16),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: 258,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : completed / total,
                  minHeight: 8,
                  color: color,
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$completed من أصل $total ($percent%) مكتمل، $ignored مستثنى',
                style: kLabel(color: kTextSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ControlsToolbar extends StatelessWidget {
  const _ControlsToolbar({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('عرض', style: kLabel(color: kTextPrimary)),
          _ViewChip(
            label: 'الكل',
            value: 'all',
            selected: controller.completionView == 'all',
            onSelected: controller.setCompletionView,
          ),
          _ViewChip(
            label: 'المتبقي',
            value: 'remaining',
            selected: controller.completionView == 'remaining',
            onSelected: controller.setCompletionView,
          ),
          _ViewChip(
            label: 'المكتمل',
            value: 'completed',
            selected: controller.completionView == 'completed',
            onSelected: controller.setCompletionView,
          ),
          const SizedBox(width: 18),
          _FilterMenu(
            label: 'الحالة',
            value: controller.statusFilter,
            items: controller.statuses,
            itemLabel: arabicStatus,
            onChanged: controller.setStatusFilter,
          ),
          _FilterMenu(
            label: 'الأولوية',
            value: controller.priorityFilter,
            items: controller.priorities,
            itemLabel: arabicPriority,
            onChanged: controller.setPriorityFilter,
          ),
          _FilterMenu(
            label: 'الجهد',
            value: controller.effortFilter,
            items: controller.efforts,
            itemLabel: arabicEffort,
            onChanged: controller.setEffortFilter,
          ),
          _FilterMenu(
            label: 'التعقيد',
            value: controller.complexityFilter,
            items: controller.complexities,
            itemLabel: arabicComplexity,
            onChanged: controller.setComplexityFilter,
          ),
          _FilterMenu(
            label: 'النوع',
            value: controller.typeFilter,
            items: controller.controlTypes,
            itemLabel: arabicControlType,
            onChanged: controller.setTypeFilter,
          ),
          _FilterMenu(
            label: 'المنصة',
            value: controller.platformFilter,
            items: controller.platforms,
            itemLabel: arabicPlatform,
            onChanged: controller.setPlatformFilter,
          ),
          _FilterMenu(
            label: 'المستوى',
            value: controller.levelFilter,
            items: controller.levels,
            itemLabel: arabicLevel,
            onChanged: controller.setLevelFilter,
          ),
          TextButton.icon(
            onPressed: () => controller.clearColumnFilters(),
            icon: const Icon(LucideIcons.filterX, size: 16),
            label: const Text('مسح الفلاتر'),
            style: TextButton.styleFrom(foregroundColor: kTextSecondary),
          ),
        ],
      ),
    );
  }
}

class _ControlsTable extends StatelessWidget {
  const _ControlsTable({
    required this.controls,
    required this.settings,
    required this.color,
    required this.onOpen,
  });

  final List<Control> controls;
  final AppSettings settings;
  final Color color;
  final ValueChanged<Control> onOpen;

  double get _tableWidth {
    var width = 96.0 + 260 + 116 + 420;
    if (settings.showColumnLevel) width += 116;
    if (settings.showColumnStatus) width += 120;
    if (settings.showColumnEffort) width += 100;
    if (settings.showColumnComplexity) width += 110;
    if (settings.showColumnType) width += 150;
    if (settings.showColumnPlatform) width += 130;
    if (settings.showColumnRiskScore) width += 96;
    if (settings.showColumnThreats) width += 240;
    if (settings.showColumnTags) width += 240;
    return width;
  }

  @override
  Widget build(BuildContext context) {
    if (controls.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(
            'لا توجد بنود مطابقة للفلاتر الحالية',
            style: kBody(color: kTextSecondary),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = _tableWidth < constraints.maxWidth
            ? constraints.maxWidth
            : _tableWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                _ColumnHeader(settings: settings),
                for (final control in controls) ...[
                  _ControlTableRow(
                    control: control,
                    settings: settings,
                    color: color,
                    onOpen: () => onOpen(control),
                  ),
                  Divider(
                    color: kBorder.withValues(alpha: 0.55),
                    height: 1,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ColumnHeader extends StatelessWidget {
  const _ColumnHeader({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return _TableLine(
      isHeader: true,
      children: [
        const _TableCell(width: 96, child: _HeaderText('الرقم')),
        const _TableCell(width: 260, child: _HeaderText('البند')),
        const _TableCell(width: 116, child: _HeaderText('الأولوية')),
        const _TableCell(width: 420, child: _HeaderText('الوصف')),
        if (settings.showColumnLevel)
          const _TableCell(width: 116, child: _HeaderText('المستوى')),
        if (settings.showColumnStatus)
          const _TableCell(width: 120, child: _HeaderText('الحالة')),
        if (settings.showColumnEffort)
          const _TableCell(width: 100, child: _HeaderText('الجهد')),
        if (settings.showColumnComplexity)
          const _TableCell(width: 110, child: _HeaderText('التعقيد')),
        if (settings.showColumnType)
          const _TableCell(width: 150, child: _HeaderText('النوع')),
        if (settings.showColumnPlatform)
          const _TableCell(width: 130, child: _HeaderText('المنصة')),
        if (settings.showColumnRiskScore)
          const _TableCell(width: 96, child: _HeaderText('الخطر')),
        if (settings.showColumnThreats)
          const _TableCell(width: 240, child: _HeaderText('المخاطر المحتملة')),
        if (settings.showColumnTags)
          const _TableCell(width: 240, child: _HeaderText('الوسوم')),
      ],
    );
  }
}

class _HeaderText extends StatelessWidget {
  const _HeaderText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: kLabel(color: kTextSecondary).copyWith(
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _ControlTableRow extends StatelessWidget {
  const _ControlTableRow({
    required this.control,
    required this.settings,
    required this.color,
    required this.onOpen,
  });

  final Control control;
  final AppSettings settings;
  final Color color;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final details = control.displayDescription;

    return Semantics(
      button: true,
      label: control.displayTitle,
      child: InkWell(
        onTap: onOpen,
        child: _TableLine(
          children: [
            _TableCell(
              width: 96,
              child: Text(
                control.id,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: kBody(color: kTextPrimary),
              ),
            ),
            _TableCell(
              width: 260,
              child: Text(
                control.displayTitle,
                style: kTitleMedium(color: kTextPrimary).copyWith(
                  fontSize: 15,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            _TableCell(
              width: 116,
              child: _Pill(
                label: arabicPriority(control.priority),
                color: priorityColor(control.priority),
              ),
            ),
            _TableCell(
              width: 420,
              child: Text(
                details,
                style: kBody(color: kTextPrimary).copyWith(fontSize: 14),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (settings.showColumnLevel)
              _TableCell(
                width: 116,
                child: _Pill(
                  label: arabicLevel(control.controlLevel),
                  color: levelColor(control.controlLevel),
                ),
              ),
            if (settings.showColumnStatus)
              _TableCell(
                width: 120,
                child: _StatusMenu(
                  value: control.effectiveStatus,
                  onChanged: (value) => context
                      .read<AppController>()
                      .updateStatus(control.id, value),
                ),
              ),
            if (settings.showColumnEffort)
              _TableCell(
                width: 100,
                child: Text(
                  arabicEffort(control.effort),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kBody(color: kTextSecondary),
                ),
              ),
            if (settings.showColumnComplexity)
              _TableCell(
                width: 110,
                child: Text(
                  arabicComplexity(control.complexity),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kBody(color: kTextSecondary),
                ),
              ),
            if (settings.showColumnType)
              _TableCell(
                width: 150,
                child: Text(
                  arabicControlType(control.controlType),
                  style: kBody(color: kTextSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (settings.showColumnPlatform)
              _TableCell(
                width: 130,
                child: Text(
                  arabicPlatform(control.platformEnvironment),
                  style: kBody(color: kTextSecondary),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (settings.showColumnRiskScore)
              _TableCell(
                width: 96,
                child: Text(
                  '${control.riskScore}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: kBody(color: kTextSecondary),
                ),
              ),
            if (settings.showColumnThreats)
              _TableCell(
                width: 240,
                child: Text(
                  control.displayThreats.join('، '),
                  style: kBody(color: kTextSecondary),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (settings.showColumnTags)
              _TableCell(
                width: 240,
                child: Text(
                  control.tags.join('، '),
                  style: kBody(color: kTextSecondary),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TableLine extends StatelessWidget {
  const _TableLine({
    required this.children,
    this.isHeader = false,
  });

  final List<Widget> children;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: isHeader ? 10 : 14),
      decoration: isHeader
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: kBorder.withValues(alpha: 0.75)),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }
}

class _TableCell extends StatelessWidget {
  const _TableCell({
    required this.width,
    required this.child,
  });

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 16),
        child: child,
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Tooltip(
        message: label,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: kElevated.withValues(alpha: 0.38),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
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
              const SizedBox(width: 6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 92),
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewChip extends StatelessWidget {
  const _ViewChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final String value;
  final bool selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selected: selected,
      onSelected: (_) => onSelected(value),
      selectedColor: kCyberTeal.withValues(alpha: 0.18),
      backgroundColor: Colors.transparent,
      side: BorderSide(color: selected ? kCyberTeal : kBorder),
      labelStyle: TextStyle(
        color: selected ? kTextPrimary : kTextSecondary,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
      ),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final String? value;
  final List<String> items;
  final String Function(String) itemLabel;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: kCardBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: value == null ? kBorder : kCyberTeal),
        ),
        child: DropdownButton<String?>(
          value: value,
          dropdownColor: kElevated,
          borderRadius: BorderRadius.circular(10),
          icon: const Icon(LucideIcons.chevronDown, size: 16),
          hint: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          style: const TextStyle(color: kTextPrimary, fontSize: 13),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            for (final item in items)
              DropdownMenuItem<String?>(
                value: item,
                child: Text(
                  itemLabel(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _StatusMenu extends StatelessWidget {
  const _StatusMenu({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const statuses = ['compliant', 'partial', 'non-compliant'];
    final current = statuses.contains(value) ? value : 'non-compliant';
    final color = statusColor(current);

    return DropdownButtonHideUnderline(
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: DropdownButton<String>(
          value: current,
          dropdownColor: kElevated,
          borderRadius: BorderRadius.circular(10),
          icon: Icon(LucideIcons.chevronDown, size: 14, color: color),
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
          items: [
            for (final status in statuses)
              DropdownMenuItem<String>(
                value: status,
                child: Text(
                  arabicStatus(status),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}

Color domainColor(String domain) {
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

IconData domainIcon(String domain) {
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

String domainDescription(String domain) {
  const descriptions = {
    'identity': 'يغطي هذا القسم الحسابات وكلمات المرور وتسجيل الدخول.',
    'devices': 'يغطي هذا القسم حماية الأجهزة الشخصية والجوالات والحواسيب.',
    'apps': 'يغطي هذا القسم التطبيقات والصلاحيات وسلوك الاستخدام الآمن.',
    'communication': 'يغطي هذا القسم الرسائل وقنوات التواصل وحماية الخصوصية.',
    'network': 'يغطي هذا القسم الاتصال الآمن والشبكات والإعدادات المرتبطة بها.',
    'data': 'يغطي هذا القسم حماية البيانات والنسخ الاحتياطي والمشاركة.',
    'human': 'يغطي هذا القسم السلوكيات اليومية والوعي الأمني.',
    'physical': 'يغطي هذا القسم حماية الأجهزة والوصول المادي.',
    'incident_response': 'يغطي هذا القسم الاستجابة للحوادث والتعافي منها.',
  };
  return descriptions[domain] ??
      'يغطي هذا القسم ضوابط أماني الخاصة بهذا المجال.';
}
