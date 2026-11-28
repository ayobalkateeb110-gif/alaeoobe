import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config.dart';
import '../models/item.dart';

class RemoteService extends ChangeNotifier {
  RemoteService._();
  static final instance = RemoteService._();

  static const _rateKey = 'cached_rate';
  static const _ordersKey = 'cached_orders';

  static const stages = [
    'تم الاستلام',
    'قيد الفحص',
    'بانتظار القطعة',
    'قيد الإصلاح',
    'جاهز للتسليم',
  ];

  double _rate = AppConfig.defaultRate;
  Map<String, RepairOrder> _orders = {
    'AY-1042': const RepairOrder(stage: 2, device: 'تجريبي'),
    'AY-1043': const RepairOrder(stage: 4, device: 'تجريبي'),
  };
  bool _isLoading = false;
  DateTime? _lastUpdated;

  double get rate => _rate;
  bool get isLoading => _isLoading;
  DateTime? get lastUpdated => _lastUpdated;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedRate = prefs.getDouble(_rateKey);
    if (savedRate != null && savedRate > 0) {
      _rate = savedRate;
    }

    final savedOrders = prefs.getString(_ordersKey);
    if (savedOrders != null && savedOrders.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedOrders) as Map<String, dynamic>;
        _orders = decoded.map(
          (k, v) => MapEntry(k.trim().toUpperCase(), RepairOrder.fromDynamic(v)),
        );
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<bool> refresh() async {
    if (AppConfig.remoteDataUrl.contains('YOUR_USERNAME')) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final uri = Uri.parse(
        '${AppConfig.remoteDataUrl}?t=${DateTime.now().millisecondsSinceEpoch}',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return false;

      final data = jsonDecode(utf8.decode(res.bodyBytes));
      if (data is! Map<String, dynamic>) return false;

      final prefs = await SharedPreferences.getInstance();

      final rawRate = data['rate'];
      if (rawRate is num && rawRate > 0) {
        _rate = rawRate.toDouble();
        await prefs.setDouble(_rateKey, _rate);
      }

      final rawOrders = data['orders'];
      if (rawOrders is Map<String, dynamic>) {
        final parsed = <String, RepairOrder>{};
        rawOrders.forEach((key, value) {
          final cleanKey = key.trim().toUpperCase();
          if (cleanKey.isNotEmpty) {
            parsed[cleanKey] = RepairOrder.fromDynamic(value);
          }
        });
        _orders = parsed;
        await prefs.setString(
          _ordersKey,
          jsonEncode(parsed.map((k, v) => MapEntry(k, v.toJson()))),
        );
      }

      _lastUpdated = DateTime.now();
      return true;
    } catch (_) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  RepairOrder? findOrder(String code) => _orders[code.trim().toUpperCase()];
}
