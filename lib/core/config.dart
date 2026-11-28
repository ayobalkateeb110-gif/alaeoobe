import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AppColors {
  static const bg = Color(0xFFEEF1F7);
  static const card = Colors.white;
  static const line = Color(0xFFDCE2EE);
  static const ink = Color(0xFF0D1426);
  static const dim = Color(0xFF6B7794);
  static const brand = Color(0xFF2536F5);
  static const deep = Color(0xFF0F1A8F);
  static const hot = Color(0xFFFF5A1F);
  static const ok = Color(0xFF12A86B);
}

/// إعدادات المحل المركزية
class AppConfig {
  static const wa = '963954286009';
  static const shamCash = '02f0dbb2a690284d208f82b26914551b';
  static const hours = 'يوميًا 10 صباحًا – 10 مساءً';
  static const address = 'الجيزة، درعا · مقابل المدرسة الشمالية';

  static const defaultRate = 150.0; // السعر الافتراضي قبل أول تحديث من الإنترنت
  static const phoneMarkup = 10.0; // يُضاف على سعر جملة كل جهاز (assets/phones.txt)
  static const screenMarkup = 5.0; // يُضاف على سعر جملة كل شاشة (assets/screens.txt)

  /// استبدل YOUR_USERNAME و YOUR_REPO باسم حسابك ومستودعك على GitHub
  static const remoteDataUrl =
      'https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/data.json';
}

String fmtUsd(double usd) {
  final fixed = usd.toStringAsFixed(2);
  if (fixed.endsWith('.00')) return fixed.substring(0, fixed.length - 3);
  if (fixed.endsWith('0')) return fixed.substring(0, fixed.length - 1);
  return fixed;
}

String formatSyp(num usd, double rate) {
  final formatted = (usd * rate)
      .round()
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  return '$formatted ل.ج';
}

Future<bool> openWhatsApp(String msg) async {
  final uri = Uri.parse(
    'https://wa.me/${AppConfig.wa}?text=${Uri.encodeComponent(msg)}',
  );
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
