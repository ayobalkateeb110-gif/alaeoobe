import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firestore_service.dart';

class NotificationService {
  final FirestoreService _firestore;

  NotificationService(this._firestore);

  bool get isReady => Firebase.apps.isNotEmpty;

  Future<void> syncTokenForUser(String uid) async {
    if (!isReady || uid.isEmpty) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _firestore.saveUserFcmToken(uid, token);
      }
    } catch (_) {
      // تجاهل الأخطاء الصامتة على الأجهزة التي لا تدعم خدمات غوغل
    }
  }

  Future<bool> subscribeToRepairCode(String code) async {
    if (!isReady) return false;
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      final sanitized = code.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9_-]'), '');
      if (sanitized.isEmpty) return false;
      await messaging.subscribeToTopic('repair_$sanitized');
      return true;
    } catch (_) {
      return false;
    }
  }
}
