import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/formatters.dart';
import '../models/app_config.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../services/catalog_loader.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class AppState extends ChangeNotifier {
  final FirestoreService firestore = FirestoreService();
  final AuthService auth = AuthService();
  late final NotificationService notifications = NotificationService(firestore);

  List<Product> _localProducts = [];
  Map<String, Map<String, dynamic>> _overrides = {};
  List<Product> _mergedProducts = [];

  RemoteAppConfig _config = RemoteAppConfig.defaults();
  ThemeMode _themeMode = ThemeMode.system;
  CurrencyDisplayMode _currencyMode = CurrencyDisplayMode.both;
  Set<String> _favoriteIds = {};
  List<String> _recentIds = [];
  bool _isLoading = true;
  User? _user;

  StreamSubscription? _configSub;
  StreamSubscription? _overrideSub;
  StreamSubscription? _authSub;

  List<Product> get products => _mergedProducts;
  RemoteAppConfig get config => _config;
  double get exchangeRate => _config.exchangeRate;
  ThemeMode get themeMode => _themeMode;
  CurrencyDisplayMode get currencyMode => _currencyMode;
  Set<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;
  User? get user => _user;
  bool get isAdmin => auth.isAdmin;
  bool get isFirebaseReady => firestore.isReady;

  List<Product> get favoriteProducts =>
      _mergedProducts.where((p) => _favoriteIds.contains(p.id)).toList();

  List<Product> get recentlyViewedProducts {
    final byId = {for (final p in _mergedProducts) p.id: p};
    return _recentIds.map((id) => byId[id]).whereType<Product>().toList();
  }

  List<Product> byCategory(ProductCategory cat) =>
      _mergedProducts.where((p) => p.category == cat).toList();

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    await _loadPreferences();
    _localProducts = await CatalogLoader.loadAllLocal();
    _rebuildMergedProducts();

    _user = auth.currentUser;
    _authSub = auth.authStateChanges().listen((u) {
      _user = u;
      if (u != null) {
        notifications.syncTokenForUser(u.uid);
      }
      notifyListeners();
    });

    _configSub = firestore.watchAppConfig().listen((cfg) {
      _config = cfg;
      notifyListeners();
    }, onError: (_) {});

    _overrideSub = firestore.watchCatalogOverrides().listen((map) {
      _overrides = map;
      _rebuildMergedProducts();
      notifyListeners();
    }, onError: (_) {});

    _isLoading = false;
    notifyListeners();
  }

  void _rebuildMergedProducts() {
    final result = <Product>[];
    final localIds = <String>{};

    for (final p in _localProducts) {
      localIds.add(p.id);
      final ov = _overrides[p.id];
      result.add(ov != null ? p.applyOverride(ov) : p);
    }

    for (final entry in _overrides.entries) {
      if (!localIds.contains(entry.key) && entry.value['isRemoteOnly'] == true) {
        result.insert(0, Product.fromRemoteFirestore(entry.key, entry.value));
      }
    }

    _mergedProducts = result;
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIdx = prefs.getInt('theme_mode') ?? 0;
    _themeMode = ThemeMode.values[themeIdx.clamp(0, ThemeMode.values.length - 1)];

    final currIdx = prefs.getInt('currency_mode') ?? 0;
    _currencyMode = CurrencyDisplayMode
        .values[currIdx.clamp(0, CurrencyDisplayMode.values.length - 1)];

    _favoriteIds = (prefs.getStringList('favorites') ?? const []).toSet();
    _recentIds = List<String>.from(prefs.getStringList('recently_viewed') ?? const []);
  }

  Future<void> recordViewed(String productId) async {
    if (productId.isEmpty) return;
    _recentIds.remove(productId);
    _recentIds.insert(0, productId);
    if (_recentIds.length > 10) {
      _recentIds = _recentIds.sublist(0, 10);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('recently_viewed', _recentIds);
  }

  Future<void> clearRecentlyViewed() async {
    _recentIds.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('recently_viewed');
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', mode.index);
  }

  Future<void> setCurrencyMode(CurrencyDisplayMode mode) async {
    _currencyMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('currency_mode', mode.index);
  }

  Future<void> toggleFavorite(String productId) async {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorites', _favoriteIds.toList());
  }

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  @override
  void dispose() {
    _configSub?.cancel();
    _overrideSub?.cancel();
    _authSub?.cancel();
    super.dispose();
  }
}
