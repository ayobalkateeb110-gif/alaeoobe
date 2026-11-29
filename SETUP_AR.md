# تفعيل الإنترنت والحسابات ولوحة المالك (بدون حاسوب)

يعمل التطبيق فورياً بدون أي إعدادات في وضع الضيف (تصفّح كامل + سلة + طلب فوري عبر واتساب).
لتفعيل الحسابات، وتعديل الأسعار والعروض عن بُعد، وتتبع الصيانة والإشعارات:

1. افتح https://console.firebase.google.com وأنشئ مشروعاً مجانياً.
2. أضف تطبيق Android باسم الحزمة: `com.ayoubi.ayoubi_app` ونزّل `google-services.json` (للقراءة فقط، لا ترفعه لـ GitHub).
3. افتح `lib/firebase_options.dart` على GitHub وضع القيم الأربع من `google-services.json`:
   - `apiKey` ← `api_key > current_key`
   - `appId` ← `mobilesdk_app_id`
   - `messagingSenderId` ← `project_number`
   - `projectId` ← `project_id`
4. من **Authentication** فعّل **Email/Password**. ومن **Firestore Database** أنشئ قاعدة بيانات (Production mode).
5. اعمل Commit؛ يبني GitHub نسخة APK جديدة تلقائياً وتجدها في **Releases**.
6. ثبّت التطبيق وأنشئ حسابك أنت أولاً، ثم انسخ **UID** الخاص بك من `Authentication > Users`:
   - ضعه في `lib/core/config.dart` داخل `Cfg.adminUid`.
   - ضعه في `firestore.rules` مكان `ضع_هنا_UID_المالك` ثم الصق القواعد في `Firestore > Rules > Publish`.
7. بعد إعادة البناء، سيظهر زر **"فتح لوحة المالك"** في تبويب حسابك، كما ستظهر أيقونة القلم لتعديل أي منتج مباشرة من صفحته.

## تفعيل الإشعارات والتطبيق مغلق (اختياري)
يتطلب خطة Blaze في Firebase ثم نشر مجلد `functions` من Google Cloud Shell:
```bash
firebase login --no-localhost
firebase use --add
firebase deploy --only functions,firestore:rules
```
