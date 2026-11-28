import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// الألوان: غيّرها من هنا فيتغير التطبيق كله
class C {
  static const bg = Color(0xFFEEF1F7), card = Colors.white, line = Color(0xFFDCE2EE);
  static const ink = Color(0xFF0D1426), dim = Color(0xFF6B7794);
  static const brand = Color(0xFF2536F5), deep = Color(0xFF0F1A8F);
  static const hot = Color(0xFFFF5A1F), ok = Color(0xFF12A86B);
}

/// ⚙️ إعدادات المحل: عدّلها هنا فقط
class Cfg {
  static const wa = '963954286009';
  static const shamCash = '02f0dbb2a690284d208f82b26914551b';
  static const hours = 'يوميًا 10 صباحًا – 10 مساءً';
  static const address = 'الجيزة، درعا · مقابل المدرسة الشمالية';
  static double rate = 150; // ليرة جديدة لكل 1 دولار. حدّثه عند تغيّر الصرف
  static String syp(num usd) => '${(usd * rate).round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')} ل.ج';
}

Future<void> openWa(String msg) => launchUrl(
    Uri.parse('https://wa.me/${Cfg.wa}?text=${Uri.encodeComponent(msg)}'),
    mode: LaunchMode.externalApplication);

class Phone {
  final String brand, name;
  final Map<String, double> vars;
  const Phone(this.brand, this.name, this.vars);
  double get from => vars.values.reduce((a, b) => a < b ? a : b);
}

class Fault {
  final String name;
  final IconData icon;
  final double lo, hi;
  const Fault(this.name, this.icon, this.lo, this.hi);
}

class Item {
  final String group, title;
  final double usd;
  const Item(this.group, this.title, this.usd);
}

/// 📦 مصدر البيانات. لاحقًا استبدل هذه القوائم بـ Firebase أو API دون المساس بالشاشات.
class Repo {
  static const phones = [
    Phone('Samsung', 'Galaxy A07', {'4/64': 139, '4/128': 154, '6/128': 171}),
    Phone('Samsung', 'Galaxy A07s', {'4/64': 152}),
    Phone('Samsung', 'Galaxy A08', {'4/64': 159, '4/128': 216, '6/128': 248}),
    Phone('Samsung', 'Galaxy A16', {'4/128': 170}),
    Phone('Samsung', 'Galaxy A17', {'4/128': 182, '6/128': 209, '8/256': 285}),
    Phone('Samsung', 'Galaxy A27 5G', {'6/128': 306, '8/256': 406}),
  ];

  // أمثلة: ضع أسعار الصيانة الحقيقية عندك (أقل سعر، أعلى سعر) لجهاز من الفئة الاقتصادية
  static const faults = [
    Fault('الشاشة', Icons.smartphone_rounded, 18, 40),
    Fault('البطارية', Icons.battery_charging_full_rounded, 8, 15),
    Fault('منفذ الشحن', Icons.usb_rounded, 6, 12),
    Fault('ماء أو رطوبة', Icons.water_drop_rounded, 10, 30),
    Fault('برمجة وسوفتوير', Icons.memory_rounded, 3, 8),
  ];

  static const services = [
    Item('Free Fire', '110 جوهرة', 1.96),
    Item('Free Fire', '210 جوهرة', 2.89),
    Item('Free Fire', '572 جوهرة', 5.77),
    Item('Free Fire', '1166 جوهرة', 11.29),
    Item('Free Fire', '2200 جوهرة', 22.59),
  ];

  // أمثلة فقط: استبدلها بقائمة الجملة الحقيقية
  static const parts = [
    Item('شاشات', 'شاشة Galaxy A16', 22),
    Item('بطاريات', 'بطارية Galaxy A07', 6),
    Item('منافذ شحن', 'بورد شحن Galaxy A17', 4),
    Item('سوفتوير', 'فلاش وتحديث سامسونج', 3),
  ];

  static const stages = ['تم الاستلام', 'قيد الفحص', 'بانتظار القطعة', 'قيد الإصلاح', 'جاهز للتسليم'];
  static const _orders = {'AY-1042': 2, 'AY-1043': 4}; // تجريبي: يُستبدل بقاعدة بيانات
  static int? track(String code) => _orders[code];
}
