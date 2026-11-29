# تفعيل الإنترنت والحسابات (مرة واحدة)

1. أنشئ مشروعًا على https://console.firebase.google.com (مجاني).
2. من Authentication فعّل طريقة الدخول: Email/Password.
3. من Firestore Database أنشئ قاعدة بيانات (Production mode).
4. على جهازك:
   dart pub global activate flutterfire_cli
   flutterfire configure        (اختر المشروع، يستبدل lib/firebase_options.dart)
   flutter pub get
5. في android/app/build.gradle اجعل minSdk = 23 أو أعلى.
6. شغّل التطبيق وأنشئ حسابك أنت أولًا، ثم انسخ UID من Authentication > Users:
   - ضعه في lib/data.dart داخل Cfg.adminUid
   - ضعه في firestore.rules مكان ضع_هنا_UID_المالك، ثم الصق القواعد في Firestore > Rules > Publish
7. ستظهر لك "لوحة المالك" في صفحة حسابك: نشر سعر الصرف لكل الزبائن، تغيير حالة الأجهزة والطلبات.

بدون هذه الخطوات يعمل التطبيق كما هو: طلب كضيف عبر واتساب.
