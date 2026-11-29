import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'data.dart';
import 'firebase_options.dart';

/// طبقة الإنترنت: إن لم يكن Firebase مُهيّأً يعمل التطبيق كما هو دون حسابات.
class Cloud {
  static bool ready = false;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform).timeout(const Duration(seconds: 6));
      ready = true;
      // سعر الصرف المركزي: عدّله مرة واحدة من لوحة المالك فيصل لكل الزبائن
      FirebaseFirestore.instance.doc('config/app').snapshots().listen((d) {
        final r = d.data()?['rate'];
        if (r is num && r > 0) Cfg.setRate(r.toDouble());
      }, onError: (_) {});
    } catch (_) {
      ready = false;
    }
  }

  static User? get user => ready ? FirebaseAuth.instance.currentUser : null;

  /// يحفظ الطلب في حساب الزبون (إن كان مسجّلًا). لا يعطّل الإرسال عبر واتساب إذا فشل.
  static Future<void> saveOrder(String id, Map<String, dynamic> data) async {
    final u = user;
    if (u == null) return;
    try {
      await FirebaseFirestore.instance.collection('orders').doc(id).set({...data, 'uid': u.uid, 'status': 0, 'ts': FieldValue.serverTimestamp()});
    } catch (_) {}
  }

  static Future<int?> repairStage(String code) async {
    if (!ready) return Track.of(code);
    try {
      final d = await FirebaseFirestore.instance.doc('repairs/$code').get().timeout(const Duration(seconds: 8));
      final s = d.data()?['stage'];
      return s is num ? s.toInt() : null;
    } catch (_) {
      return Track.of(code);
    }
  }
}
