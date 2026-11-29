import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import 'account_screen.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'home_screen.dart';
import 'repair_tracking_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  ProductCategory? _catalogCategory;
  StreamSubscription? _orderAlertSub;
  final Map<String, int> _lastKnownOrderStatuses = {};
  String? _listenedUid;

  void _openCatalog({ProductCategory? category}) {
    setState(() {
      _catalogCategory = category;
      _index = 1;
    });
  }

  void _openRepairs() {
    setState(() => _index = 2);
  }

  void _ensureOrderStatusListener(AppState app) {
    final uid = app.user?.uid;
    if (uid == _listenedUid) return;
    _orderAlertSub?.cancel();
    _lastKnownOrderStatuses.clear();
    _listenedUid = uid;

    if (uid == null || !app.isFirebaseReady) return;
    bool initialized = false;
    _orderAlertSub = app.firestore.watchUserOrders(uid).listen((orders) {
      if (!initialized) {
        for (final o in orders) {
          _lastKnownOrderStatuses[o.id] = o.status;
        }
        initialized = true;
        return;
      }
      for (final o in orders) {
        final prev = _lastKnownOrderStatuses[o.id];
        if (prev != null && prev != o.status && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text('تحديث على طلبك: أصبحت الحالة "${o.statusLabel}"'),
              action: SnackBarAction(
                label: 'عرض',
                onPressed: () => setState(() => _index = 4),
              ),
            ),
          );
        }
        _lastKnownOrderStatuses[o.id] = o.status;
      }
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _orderAlertSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final cartCount = context.watch<CartProvider>().totalCount;
    _ensureOrderStatusListener(app);

    final pages = [
      HomeScreen(
        onOpenCategory: (cat) => _openCatalog(category: cat),
        onOpenAllCatalog: () => _openCatalog(),
        onOpenRepairs: _openRepairs,
      ),
      CatalogScreen(
        key: ValueKey(_catalogCategory?.name ?? 'all'),
        initialCategory: _catalogCategory,
      ),
      const RepairTrackingScreen(),
      const CartScreen(),
      const AccountScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          const NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'الكتالوج',
          ),
          const NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build_rounded),
            label: 'الصيانة',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_bag_rounded),
            ),
            label: 'السلة',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
