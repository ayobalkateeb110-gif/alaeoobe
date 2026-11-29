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
  final String latestVersion;
  final String updateUrl;
  final String updateNotes;

  const RemoteAppConfig({
    required this.exchangeRate,
    required this.promos,
    this.announcement = '',
    this.latestVersion = '',
    this.updateUrl = '',
    this.updateNotes = '',
  });

  bool get hasUpdate {
    if (latestVersion.trim().isEmpty || updateUrl.trim().isEmpty) return false;
    return _compareVersions(latestVersion.trim(), Cfg.appVersion) > 0;
  }

  static int _compareVersions(String a, String b) {
    final pa = a.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    final pb = b.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    final len = pa.length > pb.length ? pa.length : pb.length;
    for (int i = 0; i < len; i++) {
      final va = i < pa.length ? pa[i] : 0;
      final vb = i < pb.length ? pb[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return 0;
  }

  factory RemoteAppConfig.defaults() {
    return RemoteAppConfig(
      exchangeRate: Cfg.defaultExchangeRate,
      promos: Cfg.defaultPromoBanners.map(PromoBanner.fromLine).toList(),
      announcement: '',
      latestVersion: Cfg.appVersion,
      updateUrl: '',
      updateNotes: '',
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
      latestVersion: (data['latestVersion'] as String?) ?? '',
      updateUrl: (data['updateUrl'] as String?) ?? '',
      updateNotes: (data['updateNotes'] as String?) ?? '',
    );
  }
}
