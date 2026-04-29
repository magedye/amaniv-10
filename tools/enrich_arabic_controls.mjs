import fs from 'node:fs';

const file = 'assets/data/amani-ui-ready.json';

const threatMap = {
  'Account Takeover': 'السيطرة على الحساب',
  'Credential Theft': 'سرقة بيانات الدخول',
  'Data Exposure': 'انكشاف البيانات',
  'Data Leakage': 'تسرب البيانات',
  'Data Loss': 'فقدان البيانات',
  'Device Theft': 'سرقة الجهاز',
  'Financial Fraud': 'الاحتيال المالي',
  'Identity Theft': 'سرقة الهوية',
  Malvertising: 'الإعلانات الخبيثة',
  Malware: 'البرمجيات الخبيثة',
  Misconfiguration: 'سوء الإعداد',
  'Network Intrusion': 'اختراق الشبكة',
  'Ongoing Breach': 'استمرار الاختراق',
  Phishing: 'التصيد',
  'Privacy Leakage': 'تسرب الخصوصية',
  'Privilege Escalation': 'تصعيد الصلاحيات',
  Ransomware: 'برامج الفدية',
  'Remote Exploitation': 'الاستغلال عن بعد',
  'Session Hijacking': 'اختطاف الجلسة',
  'Social Engineering': 'الهندسة الاجتماعية',
  Surveillance: 'المراقبة',
  Tracking: 'التتبع',
  'Traffic Interception': 'اعتراض حركة الشبكة',
  'Unauthorized Access': 'وصول غير مصرح به',
};

const domainMap = {
  apps: 'التطبيقات والتصفح',
  communication: 'التواصل والبريد',
  data: 'البيانات',
  devices: 'الأجهزة',
  human: 'السلوك والوعي',
  identity: 'الهوية والحسابات',
  incident_response: 'الاستجابة للحوادث',
  network: 'الشبكة',
  physical: 'الحماية المادية',
};

