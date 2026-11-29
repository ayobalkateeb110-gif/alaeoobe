import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// إعدادات Firebase لمشروع مركز الأيوبي للاتصالات.
/// اتبع SETUP_AR.md لاستبدال القيم الأربع من ملف google-services.json.
/// طالما بقيت القيم فارغة، يعمل التطبيق بسلاسة في الوضع المحلي والطلب عبر واتساب.
class DefaultFirebaseOptions {
  static const String apiKey = '';
  static const String appId = '';
  static const String messagingSenderId = '';
  static const String projectId = '';

  static bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  static FirebaseOptions get android => const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        storageBucket: '$projectId.firebasestorage.app',
      );
}
