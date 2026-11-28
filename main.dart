import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data.dart';
import 'screens.dart';

void main() => runApp(const AyoubiApp());

class AyoubiApp extends StatelessWidget {
  const AyoubiApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: C.bg,
      colorScheme: ColorScheme.fromSeed(seedColor: C.brand, surface: C.card),
    );
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مركز الأيوبي',
      theme: base.copyWith(
        textTheme: GoogleFonts.cairoTextTheme(base.textTheme).apply(bodyColor: C.ink, displayColor: C.ink),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: C.card,
          indicatorColor: C.brand.withOpacity(.12),
          labelTextStyle: WidgetStatePropertyAll(GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600)),
        ),
      ),
      builder: (c, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: i, children: [
        HomePage(go: (n) => setState(() => i = n)),
        const PhonesPage(),
        const RepairPage(),
        const ServicesPage(),
        const ProPage(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (n) => setState(() => i = n),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.phone_android_outlined), selectedIcon: Icon(Icons.phone_android_rounded), label: 'الأجهزة'),
          NavigationDestination(icon: Icon(Icons.build_circle_outlined), selectedIcon: Icon(Icons.build_circle_rounded), label: 'الصيانة'),
          NavigationDestination(icon: Icon(Icons.bolt_outlined), selectedIcon: Icon(Icons.bolt_rounded), label: 'الخدمات'),
          NavigationDestination(icon: Icon(Icons.engineering_outlined), selectedIcon: Icon(Icons.engineering_rounded), label: 'الفنيون'),
        ],
      ),
    );
  }
}
