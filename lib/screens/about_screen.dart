import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حول التطبيق')),
      body: ListView(
        padding: kScreenPadding,
        children: [
          Semantics(
            label: 'حول تطبيق أماني، الإصدار 1.0.0',
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: premiumCardDecoration(
                accent: Theme.of(context).colorScheme.primary,
                radius: 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        LucideIcons.shieldCheck,
                        color: Theme.of(context).colorScheme.primary,
                        size: kSpacingXl,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Amani | أماني',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: kTitleLarge(color: kTextPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: kSpacingMd),
                  Text(
                    'تطبيق أماني يساعدك على متابعة ضوابط الأمن الشخصي والرقمي، وتقييم حالتها، وترتيب الخطوات التالية بحسب البيانات المحلية داخل التطبيق.',
                    style: kBody(color: kTextSecondary),
                  ),
                  const SizedBox(height: kSpacingMd),
                  Text(
                    'الإصدار 1.0.0',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: kLabel(color: kTextMuted),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
