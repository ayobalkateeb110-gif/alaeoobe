import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/app_config.dart';
import '../models/cart_item.dart';
import '../models/order_model.dart';
import '../models/product.dart';
import '../models/repair_ticket.dart';

class FirestoreService {
  bool get isReady => Firebase.apps.isNotEmpty;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  Stream<RemoteAppConfig> watchAppConfig() {
    if (!isReady) return Stream.value(RemoteAppConfig.defaults());
    return _db.collection('config').doc('app').snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) {
        return RemoteAppConfig.defaults();
      }
      return RemoteAppConfig.fromFirestore(snap.data()!);
    });
  }

  Future<void> updateAppConfig({
    required double exchangeRate,
    required List<String> promos,
    String announcement = '',
    String latestVersion = '',
    String updateUrl = '',
    String updateNotes = '',
  }) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    await _db.collection('config').doc('app').set({
      'exchangeRate': exchangeRate,
      'promos': promos,
      'announcement': announcement,
      'latestVersion': latestVersion,
      'updateUrl': updateUrl,
      'updateNotes': updateNotes,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, Map<String, dynamic>>> watchCatalogOverrides() {
    if (!isReady) return Stream.value(const {});
    return _db.collection('catalog').snapshots().map((snap) {
      final map = <String, Map<String, dynamic>>{};
      for (final doc in snap.docs) {
        map[doc.id] = doc.data();
      }
      return map;
    });
  }

  Future<void> saveProductOverride(Product product) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    await _db.collection('catalog').doc(product.id).set(
          product.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteRemoteProduct(String productId) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    await _db.collection('catalog').doc(productId).delete();
  }

  Future<String> createOrder({
    required String uid,
    required String customerName,
    required String customerPhone,
    required String notes,
    required List<CartItem> items,
    required double totalUsd,
    required double exchangeRate,
  }) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    final ref = await _db.collection('orders').add({
      'uid': uid,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'notes': notes,
      'items': items.map((e) => e.toMap()).toList(),
      'totalUsd': totalUsd,
      'exchangeRate': exchangeRate,
      'status': 0,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<List<CustomerOrder>> watchUserOrders(String uid) {
    if (!isReady || uid.isEmpty) return Stream.value(const []);
    return _db
        .collection('orders')
        .where('uid', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => CustomerOrder.fromFirestore(d.id, d.data()))
            .toList());
  }

  Stream<List<CustomerOrder>> watchAllOrders() {
    if (!isReady) return Stream.value(const []);
    return _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => CustomerOrder.fromFirestore(d.id, d.data()))
            .toList());
  }

  Future<void> updateOrderStatus(String orderId, int status) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    await _db.collection('orders').doc(orderId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteOrder(String orderId) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    await _db.collection('orders').doc(orderId).delete();
  }

  Future<RepairTicket?> getRepairByCode(String code) async {
    if (!isReady) throw Exception('تتبّع الصيانة المباشر يتطلب تفعيل Firebase');
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return null;
    final snap = await _db.collection('repairs').doc(normalized).get();
    if (!snap.exists || snap.data() == null) return null;
    return RepairTicket.fromFirestore(snap.id, snap.data()!);
  }

  Stream<List<RepairTicket>> watchAllRepairs() {
    if (!isReady) return Stream.value(const []);
    return _db
        .collection('repairs')
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => RepairTicket.fromFirestore(d.id, d.data()))
            .toList());
  }

  Future<void> saveRepairTicket(RepairTicket ticket) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    final code = ticket.code.trim().toUpperCase();
    await _db.collection('repairs').doc(code).set(
          ticket.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteRepairTicket(String code) async {
    if (!isReady) throw Exception('Firebase غير مفعّل بعد');
    await _db.collection('repairs').doc(code.trim().toUpperCase()).delete();
  }

  Future<void> saveUserFcmToken(String uid, String token) async {
    if (!isReady || uid.isEmpty || token.isEmpty) return;
    await _db.collection('users').doc(uid).set({
      'fcmToken': token,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
