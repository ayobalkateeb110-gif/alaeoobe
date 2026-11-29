import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CustomerOrder {
  final String id;
  final String uid;
  final String customerName;
  final String customerPhone;
  final String notes;
  final List<Map<String, dynamic>> items;
  final double totalUsd;
  final double exchangeRate;
  final int status; // 0: قيد المراجعة, 1: قيد التجهيز, 2: جاهز, 3: مكتمل, 4: ملغي
  final DateTime createdAt;

  const CustomerOrder({
    required this.id,
    required this.uid,
    required this.customerName,
    required this.customerPhone,
    required this.notes,
    required this.items,
    required this.totalUsd,
    required this.exchangeRate,
    required this.status,
    required this.createdAt,
  });

  static const List<String> statusLabels = [
    'قيد المراجعة',
    'قيد التجهيز',
    'جاهز للاستلام',
    'مكتمل',
    'ملغي',
  ];

  String get statusLabel =>
      status >= 0 && status < statusLabels.length ? statusLabels[status] : 'غير معروف';

  Color get statusColor {
    switch (status) {
      case 0:
        return const Color(0xFFD97706);
      case 1:
        return const Color(0xFF2563EB);
      case 2:
        return const Color(0xFF7C3AED);
      case 3:
        return const Color(0xFF059669);
      case 4:
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }

  factory CustomerOrder.fromFirestore(String id, Map<String, dynamic> data) {
    final rawItems = data['items'];
    final parsedItems = <Map<String, dynamic>>[];
    if (rawItems is List) {
      for (final item in rawItems) {
        if (item is Map) {
          parsedItems.add(Map<String, dynamic>.from(item));
        }
      }
    }

    DateTime created = DateTime.now();
    final ts = data['createdAt'];
    if (ts is Timestamp) {
      created = ts.toDate();
    }

    return CustomerOrder(
      id: id,
      uid: (data['uid'] as String?) ?? '',
      customerName: (data['customerName'] as String?) ?? 'زبون',
      customerPhone: (data['customerPhone'] as String?) ?? '',
      notes: (data['notes'] as String?) ?? '',
      items: parsedItems,
      totalUsd: data['totalUsd'] is num ? (data['totalUsd'] as num).toDouble() : 0,
      exchangeRate:
          data['exchangeRate'] is num ? (data['exchangeRate'] as num).toDouble() : 0,
      status: data['status'] is int ? data['status'] as int : 0,
      createdAt: created,
    );
  }
}
