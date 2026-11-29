import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class RepairTicket {
  final String code;
  final String customerName;
  final String customerPhone;
  final String deviceName;
  final String issueDescription;
  final String technicianNote;
  final double estimatedCostUsd;
  final int status; // 0: مستلم, 1: فحص, 2: إصلاح, 3: جاهز, 4: مسلّم
  final DateTime updatedAt;

  const RepairTicket({
    required this.code,
    required this.customerName,
    required this.customerPhone,
    required this.deviceName,
    required this.issueDescription,
    required this.technicianNote,
    required this.estimatedCostUsd,
    required this.status,
    required this.updatedAt,
  });

  static const List<String> stageTitles = [
    'تم استلام الجهاز',
    'قيد الفحص الفني',
    'قيد الإصلاح',
    'جاهز للاستلام',
    'تم التسليم',
  ];

  static const List<IconData> stageIcons = [
    Icons.inventory_2_rounded,
    Icons.search_rounded,
    Icons.build_rounded,
    Icons.check_circle_rounded,
    Icons.handshake_rounded,
  ];

  String get statusLabel =>
      status >= 0 && status < stageTitles.length ? stageTitles[status] : 'غير معروف';

  Color get statusColor {
    switch (status) {
      case 0:
        return const Color(0xFF64748B);
      case 1:
        return const Color(0xFFD97706);
      case 2:
        return const Color(0xFF2563EB);
      case 3:
        return const Color(0xFF059669);
      case 4:
        return const Color(0xFF0F766E);
      default:
        return Colors.grey;
    }
  }

  Map<String, dynamic> toFirestore() {
    return {
      'customerName': customerName,
      'customerPhone': customerPhone,
      'deviceName': deviceName,
      'issueDescription': issueDescription,
      'technicianNote': technicianNote,
      'estimatedCostUsd': estimatedCostUsd,
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory RepairTicket.fromFirestore(String code, Map<String, dynamic> data) {
    DateTime updated = DateTime.now();
    final ts = data['updatedAt'];
    if (ts is Timestamp) {
      updated = ts.toDate();
    }

    return RepairTicket(
      code: code,
      customerName: (data['customerName'] as String?) ?? '',
      customerPhone: (data['customerPhone'] as String?) ?? '',
      deviceName: (data['deviceName'] as String?) ?? '',
      issueDescription: (data['issueDescription'] as String?) ?? '',
      technicianNote: (data['technicianNote'] as String?) ?? '',
      estimatedCostUsd:
          data['estimatedCostUsd'] is num ? (data['estimatedCostUsd'] as num).toDouble() : 0,
      status: data['status'] is int ? data['status'] as int : 0,
      updatedAt: updated,
    );
  }
}
