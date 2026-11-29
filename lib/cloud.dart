import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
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
      _watchCatalog();
      FirebaseFirestore.instance.doc('config/home').snapshots().listen((d) {
        final b = d.data()?['banners'];
        Store.banners = b is List ? [for (final x in b) if (x is Map) Map<String, dynamic>.from(x)] : [];
        Store.rev.value++;
      }, onError: (_) {});
      _watchOrders();
      FirebaseMessaging.onMessage.listen((m) {
        final n = m.notification;
        if (n != null) toast('${n.title ?? ""}: ${n.body ?? ""}');
      });
    } catch (_) {
      ready = false;
    }
  }

  static User? get user => ready ? FirebaseAuth.instance.currentUser : null;

  /// يحفظ الطلب في حساب الزبون (إن كان مسجّلًا). لا يعطّل الإرسال عبر واتساب إذا فشل.
  static Future<void> saveOrder(String id, Map<String, dynamic> data) async {
    final u = user;
    if (u == null) return;
    follow('order_$id');
    try {
      await FirebaseFirestore.instance.collection('orders').doc(id).set({...data, 'uid': u.uid, 'status': 0, 'ts': FieldValue.serverTimestamp()});
    } catch (_) {}
  }

  static final messenger = GlobalKey<ScaffoldMessengerState>();
  static void toast(String m) {
    final s = messenger.currentState;
    if (s == null) return;
    s..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(m), behavior: SnackBarBehavior.floating));
  }

  /// اشتراك في إشعارات طلب أو جهاز صيانة (يتطلب تفعيل Functions ليصل الإشعار والتطبيق مغلق)
  static Future<void> follow(String topic) async {
    if (!ready) return;
    try {
      await FirebaseMessaging.instance.requestPermission();
      await FirebaseMessaging.instance.subscribeToTopic(topic);
    } catch (_) {}
  }

  static void _watchCatalog() {
    FirebaseFirestore.instance.collection('catalog').snapshots().listen((q) {
      for (final ch in q.docChanges) {
        final it = Store.byKey[ch.doc.id];
        if (it == null) continue;
        if (ch.type == DocumentChangeType.removed) {
          it.reset();
        } else {
          final m = ch.doc.data() ?? {};
          final p = m['price'];
          it.usd = p is num && p > 0 ? p.toDouble() : it.base;
          it.out = m['out'] == true;
          it.img = (m['img'] as String?)?.trim();
          it.desc = (m['desc'] as String?)?.trim();
          it.tag = (m['tag'] as String?) ?? '';
        }
      }
      Store.rev.value++;
    }, onError: (_) {});
  }

  static StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;
  /// تنبيه داخل التطبيق عند تغيّر حالة طلب الزبون المسجّل
  static void _watchOrders() {
    FirebaseAuth.instance.authStateChanges().listen((u) {
      _sub?.cancel();
      if (u == null) return;
      _sub = FirebaseFirestore.instance.collection('orders').where('uid', isEqualTo: u.uid).snapshots().listen((q) {
        for (final ch in q.docChanges) {
          final s = ch.doc.data()?['status'];
          if (ch.type == DocumentChangeType.modified && s is num && !ch.doc.metadata.hasPendingWrites) {
            toast('طلبك ${ch.doc.id}: ${Track.orderStages[s.toInt().clamp(0, 4).toInt()]}');
          }
        }
      }, onError: (_) {});
    });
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
