// ملف مؤقت: عند تشغيل الأمر  flutterfire configure  يُستبدل بالملف الحقيقي تلقائيًا.
// قبل ذلك يعمل التطبيق بدون إنترنت/حسابات (طلب عبر واتساب كضيف).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError('Firebase غير مُهيّأ بعد: شغّل flutterfire configure');
}