const descriptionById = {
  'APP-01': 'مواقع التصيد تقلد الخدمات الحقيقية لسرقة بيانات الدخول والمعلومات الشخصية.',
  'APP-02': 'بعض المتصفحات تجمع قدراً كبيراً من بيانات القياس والتتبع وأنماط الاستخدام.',
  'APP-03': 'محركات البحث قد تسجل الاستعلامات وتبني ملفات سلوكية لاستخدامها في الإعلانات.',
  'APP-04': 'ثغرات المتصفح تستغل كثيراً لتنفيذ تعليمات برمجية عن بعد أو تثبيت برمجيات خبيثة.',
  'APP-05': 'إضافات المتصفح قد تصل إلى بيانات التصفح وكلمات المرور وتعدل محتوى الصفحات.',
  'APP-06': 'الإعلانات قد تتضمن أدوات تتبع أو برمجيات خبيثة أو حملات إعلانات ضارة.',
  'APP-07': 'ملفات تعريف الارتباط من الطرف الثالث تمكّن التتبع بين المواقع وبناء ملفات سلوكية.',
  'APP-08': 'ملفات تعريف الارتباط الدائمة قد تحتفظ برموز الجلسات وبيانات التتبع لمدة طويلة.',
  'APP-09': 'حركة HTTP يمكن اعتراضها أو تعديلها أو حقن محتوى خبيث فيها.',
  'APP-10': 'تخزين كلمات المرور في المتصفح يعرضها للبرمجيات الخبيثة أو سرقة ملف المتصفح.',
  'APP-11': 'الملء التلقائي قد يسرّب بيانات حساسة إذا استغلته صفحة خبيثة أو موقع مخترق.',
  'APP-12': 'المواقع الخبيثة قد تسيء استخدام الإشعارات للتصيد أو دفع البرمجيات الخبيثة.',
  'APP-13': 'التنزيلات التلقائية قد تثبت برمجيات خبيثة بصمت أو دون قصد من المستخدم.',
  'APP-14': 'المواقع قد تستخدم الكاميرا أو الميكروفون للتجسس أو تسجيل الصوت دون موافقة واضحة.',
  'APP-15': 'الوضع الخاص يقلل حفظ بيانات الجلسة محلياً عند استخدام جهاز مشترك.',
  'APP-16': 'DNS عبر HTTPS يشفر استعلامات DNS ويقلل الاعتراض والتلاعب والتتبع.',
  'APP-17': 'بصمة المتصفح قد تميز المستخدم عبر المواقع حتى دون ملفات تعريف الارتباط.',
  'APP-18': 'ملفات التعريف المنفصلة تعزل الهويات وتقلل ربط النشاط بين المواقع.',
  'COM-01': 'فصل عناوين البريد يقلل أثر الاختراق إذا تعرض حساب واحد للسيطرة.',
  'COM-02': 'البريد العلني يصبح هدفاً للتصيد وحشو بيانات الدخول والرسائل المزعجة.',
  'COM-03': 'البريد الإلكتروني غالباً مركز استرداد الحسابات، واختراقه قد يمنح وصولاً إلى حسابات أخرى.',
  'COM-04': 'الصور والمحتوى البعيد في البريد قد يتتبع النشاط أو يستغل عميل البريد.',
  'COM-05': 'البريد قد يمر عبر عدة خوادم دون تشفير طرفي، مما يزيد احتمال انكشاف البيانات.',
  'COM-06': 'تطبيقات الطرف الثالث قد تحصل على وصول واسع للبريد وتسرّب محتوى حساساً.',
  'COM-07': 'مزودو البريد الآمن يوفرون تشفيراً طرفياً ومعمارية تقلل اطلاع المزود على البيانات.',
  'COM-08': 'التشفير الطرفي يمنع اعتراض الرسائل من المزودين أو الشبكات أو المهاجمين.',
  'COM-09': 'انتحال الهوية يستغل الثقة لإرسال برمجيات خبيثة أو استخراج بيانات.',
  'COM-10': 'رسائل SMS غير مشفرة ومعرضة للاعتراض أو استغلالات شركات الاتصالات.',
  'COM-11': 'الرسائل ذاتية الاختفاء تقلل مدة بقاء البيانات وتحد من انكشافها بعد الاختراق.',
  'COM-12': 'التصيد عبر الرسائل شائع لأنه يستغل الثقة والاستعجال.',
  'COM-13': 'المهاجمون يستخدمون المعلومات المنشورة لصناعة هجمات موجهة ومقنعة.',
  'COM-14': 'المنصات تغير سياساتها وإعداداتها الافتراضية باستمرار، ما قد يزيد انكشاف البيانات.',
  'COM-15': 'تكاملات الطرف الثالث تصل إلى بيانات الحساب وقد تسيء استخدامها أو تسرّبها.',
  'COM-16': 'نشر الموقع الحي قد يكشف الوجود الفعلي ويزيد مخاطر الاستهداف أو الملاحقة.',
  'DAT-01': 'الاكتشاف المبكر للنشاط الاحتيالي يحد من الضرر المالي.',
  'DAT-02': 'تجميد الائتمان يمنع فتح حسابات غير مصرح بها أو إجراء استعلامات ائتمانية صعبة.',
  'DAT-03': 'البطاقات الافتراضية تحمي بيانات البطاقة الحقيقية وتحد من انكشافها لدى التجار.',
  'DAT-04': 'رموز التحقق تمنح وصولاً فورياً للحساب، لذلك لا يجب مشاركتها أو إدخالها عند الطلب.',
  'DAT-05': 'النسخ الاحتياطية المنتظمة تساعد على التعافي من الفدية أو الأعطال أو الحذف.',
  'DAT-06': 'تقليل البيانات الشخصية المخزنة يقلل حجم الانكشاف عند حدوث اختراق.',
  'DAT-07': 'التشفير يحمي سرية البيانات الحساسة وهي مخزنة على الجهاز أو الوسيط.',
  'DEV-01': 'التشفير يحمي البيانات المخزنة إذا فُقد الجهاز أو سُرق.',
  'DEV-02': 'الاتصالات اللاسلكية غير المستخدمة تزيد سطح الهجوم وإمكانية التتبع.',
  'DEV-03': 'التطبيقات غير المستخدمة تزيد سطح الهجوم وتجمع بيانات وتستهلك الموارد.',
  'DEV-04': 'الأذونات الزائدة تعرض بيانات الجهاز الحساسة وخصوصية المستخدم.',
  'DEV-05': 'المصادر غير الرسمية كثيراً ما توزع تطبيقات معدلة أو برمجيات خبيثة أو تجسس.',
  'DEV-06': 'رمز شركة الاتصالات يحمي من تبديل الشريحة أو نقل الرقم دون إذن.',
  'DEV-07': 'منافذ USB الخبيثة قد تثبت برمجيات خبيثة أو تستخرج بيانات أثناء الشحن.',
  'DEV-08': 'المسح التلقائي يمنع التخمين المتكرر على الأجهزة المفقودة أو المسروقة.',
  'DEV-09': 'المتتبعات الخفية وحزم التحليلات تجمع بيانات السلوك والموقع.',
  'DEV-10': 'جدار الحماية يتحكم في حركة الشبكة الداخلة والخارجة ويمنع الاتصالات غير المصرح بها.',
  'DEV-11': 'رسائل SMS غير مشفرة ومعرضة للاعتراض أو استغلالات شبكات الاتصالات.',
  'DEV-12': 'برامج المراقبة الخفية هي برمجيات تجسس يثبتها أحياناً أشخاص مقربون لمراقبة الضحية.',
  'DEV-13': 'لوحات المفاتيح الخارجية قد تسجل الضغطات وتلتقط كلمات المرور وتخرج البيانات.',
  'DEV-14': 'تحديثات نظام التشغيل تسد ثغرات حرجة يستغلها المهاجمون والبرمجيات الخبيثة.',
  'DEV-15': 'النسخ الاحتياطية المنتظمة تمنع فقدان البيانات نهائياً بسبب الفدية أو أعطال العتاد.',
  'DEV-16': 'القفل التلقائي يمنع الوصول المادي غير المصرح به عند ترك الجهاز دون استخدام.',
  'DEV-17': 'الاستخدام اليومي بحساب مدير يزيد أثر البرمجيات الخبيثة ومخاطر تصعيد الصلاحيات.',
  'DEV-18': 'جدار الحماية يتحكم في حركة الشبكة الداخلة والخارجة ويمنع الاتصالات غير المصرح بها.',
  'DEV-19': 'المراجعة المنتظمة للتطبيقات تقلل التعرض لبرامج قديمة أو ضعيفة أو غير مستخدمة.',
  'DEV-20': 'الخدمات غير المستخدمة تزيد سطح الهجوم واحتمالات الاستغلال.',
  'DEV-21': 'الحماية المادية تمنع السرقة والعبث والهجمات المباشرة على العتاد.',
  'DEV-22': 'مكافحة البرمجيات الخبيثة تكشف وتحظر وتزيل التهديدات المعروفة والمشبوهة.',
  'DEV-23': 'أجهزة USB غير المعروفة قد تنقل برمجيات خبيثة أو تعمل كأجهزة إدخال خادعة أو تستغل التعريفات.',
  'HUM-01': 'التصيد من أكثر طرق الهجوم استخداماً لسرقة بيانات الدخول ونشر البرمجيات الخبيثة.',
  'HUM-02': 'الهويات وأسماء العرض المزيفة شائعة في التصيد والاحتيال.',
  'HUM-03': 'المهاجمون يستغلون الخوف والاستعجال لتجاوز التفكير والتحقق.',
  'HUM-04': 'البيانات الشخصية تغذي الهجمات الموجهة وانتحال الهوية وتخمين بيانات الدخول.',
  'HUM-05': 'المصادر غير الموثوقة توزع برمجيات خبيثة وتطبيقات معدلة وبرامج تجسس.',
  'HUM-06': 'الأذونات تكشف بيانات حساسة وتزيد سطح الهجوم.',
  'HUM-07': 'المشاركة الافتراضية للبيانات تمكن التنميط الإعلاني وتوزيع البيانات على أطراف أخرى.',
  'HUM-08': 'وسطاء البيانات يجمعون ويبيعون المعلومات الشخصية لأغراض الاستهداف.',
  'IAM-01': 'كلمات المرور القوية تحمي بيانات الدخول من التخمين وهجمات حشو كلمات المرور.',
  'IAM-02': 'منع إعادة استخدام كلمة المرور يحد أثر الاختراق عند تسرب خدمة واحدة.',
  'IAM-03': 'مديرو كلمات المرور يساعدون على إنشاء كلمات مرور قوية وفريدة وحفظها وتعبئتها بأمان.',
  'IAM-04': 'مشاركة كلمات المرور تقلل المساءلة وتزيد احتمال الوصول غير المصرح به.',
  'IAM-05': 'المصادقة متعددة العوامل تضيف عاملاً ثانياً يقلل احتمال السيطرة على الحساب.',
  'IAM-06': 'رموز النسخ الاحتياطي تمنع فقدان الوصول لكنها قد تتجاوز المصادقة إذا سُرقت.',
  'IAM-07': 'تنبيهات التسريب المبكرة تساعد على تغيير بيانات الدخول بسرعة بعد انكشافها.',
  'IAM-08': 'حجب إدخال كلمة المرور يقلل التقاطها بالنظر في الأماكن العامة.',
  'IAM-09': 'تغيير كلمات المرور الحساسة يحد فترة الانكشاف بعد التسريبات الصامتة.',
  'IAM-10': 'كلمات المرور المحفوظة في المتصفح عرضة للبرمجيات الخبيثة وسرقة ملفات المتصفح.',
  'IAM-11': 'الأجهزة غير الموثوقة قد تحتوي على مسجلات مفاتيح أو جلسات متصفح غير آمنة.',
  'IAM-12': 'تلميحات كلمة المرور قد تكشف الإجابات للمهاجمين عبر الهندسة الاجتماعية أو المعلومات العامة.',
  'IAM-13': 'إجابات أسئلة الأمان الحقيقية غالباً يمكن العثور عليها من السجلات العامة أو الشبكات الاجتماعية.',
  'IAM-14': 'رموز PIN القصيرة عرضة للتخمين والمراقبة بالنظر.',
  'IAM-15': 'رسائل SMS عرضة لتبديل الشريحة والاعتراض وهجمات SS7.',
  'IAM-16': 'مفاتيح المرور توفر مصادقة تشفيرية مرتبطة بالجهاز ومقاومة للتصيد.',
  'IAM-17': 'تخزين كلمات المرور وبذور OTP في المكان نفسه يخلق نقطة فشل واحدة.',
  'IAM-18': 'بعض طرق فتح الوجه ثنائية الأبعاد يمكن خداعها بالصور أو الأقنعة.',
  'IAM-19': 'مسجلات المفاتيح المادية تعترض كل الضغطات بين لوحة المفاتيح والجهاز.',
  'IAM-20': 'مفاتيح FIDO2/U2F توفر مصادقة متعددة العوامل مدعومة بالعتاد ومقاومة للتصيد.',
  'IAM-21': 'الخزائن غير المتصلة تقلل الاعتماد على الحسابات السحابية ومخاطر انكشاف مزود الخدمة.',
  'IAM-22': 'المعرفات الفريدة للحسابات تقلل نجاح حشو بيانات الدخول وربط النشاط بين الخدمات.',
  'IR-01': 'وجود عملية تعافٍ موثقة يقلل الارتباك والضرر بعد اختراق الحساب.',
  'MBR-01': 'ملفات تعريف الارتباط من الطرف الثالث تمكّن التتبع بين المواقع في متصفحات الجوال.',
  'MBR-02': 'التصفح الآمن يحظر المواقع الخبيثة ومحاولات التصيد لحظياً.',
  'MBR-03': 'اقتراحات البحث ترسل ضغطات المفاتيح إلى المزود قبل إرسال البحث.',
  'MBR-04': 'عدم التتبع يرسل تفضيل الخصوصية للمواقع، لكنه ليس ملزماً لكل المواقع.',
  'MBR-05': 'الوصول إلى الميكروفون قد يتيح تسجيل الصوت والمراقبة دون إذن.',
  'MBR-06': 'الوصول إلى الموقع قد يتيح التتبع الجسدي والاستهداف الجغرافي.',
  'MOB-01': 'تحديثات البرمجيات الثابتة تصلح ثغرات منخفضة المستوى قد يستغلها المهاجمون.',
  'MOB-02': 'قفل الشاشة يمنع الوصول المادي غير المصرح به إلى أجهزة الجوال.',
  'MOB-03': 'إظهار نمط الفتح يسهل مراقبته وتخمينه.',
  'MOB-04': 'القفل الفوري يقلل مدة تعرض الجهاز للوصول غير المصرح به.',
  'MOB-05': 'القفل الفوري بزر التشغيل يضمن تأمين الجهاز عند الحاجة مباشرة.',
  'MOB-06': 'التطبيقات المثبتة خارج المتجر تتجاوز مراجعات الأمان وغالباً تتضمن برمجيات خبيثة.',
  'MOB-07': 'الروت يزيل ضوابط أمان النظام ويمكّن تصعيد الصلاحيات.',
  'MOB-08': 'خيارات المطور تتيح تصحيحاً متقدماً وقد تفتح مسارات لتجاوزات أمنية.',
  'MOB-09': 'القفل الذكي قد يفتح الجهاز تلقائياً في أماكن أو ظروف تعتبر موثوقة.',
  'MOB-10': 'العثور على الجهاز يسمح بتتبعه وقفله أو مسحه عند فقدانه.',
  'MOB-11': 'المسح عن بعد يحمي البيانات الحساسة عند فقدان الجهاز أو سرقته.',
  'MOB-12': 'Play Protect يفحص التطبيقات قبل التثبيت وبعده بحثاً عن البرمجيات الخبيثة.',
  'MOB-13': 'تحسين الاكتشاف يستخدم معلومات تهديد جماعية للتعرف على البرمجيات الخبيثة الجديدة.',
  'MOB-14': 'مهل الشاشة القصيرة تقلل انكشاف الجهاز والبيانات عند تركه دون مراقبة.',
  'MOB-15': 'مساعد Wi-Fi قد يتصل تلقائياً بشبكات معروفة تشمل نقاطاً عامة غير آمنة.',
  'MOB-16': 'إنشاء مستخدم من شاشة القفل قد يتيح وصولاً غير مصرح به دون مصادقة.',
  'MOB-17': 'ملفات الضيوف قد تحتفظ ببيانات ويمكن استغلالها للوصول الجانبي.',
  'MOB-18': 'الأذونات تكشف بيانات حساسة وتزيد سطح الهجوم بمرور الوقت.',
  'MOB-19': 'Bluetooth يزيد سطح الهجوم اللاسلكي ويمكّن التتبع القريب.',
  'MOB-20': 'لوحات المفاتيح الخارجية قد تسجل الضغطات وتلتقط كلمات المرور وتخرج البيانات.',
  'NET-01': 'الشبكات العامة تتيح الاعتراض وهجمات الوسيط واختطاف الجلسات.',
  'NET-02': 'تشفير Wi-Fi الضعيف يسمح بالوصول غير المصرح به واعتراض حركة الشبكة.',
  'NET-03': 'بيانات الدخول الافتراضية معروفة علناً وقد تؤدي إلى اختراق كامل للشبكة.',
  'NET-04': 'تحديثات الموجه تصلح ثغرات قد تستغل للسيطرة عليه عن بعد.',
  'NET-05': 'WPS يحتوي ثغرات معروفة تسمح بتخمين رمز PIN.',
  'NET-06': 'UPnP قد يكشف خدمات داخلية على الإنترنت دون موافقة المستخدم.',
  'NET-07': 'شبكة الضيوف تعزل أجهزة غير موثوقة عن موارد الشبكة الأساسية.',
  'NET-08': 'DNS الآمن يقلل اعتراض الاستعلامات أو تعديلها أو تتبعها.',
  'NET-09': 'VPN يشفر حركة الشبكة ويخفي عنوان IP عن الشبكات المحلية ومزود الإنترنت.',
  'NET-10': 'موجهات مزودي الخدمة قد تكون ضعيفة الصيانة أو غير آمنة أو تحتوي أبواباً خلفية.',
  'PHY-01': 'الوصول المادي قد يتجاوز معظم ضوابط الأمان البرمجية.',
  'PHY-02': 'مرشحات الخصوصية تمنع التقاط البيانات بالنظر إلى الشاشة.',
  'PHY-03': 'القفل التلقائي يؤمن الجلسات أثناء الغياب القصير.',
  'PHY-04': 'أدوات نسخ البطاقات تلتقط بيانات البطاقة ورمز PIN أثناء الاستخدام الطبيعي.',
  'PHY-05': 'الوثائق غير المتلفة قد تكشف معلومات شخصية ومالية.',
  'PHY-06': 'الوعي بالمحيط يساعد على منع الهجمات المادية والسرقة.',
  'PRIV-01': 'إشعارات شاشة القفل قد تكشف معلومات حساسة للمحيطين.',
  'PRIV-02': 'النسخ السحابية قد تكشف بيانات الجهاز للمزود أو لاختراقات محتملة.',
  'PRIV-03': 'تتبع النشاط يبني ملفات سلوكية ويحفظ سجل البحث.',
  'PRIV-04': 'سجل المواقع يحتفظ بأنماط الحركة والعادات لفترات طويلة.',
  'PRIV-05': 'المساعدات الصوتية قد تخزن مقاطع صوتية للتدريب والتنميط.',
  'PRIV-06': 'سجل YouTube يبني ملفاً عن استهلاك المحتوى لأغراض الاستهداف.',
  'PRIV-07': 'تخصيص الإعلانات يستخدم بيانات التصفح والتطبيقات للاستهداف الإعلاني.',
};

