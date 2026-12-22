# تطبيق لمسات منزلية (Flutter Native + GitHub Actions)

تطبيق أصلي (Native) لمتجر **لمسات منزلية** مبني بـ **Flutter** بنفس آلية بناء **ترافيكسو** (بناء تلقائي لملف Android APK ونسخة Web عبر GitHub Actions عند كل رفع للكود) ومربوط مباشرة بـ Cloudflare Worker الخاص بالمتجر (`https://go.ibnalmukhtar.com`).

## خطوات التشغيل والبناء التلقائي على GitHub

1. أنشئ مستودعاً جديداً على GitHub (مثلاً `lamasat-app`).
2. فك ضغط هذا الأرشيف وارفع جميع الملفات (بما في ذلك المجلد المخفي `.github/workflows/build.yml`).
3. من إعدادات المستودع في GitHub:
   - اذهب إلى **Settings → Pages** واختر **Source: GitHub Actions**.
4. عند أول `push` سيقوم GitHub Actions تلقائياً بـ:
   - توليد ملفات Android و Web وحقن أيقونة وهوية **لمسات منزلية**.
   - تشغيل الاختبارات وفحص أخطاء Dart.
   - بناء ملف **`app-release.apk`** ورفعه في قسم **Artifacts** باسم `lamasat-apk`.
   - نشر نسخة Web على GitHub Pages مع رابط تحميل مباشر للـ APK على المسار `/lamasat.apk`.
