# AMANI Security Coach

تطبيق Flutter عربي يعمل محلياً بالكامل، يعتمد على ملف:

`assets/data/amani-ui-ready.json`

بدون Backend أو API. يعرض الضوابط الأمنية كبطاقات، يحسب Security Score، يقدم توصيات ذكية، ويدعم الفلاتر والثيم والاستثناء من التقييم.

## التشغيل

```bash
flutter pub get
flutter run
```

## التحقق

```bash
flutter analyze
flutter test
flutter build web --debug
```

## البنية

```text
lib/
  models/
  services/
  engine/
  providers/
  screens/
  widgets/
  utils/

assets/
  data/
    amani-ui-ready.json
```

## التخزين المحلي

يتم تخزين حالات المستخدم والاستثناءات والإعدادات فقط باستخدام `SharedPreferences`.
بيانات الضوابط الأساسية تبقى كما هي داخل ملف JSON المحلي.