const auditExact = {
  'Attempt login with default credentials.':
    'جرّب تسجيل الدخول ببيانات الدخول الافتراضية للتأكد من تغييرها أو تعطيلها.',
  'Inspect devices.': 'افحص الأجهزة بحثاً عن أي مؤشرات عبث أو استخدام غير معتاد.',
  'Inspect keyboard and USB connections after device is unattended.':
    'افحص لوحة المفاتيح ووصلات USB بعد ترك الجهاز دون مراقبة.',
  'Monitor USB usage.': 'راقب استخدام منافذ USB والأجهزة المتصلة بها.',
  'Observe behavior.': 'راقب سلوك الاستخدام وابحث عن ممارسات قد تزيد المخاطر.',
  'Observe device handling.': 'راقب طريقة حمل الجهاز وتخزينه أثناء الاستخدام اليومي.',
  'Observe login behavior in public spaces.':
    'راقب طريقة تسجيل الدخول في الأماكن العامة وتأكد من عدم كشف الشاشة أو لوحة المفاتيح.',
  'Observe surroundings.': 'راقب المحيط عند استخدام الجهاز في الأماكن العامة.',
  'Search for public exposure.':
    'ابحث عن أي ظهور علني غير مقصود للبيانات أو معلومات الحساب.',
  'Search public listings.': 'ابحث في القوائم العامة عن بيانات شخصية منشورة.',
  'Test fingerprint uniqueness.':
    'اختبر مدى تميز بصمة المتصفح باستخدام أدوات تحليل البصمة.',
  'Test lock behavior.': 'اختبر سلوك القفل وتأكد من تفعيله في الوقت المتوقع.',
  'Test remote capabilities.':
    'اختبر قدرات القفل أو التتبع أو المسح عن بعد على جهاز تجريبي عند الإمكان.',
  'Test with phishing simulations.':
    'اختبر مستوى الوعي بمحاكاة تصيد آمنة وغير ضارة.',
  'Use tracker analysis tools.':
    'استخدم أدوات تحليل التتبع لمعرفة المتتبعات المدمجة في التطبيقات أو المواقع.',
};

