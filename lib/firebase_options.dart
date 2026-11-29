import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static const String apiKey = 'AIzaSyA_KzuKIAwhCzstukO3NKOSyavRReyM7EE';
  static const String appId = '1:721295789281:android:677480f954e96cc6ca3ba0';
  static const String messagingSenderId = '721295789281';
  static const String projectId = 'ayob-f5a05';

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
        storageBucket: 'ayob-f5a05.firebasestorage.app',
      );
}
