import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_theme.dart';

class CyberGlossaryScreen extends StatefulWidget {
  const CyberGlossaryScreen({super.key});

  @override
  State<CyberGlossaryScreen> createState() => _CyberGlossaryScreenState();
}

class _CyberGlossaryScreenState extends State<CyberGlossaryScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final terms = _terms.where((term) {
      final query = _query.trim().toLowerCase();
      if (query.isEmpty) return true;
      return term.name.toLowerCase().contains(query) ||
          term.english.toLowerCase().contains(query) ||
          term.description.toLowerCase().contains(query);
    }).toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: const Text('قاموس الأمن السيبراني')),
      body: ListView(
        padding: kScreenPadding,
        children: [
          Container(
            padding: kCardPadding,
            decoration: premiumCardDecoration(
              accent: kCyberBlue,
              radius: kRadiusMd,
              lifted: false,
            ),
            child: Semantics(
              label: 'بحث في المصطلحات',
              child: TextField(
                controller: _search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  hintText: 'بحث في المصطلحات',
                  filled: true,
                  fillColor: kSurface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: kBorder),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final term in terms) _GlossaryTile(term: term),
          if (terms.isEmpty)
            Padding(
              padding: const EdgeInsets.all(kSpacingLg),
              child: Center(
                child: Text(
                  'لا توجد مصطلحات مطابقة',
                  style: kBody(color: kTextSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlossaryTile extends StatelessWidget {
  const _GlossaryTile({required this.term});

  final _GlossaryTerm term;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${term.name}: ${term.description}',
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: kCardPadding,
        decoration: premiumCardDecoration(
          accent: term.color,
          radius: kRadiusMd,
          lifted: false,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 42,
                  decoration: BoxDecoration(
                    color: term.color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        term.name,
                        style: kTitleMedium(color: kTextPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        term.english,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: kLabel(color: term.color).copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(term.description, style: kBody(color: kTextSecondary)),
          ],
        ),
      ),
    );
  }
}

class _GlossaryTerm {
  const _GlossaryTerm({
    required this.name,
    required this.english,
    required this.description,
    required this.color,
  });

  final String name;
  final String english;
  final String description;
  final Color color;
}

const _terms = [
  _GlossaryTerm(
    name: 'التصيد',
    english: 'Phishing',
    description:
        'رسائل أو صفحات مزيفة تحاول خداع المستخدم للحصول على كلمة المرور أو رمز التحقق أو بيانات مالية.',
    color: kGlowDanger,
  ),
  _GlossaryTerm(
    name: 'المصادقة متعددة العوامل',
    english: 'MFA',
    description:
        'طبقة تحقق إضافية بجانب كلمة المرور، مثل تطبيق مصادقة أو مفتاح أمان أو مفتاح مرور.',
    color: kCyberTeal,
  ),
  _GlossaryTerm(
    name: 'مفتاح المرور',
    english: 'Passkey',
    description:
        'طريقة دخول مقاومة للتصيد تستخدم مفتاحاً تشفيرياً مرتبطاً بالجهاز أو الحساب بدلاً من كلمة المرور التقليدية.',
    color: kGlowSuccess,
  ),
  _GlossaryTerm(
    name: 'مدير كلمات المرور',
    english: 'Password Manager',
    description:
        'تطبيق يحفظ كلمات المرور بشكل مشفر ويساعد على إنشاء كلمات مرور قوية وفريدة لكل حساب.',
    color: kCyberBlue,
  ),
  _GlossaryTerm(
    name: 'رموز النسخ الاحتياطي',
    english: 'Backup Codes',
    description:
        'رموز تستخدم لاستعادة الدخول عند فقدان وسيلة المصادقة، ويجب حفظها في مكان آمن ومشفر.',
    color: kCyberGold,
  ),
  _GlossaryTerm(
    name: 'برامج الفدية',
    english: 'Ransomware',
    description:
        'برمجيات خبيثة تشفر الملفات أو تمنع الوصول إليها ثم تطلب دفع مبلغ لاستعادتها.',
    color: kGlowDanger,
  ),
  _GlossaryTerm(
    name: 'اختطاف الجلسة',
    english: 'Session Hijacking',
    description:
        'استغلال رمز جلسة أو ملف تعريف ارتباط للدخول إلى الحساب دون معرفة كلمة المرور.',
    color: kCyberOrange,
  ),
  _GlossaryTerm(
    name: 'التتبع',
    english: 'Tracking',
    description:
        'جمع بيانات التصفح أو الاستخدام لبناء ملف سلوكي عن المستخدم عبر المواقع أو التطبيقات.',
    color: kCyberPurple,
  ),
  _GlossaryTerm(
    name: 'بصمة المتصفح',
    english: 'Browser Fingerprinting',
    description:
        'تمييز المستخدم من خلال خصائص الجهاز والمتصفح حتى دون استخدام ملفات تعريف الارتباط.',
    color: kCyberPurple,
  ),
  _GlossaryTerm(
    name: 'ملفات تعريف الارتباط',
    english: 'Cookies',
    description:
        'ملفات صغيرة تحفظها المواقع في المتصفح، وقد تستخدم للجلسات المفيدة أو للتتبع عبر المواقع.',
    color: kCyberBlue,
  ),
  _GlossaryTerm(
    name: 'DNS آمن',
    english: 'Secure DNS',
    description:
        'استخدام DNS عبر HTTPS أو TLS لتقليل اعتراض أو تعديل طلبات أسماء المواقع.',
    color: kCyberTeal,
  ),
  _GlossaryTerm(
    name: 'VPN',
    english: 'Virtual Private Network',
    description:
        'خدمة تنشئ قناة مشفرة بين الجهاز ومزود الخدمة، وتقلل انكشاف حركة الشبكة على الشبكات المحلية.',
    color: kCyberBlue,
  ),
  _GlossaryTerm(
    name: 'التشفير',
    english: 'Encryption',
    description:
        'تحويل البيانات إلى صيغة لا يمكن قراءتها إلا بالمفتاح الصحيح، لحماية الملفات أو الاتصالات.',
    color: kGlowSuccess,
  ),
  _GlossaryTerm(
    name: 'جدار الحماية',
    english: 'Firewall',
    description:
        'أداة تتحكم في الاتصالات الداخلة والخارجة وتمنع الاتصالات غير المصرح بها.',
    color: kCyberGold,
  ),
  _GlossaryTerm(
    name: 'تصعيد الصلاحيات',
    english: 'Privilege Escalation',
    description:
        'انتقال المهاجم أو البرمجية من صلاحيات محدودة إلى صلاحيات أعلى مثل صلاحيات المدير.',
    color: kGlowDanger,
  ),
  _GlossaryTerm(
    name: 'الهندسة الاجتماعية',
    english: 'Social Engineering',
    description:
        'استغلال الثقة أو الاستعجال أو الخوف لإقناع المستخدم بتنفيذ إجراء غير آمن.',
    color: kCyberOrange,
  ),
  _GlossaryTerm(
    name: 'مفتاح أمان مادي',
    english: 'Hardware Security Key',
    description:
        'جهاز صغير يستخدم لتأكيد الهوية، وغالباً يوفر حماية قوية ضد التصيد وسرقة الحسابات.',
    color: kCyberTeal,
  ),
  _GlossaryTerm(
    name: 'مصادر غير معروفة',
    english: 'Unknown Sources',
    description:
        'تثبيت تطبيقات من خارج المتاجر الرسمية، وهو ما يزيد احتمال البرمجيات الخبيثة أو التطبيقات المعدلة.',
    color: kGlowDanger,
  ),
  _GlossaryTerm(
    name: 'شبكة الضيوف',
    english: 'Guest Network',
    description:
        'شبكة منفصلة للزوار تعزل أجهزتهم عن الأجهزة والموارد الأساسية في المنزل أو المكتب.',
    color: kGlowSuccess,
  ),
  _GlossaryTerm(
    name: 'النسخ الاحتياطي المشفر',
    english: 'Encrypted Backup',
    description:
        'نسخة احتياطية محمية بالتشفير تساعد على التعافي من الفقدان أو برامج الفدية دون كشف البيانات.',
    color: kCyberBlue,
  ),
];
