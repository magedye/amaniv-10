import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/control.dart';
import '../providers/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_formatters.dart';

class ControlEditorScreen extends StatefulWidget {
  const ControlEditorScreen({super.key, this.control});

  final Control? control;

  @override
  State<ControlEditorScreen> createState() => _ControlEditorScreenState();
}

class _ControlEditorScreenState extends State<ControlEditorScreen> {
  late final TextEditingController _id;
  late final TextEditingController _title;
  late final TextEditingController _titleAr;
  late final TextEditingController _description;
  late final TextEditingController _riskScore;
  late final TextEditingController _threats;
  late final TextEditingController _auditSteps;
  late final TextEditingController _fixSteps;
  late final TextEditingController _tags;

  late String _domain;
  late String _priority;
  late String _level;
  late String _status;
  late String _effort;
  late String _complexity;
  late String _type;
  late String _platform;

  bool get _editing => widget.control != null;

  @override
  void initState() {
    super.initState();
    final control = widget.control;
    _id = TextEditingController(
      text: control?.id ?? 'CUSTOM-${DateTime.now().millisecondsSinceEpoch}',
    );
    _title = TextEditingController(text: control?.title ?? '');
    _titleAr = TextEditingController(text: control?.titleAr ?? '');
    _description =
        TextEditingController(text: control?.displayDescription ?? '');
    _riskScore = TextEditingController(text: '${control?.riskScore ?? 10}');
    _threats =
        TextEditingController(text: (control?.displayThreats ?? []).join('\n'));
    _auditSteps = TextEditingController(
        text: (control?.displayAuditSteps ?? []).join('\n'));
    _fixSteps = TextEditingController(
        text: (control?.displayFixSteps ?? []).join('\n'));
    _tags = TextEditingController(text: (control?.tags ?? []).join(', '));

    _domain = control?.domain ?? 'apps';
    _priority = control?.priority ?? 'medium';
    _level = control?.controlLevel ?? 'technical';
    _status = control?.effectiveStatus ?? 'non-compliant';
    _effort = control?.effort ?? 'medium';
    _complexity = control?.complexity ?? 'medium';
    _type = control?.controlType ?? 'technical';
    _platform = control?.platformEnvironment ?? 'all';
  }

