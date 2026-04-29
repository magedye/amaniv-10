import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/app_controller.dart';
import '../services/control_file_service.dart';
import '../theme/app_theme.dart';
import 'about_screen.dart';
import 'control_editor_screen.dart';
import 'cyber_glossary_screen.dart';

// ---------------------------------------------------------------------------
// SettingsScreen — Cyber-styled settings
// ---------------------------------------------------------------------------
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, controller, _) {
        final settings = controller.settings;
        return Scaffold(
          appBar: AppBar(title: const Text('الإعدادات')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Appearance
              _SectionTitle('المظهر'),
              _SettingTile(
                icon: LucideIcons.palette,
                title: 'الوضع',
                subtitle: _themeLabel(settings.theme),
                trailing: DropdownButton<String>(
                  value: settings.theme,
                  dropdownColor: kElevated,
                  underline: const SizedBox.shrink(),
                  style: const TextStyle(color: kTextPrimary, fontSize: 14),
                  icon: const Icon(LucideIcons.chevronDown,
                      size: 16, color: kTextMuted),
                  items: const [
                    DropdownMenuItem(value: 'system', child: Text('النظام')),
                    DropdownMenuItem(value: 'light', child: Text('فاتح')),
                    DropdownMenuItem(value: 'dark', child: Text('داكن')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      controller
                          .updateSettings(settings.copyWith(theme: value));
                    }
                  },
                ),
              ),
              _ColorTile(
                icon: LucideIcons.paintbrush,
                title: 'لون الواجهة',
                value: settings.accentColor,
                colors: _accentChoices,
                onChanged: (value) => controller.updateSettings(
                  settings.copyWith(accentColor: value),
                ),
              ),
              _ColorTile(
                icon: LucideIcons.panelTop,
                title: 'لون الخلفية',
                value: settings.backgroundColor,
                colors: _backgroundChoices,
                onChanged: (value) => controller.updateSettings(
                  settings.copyWith(backgroundColor: value),
                ),
              ),
              const Divider(color: kBorder),

              // Language
              _SettingTile(
                icon: LucideIcons.globe,
                title: 'اللغة',
                subtitle: 'العربية',
                trailing: const Icon(LucideIcons.check,
                    size: 18, color: kGlowSuccess),
              ),
              const Divider(color: kBorder),

              // Visibility toggles
              _SectionTitle('الرؤية'),
              _SwitchTile(
                icon: LucideIcons.gauge,
                title: 'إظهار درجة الخطر',
                value: settings.showRiskScore,
                onChanged: (v) => controller
                    .updateSettings(settings.copyWith(showRiskScore: v)),
              ),
              _SwitchTile(
                icon: LucideIcons.tag,
                title: 'إظهار الوسوم',
                value: settings.showTags,
                onChanged: (v) =>
                    controller.updateSettings(settings.copyWith(showTags: v)),
              ),
              _SwitchTile(
                icon: LucideIcons.alertTriangle,
                title: 'إظهار المخاطر المحتملة',
                value: settings.showThreats,
                onChanged: (v) => controller
                    .updateSettings(settings.copyWith(showThreats: v)),
              ),
              _SwitchTile(
                icon: LucideIcons.clipboardCheck,
                title: 'إظهار طريقة التحقق',
                value: settings.showAuditSteps,
                onChanged: (v) => controller
                    .updateSettings(settings.copyWith(showAuditSteps: v)),
              ),
              _SwitchTile(
                icon: LucideIcons.wrench,
                title: 'إظهار خطوات المعالجة',
                value: settings.showFixSteps,
                onChanged: (v) => controller
                    .updateSettings(settings.copyWith(showFixSteps: v)),
              ),
              const Divider(color: kBorder),

              _SectionTitle('أعمدة صفحة المجال'),
              _SettingTile(
                icon: LucideIcons.table2,
                title: 'الأعمدة الافتراضية',
                subtitle: 'الرقم، البند، الأولوية، الوصف',
                trailing:
                    const Icon(LucideIcons.lock, size: 18, color: kTextMuted),
              ),
              _SwitchTile(
                icon: LucideIcons.layers,
                title: 'إظهار المستوى',
                value: settings.showColumnLevel,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnLevel: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.checkCircle2,
                title: 'إظهار الحالة',
                value: settings.showColumnStatus,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnStatus: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.clock,
                title: 'إظهار الجهد',
                value: settings.showColumnEffort,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnEffort: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.slidersHorizontal,
                title: 'إظهار التعقيد',
                value: settings.showColumnComplexity,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnComplexity: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.workflow,
                title: 'إظهار النوع',
                value: settings.showColumnType,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnType: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.monitorSmartphone,
                title: 'إظهار المنصة',
                value: settings.showColumnPlatform,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnPlatform: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.gauge,
                title: 'إظهار درجة الخطر في الجدول',
                value: settings.showColumnRiskScore,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnRiskScore: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.alertTriangle,
                title: 'إظهار المخاطر المحتملة في الجدول',
                value: settings.showColumnThreats,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnThreats: v),
                ),
              ),
              _SwitchTile(
                icon: LucideIcons.tag,
                title: 'إظهار الوسوم في الجدول',
                value: settings.showColumnTags,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(showColumnTags: v),
                ),
              ),
              const Divider(color: kBorder),

              _SectionTitle('إدارة الضوابط'),
              _SwitchTile(
                icon: LucideIcons.pencil,
                title: 'تفعيل تعديل وإضافة الضوابط',
                value: settings.enableControlEditing,
                onChanged: (v) => controller.updateSettings(
                  settings.copyWith(enableControlEditing: v),
                ),
              ),
              if (settings.enableControlEditing)
                _ActionTile(
                  icon: LucideIcons.plus,
                  title: 'إضافة ضابط',
                  subtitle: 'إنشاء ضابط جديد داخل قائمة أماني المحلية',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ControlEditorScreen(),
                    ),
                  ),
                ),
              _ActionTile(
                icon: LucideIcons.download,
                title: 'تصدير قائمة الضوابط',
                subtitle: 'تصدير كل الضوابط الحالية بصيغة JSON',
                onTap: () => _exportControls(context, controller),
              ),
              _ActionTile(
                icon: LucideIcons.upload,
                title: 'استيراد قائمة الضوابط',
                subtitle: 'استيراد ملف JSON واستبدال القائمة الحالية',
                onTap: () => _importControls(context, controller),
              ),
              _ActionTile(
                icon: LucideIcons.bookOpen,
                title: 'قاموس الأمن السيبراني',
                subtitle: 'مصطلحات مختصرة تساعد على فهم الضوابط',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CyberGlossaryScreen(),
                  ),
                ),
              ),
              _ActionTile(
                icon: LucideIcons.info,
                title: 'حول التطبيق',
                subtitle: 'معلومات مختصرة عن أماني',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
              ),
              const Divider(color: kBorder),

              // Danger zone
              _SectionTitle('منطقة الخطر'),
              Container(
                decoration: BoxDecoration(
                  color: kGlowDanger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: kGlowDanger.withValues(alpha: 0.25)),
                ),
                child: ListTile(
                  leading: Icon(LucideIcons.rotateCcw,
                      color: kGlowDanger.withValues(alpha: 0.8)),
                  title: Text('مسح التقييم المحلي',
                      style: kTitleMedium(color: kTextPrimary)),
                  subtitle: Text('يبقي بيانات AMANI الأصلية كما هي.',
                      style: kLabel(color: kTextSecondary)),
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: kCardBg,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        title: Text('مسح التقييم؟',
                            style: kTitleMedium(color: kTextPrimary)),
                        content: Text(
                          'سيتم حذف الحالات والاستثناءات المحفوظة على هذا الجهاز فقط.',
                          style: kBody(color: kTextSecondary),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text('إلغاء',
                                style: kBody(color: kTextSecondary)),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  kGlowDanger.withValues(alpha: 0.2),
                              foregroundColor: kGlowDanger,
                            ),
                            child: const Text('مسح'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && context.mounted) {
                      await controller.resetLocalAssessment();
                    }
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _themeLabel(String theme) {
    return switch (theme) {
      'light' => 'فاتح',
      'dark' => 'داكن',
      _ => 'حسب النظام',
    };
  }

  Future<void> _exportControls(
    BuildContext context,
    AppController controller,
  ) async {
    final content = controller.exportControlsJson();
    try {
      await ControlFileService.create().downloadText(
        filename: 'amani-controls.json',
        content: content,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تصدير الضوابط')),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: kCardBg,
          title: const Text('تصدير الضوابط'),
          content: SizedBox(
            width: 640,
            child: SelectableText(content),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _importControls(
    BuildContext context,
    AppController controller,
  ) async {
    try {
      final content = await ControlFileService.create().pickTextFile();
      if (content == null) return;
      await controller.importControlsJson(content);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم استيراد الضوابط')),
        );
      }
    } catch (error) {
      if (!context.mounted) return;
      final controllerText = TextEditingController();
      final imported = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: kCardBg,
          title: const Text('استيراد الضوابط'),
          content: SizedBox(
            width: 640,
            child: TextField(
              controller: controllerText,
              minLines: 8,
              maxLines: 12,
              decoration: const InputDecoration(
                hintText: 'ألصق محتوى JSON هنا',
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controllerText.text),
              child: const Text('استيراد'),
            ),
          ],
        ),
      );
      if (imported == null || imported.trim().isEmpty) return;
      await controller.importControlsJson(imported);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم استيراد الضوابط')),
        );
      }
    }
  }
}

