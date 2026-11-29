import 'package:flutter/services.dart' show rootBundle;
import '../core/config.dart';
import '../models/product.dart';

class CatalogLoader {
  static Future<List<Product>> loadAllLocal() async {
    final results = await Future.wait([
      _loadAsset('assets/phones.txt', ProductCategory.phones, Cfg.phoneMarkupUsd),
      _loadAsset('assets/accessories.txt', ProductCategory.accessories, Cfg.defaultMarkupUsd),
      _loadAsset('assets/digital_services.txt', ProductCategory.digitalServices, Cfg.defaultMarkupUsd),
      _loadAsset('assets/software_services.txt', ProductCategory.softwareServices, Cfg.defaultMarkupUsd),
      _loadAsset('assets/screens.txt', ProductCategory.screens, Cfg.screenMarkupUsd),
      _loadAsset('assets/services.txt', ProductCategory.hardwareRepair, Cfg.defaultMarkupUsd),
    ]);
    return results.expand((list) => list).toList();
  }

  static Future<List<Product>> _loadAsset(
    String assetPath,
    ProductCategory category,
    double markupUsd,
  ) async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      final lines = raw.split(RegExp(r'\r?\n'));
      final items = <Product>[];
      int index = 0;

      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) continue;

        final parts = trimmed.split('|').map((p) => p.trim()).toList();
        if (parts.length < 3) continue;

        final brand = parts[0];
        final name = parts[1];
        final rawPrice = double.tryParse(parts[2].replaceAll(',', '')) ?? 0.0;
        final finalPrice = rawPrice > 0 ? rawPrice + markupUsd : 0.0;
        final desc = parts.length > 3 ? parts[3] : '';
        final tag = parts.length > 4 ? ProductTagExt.fromCode(parts[4]) : ProductTag.none;

        final id = '${category.id}_${_slug('${brand}_$name')}_$index';
        index++;

        items.add(Product(
          id: id,
          category: category,
          brand: brand,
          name: name,
          priceUsd: finalPrice,
          description: desc,
          tag: tag,
        ));
      }
      return items;
    } catch (_) {
      return const [];
    }
  }

  static String _slug(String input) {
    final cleaned = input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return cleaned.length > 48 ? cleaned.substring(0, 48) : cleaned;
  }
}
