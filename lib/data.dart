import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'cloud.dart';

class C {
  static bool dark = false; // يتبع وضع هاتف الزبون
  static Color get bg => dark ? const Color(0xFF0B1020) : const Color(0xFFEEF1F7);
  static Color get card => dark ? const Color(0xFF151C33) : Colors.white;
  static Color get line => dark ? const Color(0xFF263152) : const Color(0xFFDCE2EE);
  static const ink = Color(0xFF0D1426), dim = Color(0xFF6B7794);
  static const brand = Color(0xFF2536F5), deep = Color(0xFF0F1A8F);
  static const hot = Color(0xFFFF5A1F), ok = Color(0xFF12A86B);
}

/// ⚙️ إعدادات المحل: عدّلها هنا فقط
class Cfg {
  static const wa = '963954286009';
  static const adminUid = ''; // ضع هنا UID حسابك بعد إنشائه ليظهر لك زر لوحة المالك
  static const shamCash = '02f0dbb2a690284d208f82b26914551b';
  static const hours = 'يوميًا 10 صباحًا – 10 مساءً';
  static const address = 'الجيزة، درعا · مقابل المدرسة الشمالية';
  static final rateN = ValueNotifier<double>(150); // ليرة جديدة لكل 1 دولار (يُعدَّل بالضغط المطوّل على السعر في الرئيسية)
  static double get rate => rateN.value;
  static Future<void> setRate(double v) async {
    rateN.value = v;
    (await SharedPreferences.getInstance()).setDouble('rate', v);
  }
  static const phoneMarkup = 10.0; // يُضاف على سعر جملة كل جهاز (assets/phones.txt)
  static const screenMarkup = 5.0; // يُضاف على سعر جملة كل شاشة (assets/screens.txt)
  static String syp(num usd) => '${(usd * rate).round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')} ل.ج';
}

Future<void> openWa(String msg) => launchUrl(Uri.parse('https://wa.me/${Cfg.wa}?text=${Uri.encodeComponent(msg)}'), mode: LaunchMode.externalApplication);

class Item {
  final String group, title;
  final double base;
  final int kind; // 0 جهاز، 1 شاشة، 2 خدمة
  double usd; // السعر الحالي (قد يتغير من لوحة المالك)
  bool out = false; // غير متوفر
  String? img, desc;
  String tag = ''; // 'new' وصل حديثاً، 'deal' عرض
  Item(this.group, this.title, double v, [this.kind = 0]) : base = v, usd = v;
  String get key => '$group~$title'.replaceAll('/', '-');
  void reset() { usd = base; out = false; img = null; desc = null; tag = ''; }
}

/// 📦 البيانات من ملفات assets: سطر "#اسم المجموعة" ثم أسطر "الاسم|السعر".
/// للتعديل: غيّر الملفات فقط، ولا حاجة لتعديل الكود.
class Store {
  static final devices = <Item>[], screens = <Item>[], services = <Item>[];
  static final byKey = <String, Item>{};
  static final rev = ValueNotifier<int>(0); // يتغير عند وصول تعديلات من المالك
  static List<Map<String, dynamic>> banners = []; // شريط العروض
  static Future<void> load() async {
    Cfg.rateN.value = (await SharedPreferences.getInstance()).getDouble('rate') ?? Cfg.rateN.value;
    Future<void> read(String f, List<Item> out, double add, int kind) async {
      var g = '';
      for (final l in (await rootBundle.loadString('assets/$f')).split('\n')) {
        final t = l.trim();
        if (t.isEmpty) continue;
        if (t.startsWith('#')) { g = t.substring(1); continue; }
        final i = t.lastIndexOf('|');
        final v = i < 1 ? null : double.tryParse(t.substring(i + 1).trim());
        if (v == null) continue;
        final it = Item(g, t.substring(0, i).trim(), v + add, kind);
        out.add(it);
        byKey[it.key] = it;
      }
    }
    await read('phones.txt', devices, Cfg.phoneMarkup, 0);
    await read('screens.txt', screens, Cfg.screenMarkup, 1);
    await read('services.txt', services, 0, 2);
  }
}

