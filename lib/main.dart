import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cloud.dart';
import 'data.dart';
import 'screens.dart';
import 'home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.load();
  await Cloud.init();
  await Cart.i.init();
  await Fav.i.init();
  runApp(const AyoubiApp());
}

class AyoubiApp extends StatefulWidget {
  const AyoubiApp({super.key});
  @override
  State<AyoubiApp> createState() => _AppState();
}

class _AppState extends State<AyoubiApp> with WidgetsBindingObserver {
  @override
  void initState() { super.initState(); WidgetsBinding.instance.addObserver(this); }
  @override
  void dispose() { WidgetsBinding.instance.removeObserver(this); super.dispose(); }
  @override
  void didChangePlatformBrightness() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final dark = WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
    C.dark = dark;
    final br = dark ? Brightness.dark : Brightness.light;
    final base = ThemeData(useMaterial3: true, brightness: br, scaffoldBackgroundColor: C.bg, colorScheme: ColorScheme.fromSeed(seedColor: C.brand, brightness: br, surface: C.card));
    final ink = dark ? Colors.white : C.ink;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: Cloud.messenger,
      title: 'مركز الأيوبي',
      theme: base.copyWith(
        textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(bodyColor: ink, displayColor: ink),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: C.card,
          indicatorColor: C.brand.withOpacity(.12),
          labelTextStyle: WidgetStatePropertyAll(GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ),
      builder: (c, child) => KeyedSubtree(key: ValueKey(dark), child: Directionality(textDirection: TextDirection.rtl, child: child!)),
      home: const Shell(),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int i = 0;
  void _r() => setState(() {});
  @override
  void initState() { super.initState(); Cfg.rateN.addListener(_r); Store.rev.addListener(_r); Fav.i.addListener(_r); }
  @override
  void dispose() { Cfg.rateN.removeListener(_r); Store.rev.removeListener(_r); Fav.i.removeListener(_r); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(index: i, children: [
          HomePage(go: (n) => setState(() => i = n)),
          CatalogPage('الأجهزة', 'ابحث: A16 أو Redmi 15 أو iPhone', Store.devices),
          CatalogPage('شاشات وقطع', 'ابحث عن موديل الشاشة', Store.screens),
          CatalogPage('الخدمات الرقمية', 'ابحث عن لعبة أو خدمة', Store.services),
          CartPage(),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: i,
          onDestinationSelected: (n) => setState(() => i = n),
          destinations: [
            const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            const NavigationDestination(icon: Icon(Icons.phone_android_outlined), selectedIcon: Icon(Icons.phone_android_rounded), label: 'الأجهزة'),
            const NavigationDestination(icon: Icon(Icons.desktop_windows_outlined), selectedIcon: Icon(Icons.desktop_windows_rounded), label: 'الشاشات'),
            const NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt_rounded), label: 'الخدمات'),
            NavigationDestination(
              icon: ListenableBuilder(listenable: Cart.i, builder: (_, __) => AnimatedSwitcher(duration: const Duration(milliseconds: 250), transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c), child: Badge(key: ValueKey(Cart.i.count), isLabelVisible: Cart.i.count > 0, label: Text('${Cart.i.count}'), child: const Icon(Icons.shopping_bag_outlined)))),
              selectedIcon: const Icon(Icons.shopping_bag_rounded),
              label: 'السلة',
            ),
          ],
        ),
      );
}