const fixExact = {
  'Adjust to minimal exposure.': 'اضبط الإعدادات على أقل قدر ممكن من الانكشاف.',
  'Adopt a reputable password manager and migrate credentials.':
    'اعتمد مدير كلمات مرور موثوقاً وانقل بيانات الدخول إليه.',
  'Apply latest system updates.': 'ثبّت آخر تحديثات النظام المتاحة.',
  'Apply password + MFA.': 'فعّل كلمة مرور قوية مع المصادقة متعددة العوامل.',
  'Avoid suspicious machines.': 'تجنب استخدام الأجهزة المشبوهة أو غير الموثوقة.',
  'Avoid unknown links.': 'تجنب فتح الروابط غير المعروفة أو غير المتوقعة.',
  'Block or remove permissions.': 'احظر الأذونات غير الضرورية أو أزلها.',
  'Clear regularly or auto-delete.': 'امسح البيانات دورياً أو فعّل الحذف التلقائي.',
  'Configure secure DNS provider.': 'اضبط مزود DNS آمن وموثوق.',
  'Contact via trusted channel.': 'تواصل عبر قناة موثوقة للتحقق من الطلب.',
  'Cover keypad/screen and avoid visible password entry.':
    'غطِّ لوحة الإدخال أو الشاشة وتجنب إدخال كلمة المرور بشكل مكشوف.',
  'Create passkeys for major accounts.': 'أنشئ مفاتيح مرور للحسابات الرئيسية.',
  'Create separate accounts for critical vs non-critical.':
    'أنشئ حسابات منفصلة للاستخدامات الحساسة وغير الحساسة.',
  'Create separate profiles/containers.':
    'أنشئ ملفات تعريف أو حاويات منفصلة لعزل الاستخدامات المختلفة.',
  'Delay location sharing.': 'أجّل مشاركة الموقع أو اجعلها بعد انتهاء الحاجة.',
  'Delete guest accounts.': 'احذف حسابات الضيوف غير اللازمة.',
  'Delete unnecessary data.': 'احذف البيانات غير الضرورية.',
  'Disable UPnP.': 'عطّل UPnP في الموجه.',
  'Disable WPS feature.': 'عطّل ميزة WPS.',
  'Disable and use password manager.': 'عطّل الحفظ المحلي واستخدم مدير كلمات مرور.',
  'Disable auto-download.': 'عطّل التنزيل التلقائي.',
  'Disable browser password saving and move credentials to password manager.':
    'عطّل حفظ كلمات المرور في المتصفح وانقلها إلى مدير كلمات مرور.',
  'Disable cloud backup.': 'عطّل النسخ الاحتياطي السحابي للبيانات الحساسة.',
  'Disable feature.': 'عطّل الميزة غير الضرورية.',
  'Disable for sensitive fields.': 'عطّلها للحقول الحساسة.',
  'Disable lock screen content.': 'عطّل عرض المحتوى على شاشة القفل.',
  'Disable menu.': 'عطّل القائمة أو الخيار غير الآمن.',
  'Disable pattern visibility.': 'عطّل إظهار نمط الفتح أثناء رسمه.',
  'Disable remote image loading.': 'عطّل تحميل الصور البعيدة تلقائياً.',
  'Disable sharing.': 'عطّل المشاركة غير الضرورية للبيانات.',
  'Disable storage.': 'عطّل التخزين غير الضروري للبيانات الحساسة.',
  'Disable suggestions.': 'عطّل الاقتراحات التي ترسل مدخلاتك إلى المزود.',
  'Disable third-party cookies.': 'عطّل ملفات تعريف الارتباط من الطرف الثالث.',
  'Disable tracking.': 'عطّل التتبع قدر الإمكان.',
  'Disable unknown sources.': 'عطّل التثبيت من مصادر غير معروفة.',
  'Disable unused radios when not needed.':
    'عطّل الاتصالات اللاسلكية غير المستخدمة عند عدم الحاجة.',
  'Disable unused services.': 'عطّل الخدمات غير المستخدمة.',
  'Document recovery steps including password reset MFA reset session revocation and suppo.':
    'وثّق خطوات التعافي، بما يشمل إعادة ضبط كلمة المرور والمصادقة متعددة العوامل وإلغاء الجلسات وطرق الدعم.',
  'Enable DNT.': 'فعّل خيار عدم التتبع عند توفره.',
  'Enable DoH in browser or OS.': 'فعّل DNS عبر HTTPS في المتصفح أو النظام.',
  'Enable HTTPS-only mode.': 'فعّل وضع HTTPS فقط.',
  'Enable OS or third-party firewall.':
    'فعّل جدار حماية النظام أو جدار حماية موثوقاً من طرف ثالث.',
  'Enable SIM PIN or carrier PIN.': 'فعّل رمز SIM أو رمز شركة الاتصالات.',
  'Enable alerts with credit bureaus.': 'فعّل التنبيهات لدى جهات الائتمان.',
  'Enable authenticator app passkey or hardware key.':
    'فعّل تطبيق مصادقة أو مفتاح مرور أو مفتاح أمان مادي.',
  'Enable auto-lock within short interval.':
    'فعّل القفل التلقائي خلال مهلة قصيرة.',
  'Enable auto-lock.': 'فعّل القفل التلقائي.',
  'Enable auto-updates.': 'فعّل التحديثات التلقائية.',
  'Enable auto-wipe after failed attempts.':
    'فعّل المسح التلقائي بعد عدد محدد من محاولات الفتح الفاشلة.',
  'Enable automatic updates.': 'فعّل التحديثات التلقائية.',
  'Enable built-in or reputable AV.':
    'فعّل برنامج الحماية المدمج أو برنامجاً موثوقاً لمكافحة البرمجيات الخبيثة.',
  'Enable ephemeral messages.': 'فعّل الرسائل ذاتية الاختفاء عند الحاجة.',
  'Enable feature.': 'فعّل الميزة الأمنية المناسبة.',
  'Enable full disk encryption (default on modern devices).':
    'فعّل تشفير القرص بالكامل، وغالباً يكون مفعلاً افتراضياً في الأجهزة الحديثة.',
  'Enable guest SSID.': 'فعّل شبكة ضيوف منفصلة.',
  'Enable opt-out.': 'فعّل خيار رفض المشاركة أو الانسحاب منها.',
  'Enable scanning.': 'فعّل الفحص الأمني.',
  'Enable setting.': 'فعّل الإعداد الأمني المناسب.',
  'Encrypt sensitive files.': 'شفّر الملفات الحساسة.',
  'Factory reset and scan device.':
    'أعد ضبط الجهاز إلى إعدادات المصنع وافحصه قبل استخدامه.',
  'Freeze credit accounts.': 'جمّد حسابات الائتمان عند الحاجة.',
  'Install and configure firewall.': 'ثبّت جدار حماية واضبطه بشكل مناسب.',
  'Install and use trusted VPN.': 'ثبّت واستخدم خدمة VPN موثوقة.',
  'Install privacy filter.': 'ركّب مرشح خصوصية للشاشة.',
  'Install reputable blocker (e.g. uBlock).':
    'ثبّت أداة حظر موثوقة مثل uBlock Origin.',
  'Keep device secured.': 'احفظ الجهاز في مكان آمن وتحت السيطرة.',
  'Limit exposure.': 'قلّل الانكشاف إلى الحد الأدنى.',
  'Maintain vigilance.': 'حافظ على الانتباه والتحقق قبل الاستجابة.',
  'Move OTPs to separate authenticator or hardware key.':
    'انقل رموز التحقق إلى تطبيق مصادقة منفصل أو مفتاح أمان مادي.',
  'Never share OTPs.': 'لا تشارك رموز التحقق أبداً.',
  'Pause and verify.': 'توقف لحظة وتحقق من الطلب قبل الاستجابة.',
  'Reduce timeout.': 'قلّل مهلة الانتظار قبل القفل.',
  'Regenerate and securely store backup codes.':
    'أنشئ رموز نسخ احتياطي جديدة واحفظها بأمان.',
  'Register at least two hardware keys for recovery redundancy.':
    'سجّل مفتاحي أمان ماديين على الأقل لضمان وجود وسيلة استرداد بديلة.',
  'Register email with a breach-monitoring service.':
    'سجّل البريد في خدمة موثوقة لمراقبة التسريبات.',
  'Remove from public sources.': 'أزل البيانات من المصادر العامة قدر الإمكان.',
  'Remove or replace invasive apps.': 'أزل التطبيقات المتطفلة أو استبدلها ببدائل أقل جمعاً للبيانات.',
  'Remove sensitive info.': 'أزل المعلومات الحساسة غير الضرورية.',
  'Remove suspicious devices and change exposed passwords.':
    'أزل الأجهزة المشبوهة وغيّر كلمات المرور التي قد تكون انكشفت.',
  'Remove unnecessary apps.': 'أزل التطبيقات غير الضرورية.',
  'Remove untrusted keyboards.': 'أزل لوحات المفاتيح غير الموثوقة.',
  'Remove untrusted or unused extensions.':
    'أزل الإضافات غير الموثوقة أو غير المستخدمة.',
  'Replace reused passwords with unique generated passwords.':
    'استبدل كلمات المرور المعاد استخدامها بكلمات مرور فريدة ومولدة.',
  'Replace with secure router.': 'استبدله بموجه آمن ومحدث.',
  'Request removal.': 'اطلب إزالة البيانات من الجهة الناشرة.',
  'Revoke unnecessary access.': 'ألغِ صلاحيات الوصول غير الضرورية.',
  'Revoke unnecessary permissions.': 'ألغِ الأذونات غير الضرورية.',
  'Revoke unused apps.': 'ألغِ ربط التطبيقات غير المستخدمة.',
  'Rotate passwords for email banking and password manager annually or after breach.':
    'غيّر كلمات مرور البريد والحسابات البنكية ومدير كلمات المرور سنوياً أو بعد أي تسريب.',
  'Set automated backups.': 'اضبط نسخاً احتياطية آلية.',
  'Set strong PIN/password.': 'اضبط رمز PIN أو كلمة مرور قوية.',
  'Set strong password and encryption.': 'اضبط كلمة مرور قوية مع التشفير.',
  'Set strong unique admin password.': 'اضبط كلمة مرور إدارية قوية وفريدة.',
  'Set to ask first.': 'اضبطه على طلب الإذن أولاً.',
  'Set to immediate.': 'اضبطه ليعمل فوراً.',
  'Set up automated encrypted backups.': 'اضبط نسخاً احتياطية آلية ومشفرة.',
  'Switch to authenticator app passkey or hardware key.':
    'انتقل إلى تطبيق مصادقة أو مفتاح مرور أو مفتاح أمان مادي.',
  'Switch to encrypted messaging.': 'انتقل إلى تطبيقات مراسلة مشفرة.',
  'Switch to hardened privacy-focused browser.':
    'انتقل إلى متصفح معزز ويركز على الخصوصية.',
  'Switch to privacy-focused search provider.':
    'انتقل إلى محرك بحث يركز على الخصوصية.',
  'Switch to secure provider.': 'انتقل إلى مزود أكثر أماناً وخصوصية.',
  'Train users to verify links.': 'درّب المستخدمين على التحقق من الروابط قبل فتحها.',
  'Turn off when unused.': 'أوقفها عند عدم الاستخدام.',
  'Uninstall unused apps.': 'أزل التطبيقات غير المستخدمة.',
  'Update via router admin panel.': 'حدّثه من لوحة إدارة الموجه.',
  'Use aliases custom domains or separate numbers.':
    'استخدم عناوين بديلة أو نطاقات مخصصة أو أرقاماً منفصلة عند الحاجة.',
  'Use bookmarks for critical sites and verify URLs.':
    'استخدم الإشارات المرجعية للمواقع الحساسة وتحقق من الروابط.',
  'Use contact verification.': 'استخدم وسيلة تحقق مستقلة من هوية جهة الاتصال.',
  'Use default trusted keyboard.': 'استخدم لوحة المفاتيح الافتراضية الموثوقة.',
  'Use encrypted channels instead.': 'استخدم قنوات مشفرة بدلاً من القنوات غير الآمنة.',
  'Use encrypted messaging apps.': 'استخدم تطبيقات مراسلة مشفرة.',
  'Use encrypted offline vault with secure backups.':
    'استخدم خزنة مشفرة دون اتصال مع نسخ احتياطية آمنة.',
  'Use incognito for shared/public devices.':
    'استخدم الوضع الخاص عند الاضطرار لاستخدام أجهزة مشتركة أو عامة.',
  'Use locks and secure storage.': 'استخدم الأقفال والتخزين الآمن.',
  'Use longer PIN passphrase or strong password.':
    'استخدم رمز PIN أطول أو عبارة مرور أو كلمة مرور قوية.',
  'Use official sources.': 'استخدم المصادر الرسمية فقط.',
  'Use password manager to generate unique 12+ char passwords.':
    'استخدم مدير كلمات المرور لإنشاء كلمات مرور فريدة لا تقل عن 12 حرفاً.',
  'Use password-manager sharing features or create separate accounts.':
    'استخدم ميزات المشاركة الآمنة في مدير كلمات المرور أو أنشئ حسابات منفصلة.',
  'Use privacy tools and standard configs.':
    'استخدم أدوات الخصوصية والإعدادات القياسية الموثوقة.',
  'Use random answers or disable hints where possible.':
    'استخدم إجابات عشوائية أو عطّل التلميحات متى أمكن.',
  'Use random stored answers in password manager.':
    'استخدم إجابات عشوائية محفوظة في مدير كلمات المرور.',
  'Use shredder.': 'استخدم آلة إتلاف للوثائق الحساسة.',
  'Use standard user account.': 'استخدم حساب مستخدم عادي للاستخدام اليومي.',
  'Use stock OS.': 'استخدم نظام التشغيل الرسمي غير المعدل.',
  'Use strong PIN/password or secure biometric implementation.':
    'استخدم رمز PIN أو كلمة مرور قوية أو وسيلة حيوية آمنة.',
  'Use trusted devices only.': 'استخدم الأجهزة الموثوقة فقط.',
  'Use trusted devices only; if necessary use private mode and log out.':
    'استخدم الأجهزة الموثوقة فقط، وعند الاضطرار استخدم الوضع الخاص وسجل الخروج.',
  'Use trusted encrypted apps.': 'استخدم تطبيقات موثوقة ومشفرة.',
  'Use trusted networks or enable VPN.': 'استخدم شبكات موثوقة أو فعّل VPN.',
  'Use virtual card providers.': 'استخدم مزودي البطاقات الافتراضية.',
  'Use wall charger or power bank.': 'استخدم شاحن حائط أو بطارية متنقلة موثوقة.',
};

