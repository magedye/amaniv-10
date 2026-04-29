import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_formatters.dart';
import '../widgets/control_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_card.dart';
import 'control_detail_screen.dart';

// ---------------------------------------------------------------------------
// ControlsListScreen — Cyber filters + list
// ---------------------------------------------------------------------------
class ControlsListScreen extends StatelessWidget {
  const ControlsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('الضوابط الأمنية'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(62),
              child: _Filters(controller: controller),
            ),
          ),
          body: controller.loading
              ? ListView.builder(
                  itemCount: 6,
                  itemBuilder: (_, __) => const SkeletonCard(),
                )
              : controller.filteredControls.isEmpty
                  ? const EmptyState(
                      title: 'لا توجد ضوابط مطابقة',
                      icon: LucideIcons.filterX,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        top: kSpacingSm,
                        bottom: kSpacingLg,
                      ),
                      itemCount: controller.filteredControls.length,
                      itemBuilder: (context, index) {
                        final control = controller.filteredControls[index];
                        return ControlCard(
                          control: control,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ControlDetailScreen(controlId: control.id),
                            ),
                          ),
                        );
                      },
                    ),
        );
      },
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kSurface,
      padding: const EdgeInsets.fromLTRB(12, kSpacingXs, 12, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: Row(
          children: [
            _Menu(
              label: 'المجال',
              value: controller.domainFilter,
              items: controller.domains,
              itemLabel: arabicDomain,
              onChanged: controller.setDomainFilter,
            ),
            const SizedBox(width: kSpacingSm),
            _Menu(
              label: 'المستوى',
              value: controller.levelFilter,
              items: controller.levels,
              itemLabel: arabicLevel,
              onChanged: controller.setLevelFilter,
            ),
            const SizedBox(width: kSpacingSm),
            _Menu(
              label: 'الحالة',
              value: controller.statusFilter,
              items: controller.statuses,
              itemLabel: arabicStatus,
              onChanged: controller.setStatusFilter,
            ),
            const SizedBox(width: kSpacingSm),
            Tooltip(
              message: 'مسح الفلاتر',
              child: TextButton.icon(
                onPressed: controller.clearFilters,
                icon: const Icon(LucideIcons.x, size: kIconSizeSm),
                label: const Text('مسح'),
                style: TextButton.styleFrom(
                  foregroundColor: kTextMuted,
                  padding: const EdgeInsets.symmetric(horizontal: kSpacingSm),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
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
      child: Semantics(
        label: 'فلتر $label',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: kSpacingSm),
          decoration: BoxDecoration(
            color: kCardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kBorder),
          ),
          child: DropdownButton<String?>(
            value: value,
            dropdownColor: kElevated,
            borderRadius: BorderRadius.circular(12),
            icon: const Icon(
              LucideIcons.chevronDown,
              size: kIconSizeSm,
              color: kTextMuted,
            ),
            style: const TextStyle(color: kTextPrimary, fontSize: 13),
            hint: Text(label, style: const TextStyle(color: kTextMuted)),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(
                  '— $label',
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