  @override
  void dispose() {
    _id.dispose();
    _title.dispose();
    _titleAr.dispose();
    _description.dispose();
    _riskScore.dispose();
    _threats.dispose();
    _auditSteps.dispose();
    _fixSteps.dispose();
    _tags.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_editing ? 'تعديل ضابط' : 'إضافة ضابط'),
            actions: [
              TextButton.icon(
                onPressed: () => _save(controller),
                icon: const Icon(LucideIcons.save, size: 16),
                label: const Text('حفظ'),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Field(label: 'الرقم', controller: _id, readOnly: _editing),
              _Field(label: 'البند', controller: _titleAr),
              _Field(label: 'العنوان الإنجليزي', controller: _title),
              _Field(
                label: 'الوصف',
                controller: _description,
                maxLines: 3,
              ),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Menu(
                    label: 'المجال',
                    value: _domain,
                    items: controller.domains,
                    itemLabel: arabicDomain,
                    onChanged: (v) => setState(() => _domain = v),
                  ),
                  _Menu(
                    label: 'الأولوية',
                    value: _priority,
                    items: controller.priorities,
                    itemLabel: arabicPriority,
                    onChanged: (v) => setState(() => _priority = v),
                  ),
                  _Menu(
                    label: 'المستوى',
                    value: _level,
                    items: controller.levels.isEmpty
                        ? const ['technical', 'behavioral', 'strategic']
                        : controller.levels,
                    itemLabel: arabicLevel,
                    onChanged: (v) => setState(() => _level = v),
                  ),
                  _Menu(
                    label: 'الحالة',
                    value: _status,
                    items: controller.statuses,
                    itemLabel: arabicStatus,
                    onChanged: (v) => setState(() => _status = v),
                  ),
                  _Menu(
                    label: 'الجهد',
                    value: _effort,
                    items: controller.efforts.isEmpty
                        ? const ['low', 'medium', 'high']
                        : controller.efforts,
                    itemLabel: arabicEffort,
                    onChanged: (v) => setState(() => _effort = v),
                  ),
                  _Menu(
                    label: 'التعقيد',
                    value: _complexity,
                    items: controller.complexities.isEmpty
                        ? const ['low', 'medium', 'high']
                        : controller.complexities,
                    itemLabel: arabicComplexity,
                    onChanged: (v) => setState(() => _complexity = v),
                  ),
                  _Menu(
                    label: 'النوع',
                    value: _type,
                    items: controller.controlTypes.isEmpty
                        ? const ['technical', 'behavioral', 'process']
                        : controller.controlTypes,
                    itemLabel: arabicControlType,
                    onChanged: (v) => setState(() => _type = v),
                  ),
                  _Menu(
                    label: 'المنصة',
                    value: _platform,
                    items: controller.platforms.isEmpty
                        ? const ['all', 'web', 'mobile', 'desktop']
                        : controller.platforms,
                    itemLabel: arabicPlatform,
                    onChanged: (v) => setState(() => _platform = v),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Field(
                label: 'درجة الخطر',
                controller: _riskScore,
                keyboardType: TextInputType.number,
              ),
              _Field(
                label: 'المخاطر المحتملة',
                controller: _threats,
                maxLines: 3,
                hint: 'كل سطر يمثل قيمة',
              ),
              _Field(
                label: 'طريقة التحقق',
                controller: _auditSteps,
                maxLines: 3,
                hint: 'كل سطر يمثل خطوة',
              ),
              _Field(
                label: 'خطوات المعالجة',
                controller: _fixSteps,
                maxLines: 3,
                hint: 'كل سطر يمثل خطوة',
              ),
              _Field(
                label: 'الوسوم',
                controller: _tags,
                hint: 'افصل بينها بفاصلة',
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _save(controller),
                icon: const Icon(LucideIcons.save, size: 18),
                label: const Text('حفظ الضابط'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _save(AppController controller) async {
    if (_id.text.trim().isEmpty || _titleAr.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرقم والبند مطلوبان')),
      );
      return;
    }

    final source = widget.control;
    final control = (source ??
            Control(
              id: _id.text.trim(),
              title: _title.text.trim(),
              titleAr: _titleAr.text.trim(),
              description: _description.text.trim(),
              descriptionAr: _description.text.trim(),
              domain: _domain,
              platformEnvironment: _platform,
              controlType: _type,
              controlLevel: _level,
              priority: _priority,
              effort: _effort,
              complexity: _complexity,
              riskScore: int.tryParse(_riskScore.text.trim()) ?? 10,
              userStatus: _status,
              quickWin: false,
              tags: const [],
              threats: const [],
              threatsAr: const [],
              auditSteps: const [],
              auditStepsAr: const [],
              fixSteps: const [],
              fixStepsAr: const [],
              family: 'custom',
              parent: null,
              duplicateCandidate: false,
              duplicateGroup: null,
              isGrouped: false,
              recommendationScore: null,
              uxLabel: 'later',
              excluded: false,
              ui: const ControlUi(collapsed: [], expanded: []),
            ))
        .copyWith(
      id: _id.text.trim(),
      title: _title.text.trim().isEmpty
          ? _titleAr.text.trim()
          : _title.text.trim(),
      titleAr: _titleAr.text.trim(),
      description: source?.description.trim().isNotEmpty == true
          ? source!.description
          : _description.text.trim(),
      descriptionAr: _description.text.trim(),
      domain: _domain,
      priority: _priority,
      controlLevel: _level,
      userStatus: _status,
      localStatus: _status,
      effort: _effort,
      complexity: _complexity,
      controlType: _type,
      platformEnvironment: _platform,
      riskScore: int.tryParse(_riskScore.text.trim()) ?? 10,
      threats: source?.threats.isNotEmpty == true
          ? source!.threats
          : _lines(_threats.text),
      threatsAr: _lines(_threats.text),
      auditSteps: source?.auditSteps.isNotEmpty == true
          ? source!.auditSteps
          : _lines(_auditSteps.text),
      auditStepsAr: _lines(_auditSteps.text),
      fixSteps: source?.fixSteps.isNotEmpty == true
          ? source!.fixSteps
          : _lines(_fixSteps.text),
      fixStepsAr: _lines(_fixSteps.text),
      tags: _tags.text
          .split(',')
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(),
    );

    await controller.saveControl(control);
    if (mounted) Navigator.of(context).pop();
  }

  List<String> _lines(String text) {
    return text
        .split('\n')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.maxLines = 1,
    this.hint,
    this.keyboardType,
    this.readOnly = false,
  });

  final String label;
  final TextEditingController controller;
  final int maxLines;
  final String? hint;
  final TextInputType? keyboardType;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        label: label,
        textField: true,
        child: TextField(
          controller: controller,
          maxLines: maxLines,
          readOnly: readOnly,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            filled: true,
            fillColor: kCardBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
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
  final String value;
  final List<String> items;
  final String Function(String) itemLabel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeItems = items.contains(value) ? items : [value, ...items];
    return Semantics(
      label: label,
      child: SizedBox(
        width: 220,
        child: DropdownButtonFormField<String>(
          initialValue: value,
          dropdownColor: kElevated,
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: kCardBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: [
            for (final item in safeItems)
              DropdownMenuItem(
                value: item,
                child: Text(
                  itemLabel(item),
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