const objectExact = {
  'app permissions regularly': 'أذونات التطبيقات بانتظام',
  'email security settings': 'إعدادات أمان البريد الإلكتروني',
  'installed apps': 'التطبيقات المثبتة',
  'installed extensions': 'الإضافات المثبتة',
  permissions: 'الأذونات',
  'privacy settings': 'إعدادات الخصوصية',
  'shared info': 'المعلومات التي تتم مشاركتها',
  'site permissions': 'أذونات المواقع',
  'stored data': 'البيانات المخزنة',
  'AV status': 'حالة برنامج مكافحة البرمجيات الخبيثة',
  'Android security patch level': 'مستوى تصحيح أمان Android',
  'Bluetooth status': 'حالة Bluetooth',
  'DNS configuration': 'إعدادات DNS',
  'DNS settings': 'إعدادات DNS',
  'Find My Device status': 'حالة خدمة العثور على الجهاز',
  'MFA method on critical accounts': 'طريقة المصادقة متعددة العوامل للحسابات الحساسة',
  'MFA status on email banking cloud and social accounts':
    'حالة المصادقة متعددة العوامل للبريد والحسابات البنكية والسحابية والاجتماعية',
  'OS version and patch level': 'إصدار نظام التشغيل ومستوى التحديثات الأمنية',
  'Play Protect status': 'حالة Play Protect',
  'Safe Browsing': 'التصفح الآمن',
  'Smart Lock settings': 'إعدادات القفل الذكي',
  'URL certificate and domain spelling': 'شهادة الرابط وتهجئة النطاق',
  'VPN usage': 'استخدام VPN',
  'Wi-Fi assistant': 'مساعد Wi-Fi',
  'account privileges': 'صلاحيات الحساب',
  'accounts that support password hints': 'الحسابات التي تدعم تلميحات كلمات المرور',
  'activity controls': 'عناصر التحكم في النشاط',
  'ad settings': 'إعدادات الإعلانات',
  'ad-blocker status': 'حالة أداة حظر الإعلانات',
  'app encryption': 'تشفير التطبيق',
  'app installation sources': 'مصادر تثبيت التطبيقات',
  'app settings': 'إعدادات التطبيق',
  'auto-lock timing': 'توقيت القفل التلقائي',
  'autofill settings': 'إعدادات الملء التلقائي',
  'backup codes are stored securely offline or encrypted':
    'حفظ رموز النسخ الاحتياطي بأمان دون اتصال أو بشكل مشفر',
  'backup existence and integrity': 'وجود النسخ الاحتياطية وسلامتها',
  'backup settings': 'إعدادات النسخ الاحتياطي',
  'backups exist': 'وجود نسخ احتياطية',
  'browser download settings': 'إعدادات تنزيلات المتصفح',
  'browser password settings': 'إعدادات كلمات المرور في المتصفح',
  'browser settings and vendor': 'إعدادات المتصفح ومزوده',
  'browser settings': 'إعدادات المتصفح',
  'browser version': 'إصدار المتصفح',
  'browsing mode usage': 'طريقة استخدام وضع التصفح',
  'carrier security settings': 'إعدادات أمان شركة الاتصالات',
  'cookie settings': 'إعدادات ملفات تعريف الارتباط',
  'credit status': 'حالة الائتمان',
  'default search engine': 'محرك البحث الافتراضي',
  'developer options': 'خيارات المطور',
  'device accessories': 'ملحقات الجهاز',
  'device encryption status in settings': 'حالة تشفير الجهاز من الإعدادات',
  'device security settings': 'إعدادات أمان الجهاز',
  'email client settings': 'إعدادات عميل البريد الإلكتروني',
  'file encryption': 'تشفير الملفات',
  'firewall app usage': 'استخدام تطبيق جدار الحماية',
  'firewall status': 'حالة جدار الحماية',
  'firmware version': 'إصدار البرمجيات الثابتة',
  'for HTTPS in URL': 'وجود HTTPS في الرابط',
  'history settings': 'إعدادات السجل',
  'install permissions': 'أذونات التثبيت',
  'installed keyboards': 'لوحات المفاتيح المثبتة',
  'last password change date for critical accounts': 'تاريخ آخر تغيير لكلمات مرور الحسابات الحساسة',
  'location history': 'سجل المواقع',
  'lock method is configured': 'تهيئة طريقة القفل',
  'lock timeout settings': 'إعدادات مهلة القفل',
  'lock usage': 'استخدام القفل',
  'monitoring services': 'خدمات المراقبة',
  'multi-user settings': 'إعدادات تعدد المستخدمين',
  'network segmentation': 'تقسيم الشبكة',
  'notification settings': 'إعدادات الإشعارات',
  'password length >=12 and no reuse': 'أن كلمة المرور 12 حرفاً فأكثر ولا يعاد استخدامها',
  'password manager for reused passwords': 'مدير كلمات المرور بحثاً عن كلمات مكررة',
  'password manager is installed and used for key accounts':
    'تثبيت مدير كلمات المرور واستخدامه للحسابات المهمة',
  'password storage model': 'طريقة تخزين كلمات المرور',
  'pattern visibility setting': 'إعداد إظهار نمط الفتح',
  'phone/computer unlock method': 'طريقة فتح الهاتف أو الحاسوب',
  'profile usage': 'استخدام ملفات التعريف',
  'provider capabilities': 'قدرات مزود الخدمة',
  'root status': 'حالة الروت',
  'router model': 'طراز الموجه',
  'router security settings': 'إعدادات أمان الموجه',
  'router settings': 'إعدادات الموجه',
  'sender authenticity': 'أصالة المرسل',
  setting: 'الإعداد المعني',
  'supported services for passkey enrollment': 'الخدمات التي تدعم تسجيل مفاتيح المرور',
  'timeout setting': 'إعداد مهلة الانتظار',
  'unusual device behavior': 'السلوك غير المعتاد للجهاز',
  'user profiles': 'ملفات المستخدمين',
  'verification features': 'ميزات التحقق',
  'voice settings': 'إعدادات الصوت',
  'whether critical accounts support security keys': 'ما إذا كانت الحسابات الحساسة تدعم مفاتيح الأمان',
  'whether email addresses are monitored for breaches': 'ما إذا كانت عناوين البريد مراقبة لرصد التسريبات',
  devices: 'الأجهزة',
  'account login history for unfamiliar devices': 'سجل دخول الحساب بحثاً عن أجهزة غير معروفة',
  'biometric unlock settings and device security level': 'إعدادات الفتح الحيوي ومستوى أمان الجهاز',
  'browser saved-password list': 'قائمة كلمات المرور المحفوظة في المتصفح',
  'charging behavior': 'سلوك الشحن ومصادره',
  'communication channels': 'قنوات التواصل',
  'communication methods': 'طرق التواصل',
  'connected apps': 'التطبيقات المرتبطة',
  'connectivity settings': 'إعدادات الاتصال',
  'disposal practices': 'ممارسات التخلص من المستندات والبيانات',
  'email usage patterns': 'أنماط استخدام البريد الإلكتروني',
  'installed apps list': 'قائمة التطبيقات المثبتة',
  'message sources': 'مصادر الرسائل',
  'network usage history': 'سجل استخدام الشبكة',
  'notification permissions': 'أذونات الإشعارات',
  'payment methods': 'طرق الدفع',
  posts: 'المنشورات',
  'profile data': 'بيانات الملف الشخصي',
  'repeated usernames/emails across accounts': 'تكرار أسماء المستخدمين أو البريد عبر الحسابات',
  'router services': 'خدمات الموجه',
  'running services': 'الخدمات العاملة',
  'security-question answers': 'إجابات أسئلة الأمان',
  'sent emails': 'رسائل البريد المرسلة',
  settings: 'الإعدادات',
  'software sources': 'مصادر البرامج',
  'stored cookies': 'ملفات تعريف الارتباط المخزنة',
  'suspicious messages': 'الرسائل المشبوهة',
  'user behavior': 'سلوك المستخدم',
  'where OTP seeds are stored': 'مكان تخزين بذور رموز OTP',
  'whether any passwords are shared directly': 'ما إذا كانت أي كلمات مرور تتم مشاركتها مباشرة',
  'whether recovery steps exist for critical accounts': 'وجود خطوات تعافٍ للحسابات الحساسة',
};

