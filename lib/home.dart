import 'package:flutter/material.dart';
import 'data.dart';
import 'screens.dart';
import 'account.dart';
import 'item.dart';
import 'search.dart';

/// رسم الهاتف في البطاقة الرئيسية (بدون صور خارجية)
class _HeroArt extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final ring = Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = Colors.white.withOpacity(.13);
    for (var i = 1; i <= 5; i++) {
      c.drawCircle(Offset(s.width * .17, s.height * .66), i * 46.0, ring);
    }
    c.save();
    c.translate(s.width * .17, s.height * .66);
    c.rotate(-.2);
    final outer = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 112, height: 214), const Radius.circular(28));
    final screen = Rect.fromCenter(center: Offset.zero, width: 96, height: 198);
    c.drawRRect(outer, Paint()..color = const Color(0xFF0A1160));
    c.drawRRect(outer, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = Colors.white70);
    c.drawRRect(RRect.fromRectAndRadius(screen, const Radius.circular(21)),
        Paint()..shader = const LinearGradient(colors: [Color(0xFF7C8BFF), C.hot], begin: Alignment.topRight, end: Alignment.bottomLeft).createShader(screen));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: const Offset(0, -88), width: 34, height: 9), const Radius.circular(5)), Paint()..color = const Color(0xFF0A1160));
    c.restore();
  }

  @override
  bool shouldRepaint(_) => false;
}

class HomePage extends StatelessWidget {
  final ValueChanged<int> go;
  const HomePage({super.key, required this.go});

