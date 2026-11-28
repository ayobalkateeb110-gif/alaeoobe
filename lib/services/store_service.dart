import 'package:flutter/services.dart';
import '../core/config.dart';
import '../models/item.dart';

class StoreService {
  static final devices = <Item>[];
  static final screens = <Item>[];
  static final services = <Item>[];

  static Future<void> load() async {
    devices.clear();
    screens.clear();
    services.clear();

    await _readFile('phones.txt', devices, AppConfig.phoneMarkup);
    await _readFile('screens.txt', screens, AppConfig.screenMarkup);
    await _readFile('services.txt', services, 0);
  }

  static Future<void> _readFile(
    String fileName,
    List<Item> out,
    double markup,
  ) async {
    try {
      final raw = await rootBundle.loadString('assets/$fileName');
      var group = '';
      for (final line in raw.split('\n')) {
        final text = line.trim();
        if (text.isEmpty) continue;
        if (text.startsWith('#')) {
          group = text.substring(1).trim();
          continue;
        }
        final sepIndex = text.lastIndexOf('|');
        if (sepIndex <= 0 || sepIndex == text.length - 1) continue;

        final title = text.substring(0, sepIndex).trim();
        final basePrice = double.tryParse(text.substring(sepIndex + 1).trim());
        if (title.isEmpty || basePrice == null) continue;

        out.add(Item(group, title, basePrice + markup));
      }
    } catch (_) {}
  }
}
