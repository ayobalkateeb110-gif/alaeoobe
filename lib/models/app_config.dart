import '../core/config.dart';

class PromoBanner {
  final String title;
  final String subtitle;

  const PromoBanner({required this.title, required this.subtitle});

  factory PromoBanner.fromLine(String line) {
    final parts = line.split('|');
    return PromoBanner(
      title: parts.isNotEmpty ? parts[0].trim() : '',
      subtitle: parts.length > 1 ? parts[1].trim() : '',
    );
  }

  String toLine() => '$title|$subtitle';
}

class RemoteAppConfig {
  final double exchangeRate;
  final List<PromoBanner> promos;
  final String announcement;

  const RemoteAppConfig({
    required this.exchangeRate,
    required this.promos,
    this.announcement = '',
  });

  factory RemoteAppConfig.defaults() {
    return RemoteAppConfig(
      exchangeRate: Cfg.defaultExchangeRate,
      promos: Cfg.defaultPromoBanners.map(PromoBanner.fromLine).toList(),
      announcement: '',
    );
  }

  factory RemoteAppConfig.fromFirestore(Map<String, dynamic> data) {
    final rate = data['exchangeRate'] is num
        ? (data['exchangeRate'] as num).toDouble()
        : Cfg.defaultExchangeRate;

    List<PromoBanner> parsedPromos =
        Cfg.defaultPromoBanners.map(PromoBanner.fromLine).toList();
    if (data['promos'] is List && (data['promos'] as List).isNotEmpty) {
      parsedPromos = (data['promos'] as List)
          .whereType<String>()
          .where((s) => s.trim().isNotEmpty)
          .map(PromoBanner.fromLine)
          .toList();
    }

    return RemoteAppConfig(
      exchangeRate: rate > 0 ? rate : Cfg.defaultExchangeRate,
      promos: parsedPromos,
      announcement: (data['announcement'] as String?) ?? '',
    );
  }
}