const glossaryTerms = [
  ['multi-factor authentication', 'المصادقة متعددة العوامل'],
  ['backup codes', 'رموز النسخ الاحتياطي'],
  ['password manager', 'مدير كلمات المرور'],
  ['security patch', 'تحديث الأمان'],
  ['safe browsing', 'التصفح الآمن'],
  ['third-party', 'الطرف الثالث'],
  ['remote image', 'الصورة البعيدة'],
  ['public wi-fi', 'شبكات Wi-Fi العامة'],
  ['wi-fi', 'Wi-Fi'],
  ['bluetooth', 'Bluetooth'],
  ['nfc', 'NFC'],
  ['https-only', 'HTTPS فقط'],
  ['https', 'HTTPS'],
  ['dns-over-https', 'DNS عبر HTTPS'],
  ['dns', 'DNS'],
  ['vpn', 'VPN'],
  ['mfa', 'المصادقة متعددة العوامل'],
  ['otp', 'OTP'],
  ['pin', 'PIN'],
  ['usb', 'USB'],
  ['os', 'نظام التشغيل'],
  ['url', 'الرابط'],
  ['sim', 'SIM'],
  ['upnp', 'UPnP'],
  ['wps', 'WPS'],
  ['root', 'روت'],
  ['router', 'الموجه'],
  ['firewall', 'جدار الحماية'],
  ['browser', 'المتصفح'],
  ['cookies', 'ملفات تعريف الارتباط'],
  ['cookie', 'ملف تعريف الارتباط'],
  ['profile', 'ملف التعريف'],
  ['profiles', 'ملفات التعريف'],
  ['notifications', 'الإشعارات'],
  ['extensions', 'الإضافات'],
  ['apps', 'التطبيقات'],
  ['app', 'التطبيق'],
  ['device', 'الجهاز'],
  ['devices', 'الأجهزة'],
  ['account', 'الحساب'],
  ['accounts', 'الحسابات'],
  ['passwords', 'كلمات المرور'],
  ['password', 'كلمة المرور'],
  ['email', 'البريد الإلكتروني'],
  ['cloud', 'الخدمات السحابية'],
  ['banking', 'الخدمات البنكية'],
  ['social', 'التواصل الاجتماعي'],
  ['privacy', 'الخصوصية'],
  ['security', 'الأمان'],
  ['settings', 'الإعدادات'],
  ['permissions', 'الأذونات'],
  ['permission', 'الإذن'],
  ['tracking', 'التتبع'],
  ['trackers', 'المتتبعات'],
  ['malware', 'البرمجيات الخبيثة'],
  ['phishing', 'التصيد'],
  ['ransomware', 'برامج الفدية'],
  ['encryption', 'التشفير'],
  ['encrypted', 'مشفرة'],
  ['sensitive', 'الحساسة'],
  ['public', 'العامة'],
  ['critical', 'الحساسة'],
  ['default', 'الافتراضية'],
  ['unused', 'غير المستخدمة'],
  ['unknown', 'غير المعروفة'],
  ['untrusted', 'غير الموثوقة'],
];