  Widget _q(IconData ic, String t, VoidCallback f) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: f,
        child: Padding(padding: const EdgeInsets.all(4), child: Column(children: [
          Container(width: 58, height: 58, decoration: BoxDecoration(color: C.card, shape: BoxShape.circle, border: Border.all(color: C.line)), child: Icon(ic, color: C.brand)),
          gap(6),
          T(t, z: 12, w: FontWeight.w600),
        ])),
      );

  Widget _banners(BuildContext c) {
    final b = Store.banners;
    if (b.isEmpty) return const SizedBox.shrink();
    const cols = [[C.brand, C.deep], [C.hot, Color(0xFFB8340B)], [C.ok, Color(0xFF0A6B45)]];
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(height: 96, child: PageView(controller: PageController(viewportFraction: .92), children: [
        for (var i = 0; i < b.length; i++)
          Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: Panel(
            r: 24, pad: const EdgeInsets.all(18), grad: LinearGradient(colors: cols[i % 3]), onTap: () => go(1),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
              T('${b[i]['t'] ?? ''}', z: 18, w: FontWeight.w800, c: Colors.white),
              T('${b[i]['s'] ?? ''}', z: 12, c: Colors.white70),
            ]),
          )),
      ])),
    );
  }

  Widget _card(BuildContext c, Item x) => Padding(
        padding: const EdgeInsetsDirectional.only(end: 12),
        child: SizedBox(width: 150, child: Panel(
          r: 24, pad: EdgeInsets.zero,
          onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ItemPage(x))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 100, width: double.infinity, child: Stack(children: [
              Positioned.fill(child: Thumb(x, 44)),
              if (x.tag.isNotEmpty) PositionedDirectional(top: 8, start: 8, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: x.tag == 'deal' ? C.hot : C.ok, borderRadius: BorderRadius.circular(10)),
                child: T(x.tag == 'deal' ? 'عرض' : 'جديد', z: 10, w: FontWeight.w800, c: Colors.white),
              )),
            ])),
            Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              T(x.title, z: 13, w: FontWeight.w700),
              x.out
                  ? const T('غير متوفر', z: 12, w: FontWeight.w800, c: C.hot)
                  : x.usd == 0
                      ? const T('السعر عند الطلب', z: 11, w: FontWeight.w700, c: C.hot)
                      : Row(children: [const T('من ', z: 11, c: C.dim), T('\$${x.usd.toStringAsFixed(0)}', z: 16, w: FontWeight.w800, c: C.hot)]),
            ])),
          ]),
        )),
      );

  Widget _strip(BuildContext c, String title, List<Item> xs, {bool more = false}) => xs.isEmpty
      ? const SizedBox.shrink()
      : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          gap(22),
          _head(title, more: more),
          gap(8),
          SizedBox(height: 196, child: ListView(scrollDirection: Axis.horizontal, children: [for (final x in xs) _card(c, x)])),
        ]);

  void _editRate(BuildContext c) {
    final ctl = TextEditingController(text: Cfg.rate.round().toString());
    showDialog(
      context: c,
      builder: (d) => AlertDialog(
        title: const Text('سعر الصرف اليوم'),
        content: TextField(controller: ctl, keyboardType: TextInputType.number, decoration: fld('ليرة جديدة لكل 1 دولار')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('إلغاء')),
          FilledButton(onPressed: () { final v = double.tryParse(ctl.text.trim()); if (v != null && v > 0) Cfg.setRate(v); Navigator.pop(d); }, child: const Text('حفظ')),
        ],
      ),
    );
  }

  void _repair(BuildContext c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const RepairPage()));

  Widget _head(String t, {bool more = false}) => Row(children: [
        Expanded(child: T(t, z: 18, w: FontWeight.w800)),
        if (more) TextButton(onPressed: () => go(1), child: const Text('عرض الكل')),
      ]);

  Widget _mini(IconData ic, String t, int n) => Panel(r: 24, onTap: () => go(n), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(ic, color: C.brand, size: 26),
        const Spacer(),
        T(t, w: FontWeight.w700),
      ]));

  @override
  Widget build(BuildContext context) {
    final top = Store.devices.where((p) => p.group == 'Samsung').take(8).toList();
    final deals = Store.byKey.values.where((x) => x.tag == 'deal').toList();
    final fresh = Store.byKey.values.where((x) => x.tag == 'new').toList();
    final favs = Fav.i.items;
    const g = [
      [Color(0xFF2536F5), Color(0xFF7C8BFF)],
      [Color(0xFFFF5A1F), Color(0xFFFFB27A)],
      [Color(0xFF0D1426), Color(0xFF3A4A80)],
      [Color(0xFF12A86B), Color(0xFF7BE0B4)],
    ];
    const steps = ['اختر الجهاز أو الخدمة', 'أرسل الطلب على واتساب بضغطة', 'حوّل الدفعة عبر شام كاش', 'استلم من المحل أو بالتوصيل'];
    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 28), children: [
        Row(children: [
          const CircleAvatar(radius: 21, backgroundColor: C.brand, child: Text('أ', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800))),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [T('أهلاً بك في', z: 12, c: C.dim), T('مركز الأيوبي للاتصالات', z: 16, w: FontWeight.w800)])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(30), border: Border.all(color: C.line)),
            child: GestureDetector(onLongPress: () => _editRate(context), child: T('\$1 = ${Cfg.rate.round()} ل.ج', z: 12, w: FontWeight.w700)),
          ),
          IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountPage())), icon: const Icon(Icons.account_circle_rounded, color: C.brand, size: 30)),
        ]),
        gap(16),
        Panel(r: 30, onTap: () => showSearch(context: context, delegate: AppSearch()), pad: const EdgeInsets.symmetric(horizontal: 18, vertical: 14), child: const Row(children: [
          Icon(Icons.search_rounded, color: C.dim),
          SizedBox(width: 10),
          T('ابحث عن جهاز أو عطل أو خدمة', c: C.dim),
        ])),
        gap(16),
        ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Container(
            height: 240,
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [C.brand, C.deep], begin: Alignment.topRight, end: Alignment.bottomLeft)),
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _HeroArt())),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(width: 170, child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const T('موبايلك وكل\nما يحتاجه', z: 23, w: FontWeight.w800, c: Colors.white),
                    gap(6),
                    const T('أجهزة وصيانة وخدمات بسعر واضح', z: 12, c: Colors.white70),
                    gap(14),
                    FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: C.brand), onPressed: () => go(1), child: const Text('تصفّح الأجهزة')),
                  ])),
                ),
              ),
            ]),
          ),
        ),
        gap(18),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _q(Icons.timeline_rounded, 'تتبّع جهازي', () => _repair(context)),
          _q(Icons.calculate_rounded, 'سعر الصيانة', () => _repair(context)),
          _q(Icons.chat_rounded, 'واتساب', () => openWa('السلام عليكم، أريد الاستفسار')),
          _q(Icons.account_balance_wallet_rounded, 'شام كاش', () => go(4)),
        ]),
        gap(22),
        _banners(context),
        _strip(context, 'عروض اليوم', deals),
        _strip(context, 'وصل حديثاً', fresh),
        _strip(context, 'مفضلتي', favs),
        _strip(context, 'الأكثر طلبًا', top, more: true),
        gap(22),
        _head('خدماتنا'),
        gap(10),
        SizedBox(height: 210, child: Row(children: [
          Expanded(flex: 5, child: Panel(
            r: 28, pad: const EdgeInsets.all(20), onTap: () => _repair(context),
            grad: const LinearGradient(colors: [C.ink, Color(0xFF1B2A55)], begin: Alignment.topRight, end: Alignment.bottomLeft),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.build_circle_rounded, color: Colors.white, size: 32),
              Spacer(),
              T('الصيانة', z: 22, w: FontWeight.w800, c: Colors.white),
              T('اعرف التكلفة قبل أن تأتي وتابع جهازك', z: 12, c: Colors.white70),
            ]),
          )),
          const SizedBox(width: 12),
          Expanded(flex: 4, child: Column(children: [
            Expanded(child: _mini(Icons.bolt_rounded, 'الخدمات الرقمية', 3)),
            gap(12),
            Expanded(child: _mini(Icons.desktop_windows_rounded, 'شاشات وقطع', 2)),
          ])),
        ])),
        gap(16),
        const Panel(r: 24, child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _Trust(Icons.verified_rounded, 'كفالة'),
          _Trust(Icons.local_shipping_rounded, 'توصيل مجاني'),
          _Trust(Icons.payments_rounded, 'شام كاش'),
        ])),
        gap(22),
        _head('كيف تشتري؟'),
        gap(10),
        Panel(child: Column(children: [
          for (var i = 0; i < steps.length; i++)
            Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
              CircleAvatar(radius: 14, backgroundColor: C.brand, child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700))),
              const SizedBox(width: 12),
              Expanded(child: T(steps[i], w: FontWeight.w600)),
            ])),
        ])),
        gap(16),
        const Panel(child: Row(children: [
          Icon(Icons.place_rounded, color: C.hot),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [T(Cfg.address, w: FontWeight.w700), T(Cfg.hours, z: 12, c: C.dim)])),
        ])),
      ]),
    );
  }
}

class _Trust extends StatelessWidget {
  final IconData ic;
  final String t;
  const _Trust(this.ic, this.t);
  @override
  Widget build(BuildContext context) => Column(children: [Icon(ic, color: C.ok, size: 26), gap(4), T(t, z: 12, w: FontWeight.w700)]);
}