const _accentChoices = {
  '#2DD4BF': 'تركواز',
  '#60A5FA': 'أزرق',
  '#A78BFA': 'بنفسجي',
  '#34D399': 'أخضر',
  '#FBBF24': 'ذهبي',
  '#F87171': 'أحمر',
};

const _backgroundChoices = {
  '#020617': 'داكن عميق',
  '#111827': 'رمادي داكن',
  '#0B1220': 'أزرق داكن',
  '#161616': 'فحمي',
};

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsets.fromLTRB(kSpacingXs, 12, kSpacingXs, kSpacingSm),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: kLabel(color: kTextMuted).copyWith(letterSpacing: 0.5),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$title. $subtitle',
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(kSpacingSm),
          decoration: BoxDecoration(
            color: kElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: kCyberTeal),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: kTitleMedium(color: kTextPrimary),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: kLabel(color: kTextSecondary),
        ),
        trailing: trailing,
      ),
    );
  }
}

class _ColorTile extends StatelessWidget {
  const _ColorTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.colors,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String value;
  final Map<String, String> colors;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = colors.containsKey(value) ? value : colors.keys.first;
    return Semantics(
      label: title,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(kSpacingSm),
          decoration: BoxDecoration(
            color: kElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          child:
              Icon(icon, size: 18, color: colorFromHex(safeValue, kCyberTeal)),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: kTitleMedium(color: kTextPrimary),
        ),
        trailing: DropdownButton<String>(
          value: safeValue,
          dropdownColor: kElevated,
          underline: const SizedBox.shrink(),
          items: [
            for (final entry in colors.entries)
              DropdownMenuItem(
                value: entry.key,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colorFromHex(entry.key, kCyberTeal),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: kSpacingSm),
                    Text(
                      entry.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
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

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(kSpacingSm),
          decoration: BoxDecoration(
            color: kElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: kCyberTeal),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: kTitleMedium(color: kTextPrimary),
        ),
        subtitle: Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: kLabel(color: kTextSecondary),
        ),
        trailing: const Icon(LucideIcons.chevronLeft, size: 18),
        onTap: onTap,
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: title,
      toggled: value,
      child: SwitchListTile(
        secondary: Container(
          padding: const EdgeInsets.all(kSpacingSm),
          decoration: BoxDecoration(
            color: kElevated,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: kCyberTeal),
        ),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: kTitleMedium(color: kTextPrimary),
        ),
        activeThumbColor: kCyberTeal,
        activeTrackColor: kCyberTeal.withValues(alpha: 0.3),
        inactiveTrackColor: kBorder,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