function normalize(value) {
  return `${value ?? ''}`.trim();
}

function list(value) {
  return Array.isArray(value) ? value.map(normalize).filter(Boolean) : [];
}

function threatAr(value) {
  return threatMap[value] ?? arabicizePhrase(value);
}

function joinArabic(items) {
  const clean = items.filter(Boolean);
  if (clean.length <= 1) return clean.join('');
  if (clean.length === 2) return `${clean[0]} و${clean[1]}`;
  return `${clean.slice(0, -1).join('، ')} و${clean.at(-1)}`;
}

function descriptionAr(control) {
  const exact = descriptionById[control.id];
  if (exact) return exact;

  const title = normalize(control.title_ar || control.title);
  const domain = domainMap[control.domain] ?? 'الأمن السيبراني';
  const threats = list(control.threats).map(threatAr);
  const threatText = threats.length
    ? ` ويقلل مخاطر ${joinArabic(threats)}`
    : '';
  return `يساعدك هذا الضابط، "${title}"، على رفع مستوى الحماية في مجال ${domain}${threatText}.`;
}

function auditAr(step, control) {
  const clean = normalize(step);
  if (!clean) return '';
  if (auditExact[clean]) return auditExact[clean];

  const patterns = [
    [/^Audit (.+)\.$/i, 'دقّق'],
    [/^Check (.+)\.$/i, 'تحقق من'],
    [/^Review (.+)\.$/i, 'راجع'],
  ];
  for (const [pattern, verb] of patterns) {
    const match = clean.match(pattern);
    if (match) return `${verb} ${objectAr(match[1])}.`;
  }

  return `تحقق من تنفيذ الضابط "${normalize(control.title_ar || control.title)}".`;
}

