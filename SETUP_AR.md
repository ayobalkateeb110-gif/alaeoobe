# تفعيل الإنترنت والحسابات (بدون حاسوب)

1. افتح https://console.firebase.google.com وأنشئ مشروعًا (مجاني).
2. أضف تطبيق Android باسم الحزمة:  com.ayoubi.ayoubi_app
   ثم نزّل ملف google-services.json (للقراءة فقط، لا ترفعه).
3. افتح lib/firebase_options.dart على GitHub وانسخ إليه 4 قيم من ذلك الملف:
   - apiKey  ←  api_key > current_key
   - appId  ←  mobilesdk_app_id
   - messagingSenderId  ←  project_number
   - projectId  ←  project_id
4. من Authentication فعّل Email/Password. ومن Firestore Database أنشئ قاعدة (Production mode).
5. اعمل Commit؛ يبني GitHub نسخة جديدة تلقائيًا (تبويب Actions) وتجدها في Releases.
6. ثبّت النسخة وأنشئ حسابك أنت أولًا، ثم انسخ UID من Authentication > Users:
   - ضعه في lib/data.dart داخل Cfg.adminUid
   - ضعه في firestore.rules مكان ضع_هنا_UID_المالك، ثم الصق القواعد في Firestore > Rules > Publish
7. في صفحة حسابك سيظهر زر "لوحة المالك": نشر سعر الصرف لكل الزبائن، وحالة الطلبات والصيانة.

بدون هذه الخطوات يعمل التطبيق كما هو: طلب كضيف عبر واتساب.

## تعديل المنتجات عن بعد (بدون إعادة بناء)
سجّل الدخول بحساب المالك، افتح أي منتج من الكتالوج، واضغط أيقونة القلم: السعر النهائي، متوفر/غير متوفر، رابط الصورة، الوصف.
الصورة: ارفعها على أي موقع صور والصق رابطها المباشر (ينتهي بـ .jpg أو .png).

## الإشعارات
- داخل التطبيق: يظهر تنبيه للزبون المسجّل عند تغيّر حالة طلبه وهو يستخدم التطبيق (يعمل مجانًا).
- والتطبيق مغلق: تحتاج خطة Blaze في Firebase ثم نشر مجلد functions من Google Cloud Shell:
    firebase login --no-localhost
    firebase use --add
    firebase deploy --only functions
  بعدها يصل الإشعار لمن اشترك: تلقائيًا عند إرسال طلب (حساب مسجّل)، أو بزر "أبلغني" في تتبّع الصيانة.

## ميزات التصميم
- شريط العروض: من لوحة المالك > "شريط العروض" (سطر لكل عرض: العنوان|الوصف).
- أقسام "عروض اليوم" و"وصل حديثاً": افتح المنتج > القلم > اختر الوسم.
- الخط المحلي: ضع ملفات Cairo في مجلد google_fonts (انظر README داخله).
- الوضع الداكن يتبع إعداد هاتف الزبون تلقائياً.
