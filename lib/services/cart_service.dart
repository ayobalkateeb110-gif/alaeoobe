import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config.dart';
import '../models/item.dart';
import 'remote_service.dart';

class CartService extends ChangeNotifier {
  CartService._();
  static final instance = CartService._();

  final Map<Item, int> lines = {};
  List<String> history = [];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    history = prefs.getStringList('orders') ?? [];
  }

  void add(Item item) {
    lines[item] = (lines[item] ?? 0) + 1;
    notifyListeners();
  }

  void dec(Item item) {
    final next = (lines[item] ?? 1) - 1;
    if (next <= 0) {
      lines.remove(item);
    } else {
      lines[item] = next;
    }
    notifyListeners();
  }

  double get total =>
      lines.entries.fold(0.0, (sum, e) => sum + e.key.usd * e.value);

  int get count => lines.values.fold(0, (a, b) => a + b);

  Future<bool> send(String note) async {
    if (lines.isEmpty) return false;

    final rate = RemoteService.instance.rate;
    final b = StringBuffer('طلب جديد من تطبيق الأيوبي:\n');
    lines.forEach((item, qty) {
      b.writeln(
        '• ${item.group} ${item.title} × $qty — \$${fmtUsd(item.usd * qty)}',
      );
    });
    b.writeln('الإجمالي: \$${fmtUsd(total)} (${formatSyp(total, rate)})');
    if (note.trim().isNotEmpty) {
      b.writeln('ملاحظات: ${note.trim()}');
    }

    final opened = await openWhatsApp(b.toString());
    if (!opened) return false;

    final stamp = DateTime.now().toString().substring(0, 16);
    history.insert(0, '$stamp|${fmtUsd(total)}|$count');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('orders', history);

    lines.clear();
    notifyListeners();
    return true;
  }
}
