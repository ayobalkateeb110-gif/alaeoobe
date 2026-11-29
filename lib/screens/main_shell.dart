import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/config.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import 'account_screen.dart';
import 'catalog_screen.dart';
import 'home_screen.dart';
import 'repair_tracking_screen.dart';
import 'software_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  ProductCategory? _serviceCategory;
  StreamSubscription? _orderAlertSub;
  final Map<String, int> _lastKnownOrderStatuses = {};
  String? _listenedUid;
  bool _updateDialogShown = false;

  void _openServices({ProductCategory? category}) {
    setState(() {
      _serviceCategory = category;
      _index = 1;
    });
  }

  void _openSoftware() => setState(() => _index = 2);
  void _openRepairs() => setState(() => _index = 3);
  void _openAccount() => setState(() => _index = 4);

  void _checkUpdateDialog(AppState app) {
    if (_updateDialogShown || !app.config.hasUpdate) return;
    _updateDialogShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cfg = app.config;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.system_update_rounded, size: 42, color: Color(0xFF2563EB)),
          title: Text('تحديث جديد متوفر (${cfg.latestVersion})'),
          content: Text(
            cfg.updateNotes.trim().isNotEmpty
                ? cfg.updateNotes.trim()
                : 'تتوفر نسخة أحدث من تطبيق ${Cfg.centerName} بتحسينات وميزات جديدة.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('لاحقاً'),
            ),
            FilledButton.icon(
              onPressed: () async {
                Navigator.pop(ctx);
                final uri = Uri.tryParse(cfg.updateUrl.trim());
                if (uri != null) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.download_rounded),
              label: const Text('تحميل التحديث'),
            ),
          ],
        ),
      );
    });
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
                onPressed: _openAccount,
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
    _ensureOrderStatusListener(app);
    _checkUpdateDialog(app);

    final pages = [
      HomeScreen(
        onOpenServiceCategory: (cat) => _openServices(category: cat),
        onOpenAllServices: () => _openServices(),
        onOpenSoftware: _openSoftware,
        onOpenRepairs: _openRepairs,
        onOpenAccount: _openAccount,
      ),
      CatalogScreen(
        key: ValueKey(_serviceCategory?.name ?? 'all'),
        initialCategory: _serviceCategory,
      ),
      const SoftwareScreen(),
      const RepairTrackingScreen(),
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
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'الخدمات',
          ),
          NavigationDestination(
            icon: Icon(Icons.memory_outlined),
            selectedIcon: Icon(Icons.memory_rounded),
            label: 'السوفتوير',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build_rounded),
            label: 'الصيانة',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