class Cart extends ChangeNotifier {
  static final i = Cart();
  final lines = <Item, int>{};
  List<String> history = [];
  String name = '', phone = '';
  Future<void> setContact(String n, String p) async {
    name = n.trim();
    phone = p.trim();
    final sp = await SharedPreferences.getInstance();
    sp.setString('name', name);
    sp.setString('phone', phone);
  }
  Future<void> _save() async => (await SharedPreferences.getInstance()).setStringList('cart', [for (final e in lines.entries) '${e.key.group}§${e.key.title}§${e.value}']);
  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    history = p.getStringList('orders') ?? [];
    name = p.getString('name') ?? '';
    phone = p.getString('phone') ?? '';
    final all = [...Store.devices, ...Store.screens, ...Store.services];
    for (final s in p.getStringList('cart') ?? <String>[]) {
      final a = s.split('§');
      if (a.length != 3) continue;
      final m = all.where((x) => x.group == a[0] && x.title == a[1]);
      if (m.isNotEmpty) lines[m.first] = int.tryParse(a[2]) ?? 1;
    }
  }
  void add(Item x) { lines[x] = (lines[x] ?? 0) + 1; notifyListeners(); _save(); }
  void dec(Item x) {
    final n = (lines[x] ?? 1) - 1;
    if (n <= 0) { lines.remove(x); } else { lines[x] = n; }
    notifyListeners();
    _save();
  }
  double get total => lines.entries.fold(0.0, (s, e) => s + e.key.usd * e.value);
  int get count => lines.values.fold(0, (a, b) => a + b);

  Future<void> send(String note, {String name = '', String phone = '', bool delivery = false}) async {
    final id = 'AY-${DateTime.now().millisecondsSinceEpoch % 100000}';
    final b = StringBuffer('طلب جديد من تطبيق الأيوبي — رقم $id:\n');
    if (name.trim().isNotEmpty) b.writeln('الاسم: ${name.trim()}');
    if (phone.trim().isNotEmpty) b.writeln('الهاتف: ${phone.trim()}');
    b.writeln('الاستلام: ${delivery ? "توصيل" : "من المحل"}');
    lines.forEach((x, q) => b.writeln('• ${x.group} ${x.title} × $q — ${x.usd == 0 ? "السعر عند الطلب" : "\$${(x.usd * q).toStringAsFixed(0)}"}'));
    b.writeln('الإجمالي: \$${total.toStringAsFixed(0)} (${Cfg.syp(total)})');
    if (lines.keys.any((x) => x.usd == 0)) b.writeln('بعض البنود سعرها عند الطلب ولا يشملها الإجمالي.');
    if (note.trim().isNotEmpty) b.writeln('ملاحظات: ${note.trim()}');
    history.insert(0, '${DateTime.now().toString().substring(0, 16)}|${total.toStringAsFixed(0)}|$count');
    final sp = await SharedPreferences.getInstance();
    sp.setStringList('orders', history);
    sp.setString('name', name.trim());
    sp.setString('phone', phone.trim());
    this.name = name.trim();
    this.phone = phone.trim();
    final m = b.toString();
    Cloud.saveOrder(id, {
      'name': name.trim(), 'phone': phone.trim(), 'delivery': delivery, 'note': note.trim(), 'total': total,
      'items': [for (final e in lines.entries) {'g': e.key.group, 't': e.key.title, 'q': e.value, 'usd': e.key.usd}],
    });
    lines.clear();
    notifyListeners();
    _save();
    await openWa(m);
  }
}

class Track {
  static const orderStages = ['بانتظار التأكيد', 'تم تأكيد الدفع', 'قيد التجهيز', 'جاهز أو في الطريق', 'تم التسليم'];
  static const stages = ['تم الاستلام', 'قيد الفحص', 'بانتظار القطعة', 'قيد الإصلاح', 'جاهز للتسليم'];
  static const _orders = {'AY-1042': 2, 'AY-1043': 4}; // تجريبي: يُستبدل بقاعدة بيانات
  static int? of(String code) => _orders[code];
}

/// المفضلة: تُحفظ على الهاتف
class Fav extends ChangeNotifier {
  static final i = Fav();
  final keys = <String>{};
  Future<void> init() async => keys.addAll((await SharedPreferences.getInstance()).getStringList('favs') ?? []);
  bool has(Item x) => keys.contains(x.key);
  Future<void> toggle(Item x) async {
    if (!keys.remove(x.key)) keys.add(x.key);
    notifyListeners();
    (await SharedPreferences.getInstance()).setStringList('favs', keys.toList());
  }
  List<Item> get items => [for (final k in keys) if (Store.byKey[k] != null) Store.byKey[k]!];
}
