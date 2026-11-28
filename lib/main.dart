import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/config.dart';
import 'screens/cart_page.dart';
import 'screens/catalog_page.dart';
import 'screens/home_page.dart';
import 'services/cart_service.dart';
import 'services/remote_service.dart';
import 'services/store_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    StoreService.load(),
    CartService.instance.init(),
    RemoteService.instance.init(),
  ]);
  RemoteService.instance.refresh();
  runApp(const AyoubiApp());
}

class AyoubiApp extends StatelessWidget {
  const AyoubiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.brand,
        surface: AppColors.card,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مركز الأيوبي',
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: base.copyWith(
        textTheme: GoogleFonts.cairoTextTheme(base.textTheme)
            .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.card,
          indicatorColor: AppColors.brand.withAlpha(31),
          labelTextStyle: WidgetStatePropertyAll(
            GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            HomePage(onNavigate: (n) => setState(() => _index = n)),
            CatalogPage(
              title: 'الأجهزة',
              hint: 'ابحث: A16 أو Redmi 15 أو iPhone',
              items: StoreService.devices,
            ),
            CatalogPage(
              title: 'شاشات وقطع',
              hint: 'ابحث عن موديل الشاشة',
              items: StoreService.screens,
            ),
            CatalogPage(
              title: 'الخدمات الرقمية',
              hint: 'ابحث عن لعبة أو خدمة',
              items: StoreService.services,
            ),
            const CartPage(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (n) => setState(() => _index = n),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'الرئيسية',
            ),
            const NavigationDestination(
              icon: Icon(Icons.phone_android_outlined),
              selectedIcon: Icon(Icons.phone_android_rounded),
              label: 'الأجهزة',
            ),
            const NavigationDestination(
              icon: Icon(Icons.desktop_windows_outlined),
              selectedIcon: Icon(Icons.desktop_windows_rounded),
              label: 'الشاشات',
            ),
            const NavigationDestination(
              icon: Icon(Icons.bolt_outlined),
              selectedIcon: Icon(Icons.bolt_rounded),
              label: 'الخدمات',
            ),
            NavigationDestination(
              icon: ListenableBuilder(
                listenable: CartService.instance,
                builder: (_, __) => Badge(
                  isLabelVisible: CartService.instance.count > 0,
                  label: Text('${CartService.instance.count}'),
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
              ),
              selectedIcon: const Icon(Icons.shopping_bag_rounded),
              label: 'السلة',
            ),
          ],
        ),
      );
}
