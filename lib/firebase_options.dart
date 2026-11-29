// الصق هنا قيم مشروعك من Firebase (Project settings > Your apps > Android).
// قبل ذلك يعمل التطبيق بدون حسابات (طلب كضيف عبر واتساب).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static const apiKey = ''; // api_key
  static const appId = ''; // mobilesdk_app_id، مثل 1:1234567890:android:abc123
  static const messagingSenderId = ''; // project_number
  static const projectId = ''; // project_id

  static FirebaseOptions get currentPlatform {
    if (apiKey.isEmpty || appId.isEmpty || projectId.isEmpty) {
      throw UnsupportedError('Firebase غير مُهيّأ بعد: عبّئ lib/firebase_options.dart');
    }
    return const FirebaseOptions(apiKey: apiKey, appId: appId, messagingSenderId: messagingSenderId, projectId: projectId);
  }
}