function fixAr(step, control) {
  const clean = normalize(step);
  if (!clean) return '';
  if (fixExact[clean]) return fixExact[clean];
  return `نفّذ الإجراء المناسب للضابط "${normalize(control.title_ar || control.title)}".`;
}

function objectAr(value) {
  const clean = normalize(value).replace(/\.$/, '');
  if (objectExact[clean]) return objectExact[clean];
  return arabicizePhrase(clean);
}

function arabicizePhrase(value) {
  let text = normalize(value);
  for (const [from, to] of glossaryTerms) {
    text = text.replace(new RegExp(`\\b${escapeRegExp(from)}\\b`, 'gi'), to);
  }
  return text
    .replace(/\s+/g, ' ')
    .replace(/ and /gi, ' و')
    .replace(/ or /gi, ' أو')
    .trim();
}

function escapeRegExp(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function enrich(control) {
  if (!control || typeof control !== 'object') return;
  const threats = list(control.threats);
  const auditSteps = list(control.audit_steps);
  const fixSteps = list(control.fix_steps);

  control.description_ar = descriptionAr(control) || normalize(control.description_ar);
  control.threats_ar = threats.map(threatAr);
  control.audit_steps_ar = auditSteps.map((step) => auditAr(step, control)).filter(Boolean);
  control.fix_steps_ar = fixSteps.map((step) => fixAr(step, control)).filter(Boolean);
}

function enrichControls(data) {
  for (const control of data.standalone_controls ?? []) enrich(control);
  for (const control of data.starter_pack ?? []) enrich(control);
  for (const path of data.learning_paths ?? []) {
    for (const control of path.steps ?? []) enrich(control);
  }
  for (const control of data.beginner_path?.steps ?? []) enrich(control);
}

const data = JSON.parse(fs.readFileSync(file, 'utf8'));
enrichControls(data);
fs.writeFileSync(file, `${JSON.stringify(data, null, 2)}\n`, 'utf8');

let all = [
  ...(data.standalone_controls ?? []),
  ...(data.starter_pack ?? []),
  ...(data.beginner_path?.steps ?? []),
];
for (const path of data.learning_paths ?? []) all = all.concat(path.steps ?? []);

const missing = all.filter((control) => {
  return (
    !normalize(control.description_ar) ||
    !list(control.threats_ar).length ||
    !list(control.audit_steps_ar).length ||
    !list(control.fix_steps_ar).length
  );
});

if (missing.length) {
  console.error(`Missing Arabic fields for ${missing.length} controls`);
  process.exitCode = 1;
} else {
  console.log(`Arabic fields enriched for ${all.length} control records.`);
}
