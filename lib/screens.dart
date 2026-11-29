import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'cloud.dart';
import 'data.dart';
import 'item.dart';

class T extends StatelessWidget {
  final String s;
  final double z;
  final FontWeight w;
  final Color? c;
  const T(this.s, {super.key, this.z = 14, this.w = FontWeight.w500, this.c});
  @override
  Widget build(BuildContext context) => Text(s, style: TextStyle(fontSize: z, fontWeight: w, color: c, height: 1.45));
}

class Panel extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Gradient? grad;
  final double r;
  final EdgeInsets pad;
  const Panel({super.key, required this.child, this.onTap, this.grad, this.r = 20, this.pad = const EdgeInsets.all(16)});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(color: grad == null ? C.card : null, gradient: grad, borderRadius: BorderRadius.circular(r), border: grad == null ? Border.all(color: C.line) : null),
          child: InkWell(borderRadius: BorderRadius.circular(r), onTap: onTap, child: Padding(padding: pad, child: child)),
        ),
      );
}

class Pg extends StatelessWidget {
  final String title, sub;
  final List<Widget> kids;
  const Pg(this.title, this.sub, this.kids, {super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 28), children: [
          T(title, z: 28, w: FontWeight.w800),
          T(sub, c: C.dim),
          const SizedBox(height: 20),
          ...kids,
        ]),
      );
}

const _grads = [
  [Color(0xFF2536F5), Color(0xFF7C8BFF)],
  [Color(0xFFFF5A1F), Color(0xFFFFB27A)],
  [Color(0xFF0D1426), Color(0xFF3A4A80)],
  [Color(0xFF12A86B), Color(0xFF7BE0B4)],
];

/// صورة المنتج (من الرابط الذي يضعه المالك) أو بديل ملوّن
class Thumb extends StatelessWidget {
  final Item x;
  final double icon;
  final BoxFit fit;
  const Thumb(this.x, this.icon, {super.key, this.fit = BoxFit.cover});
  @override
  Widget build(BuildContext context) {
    final ph = Container(
      decoration: BoxDecoration(gradient: LinearGradient(colors: _grads[x.group.codeUnits.fold(0, (a, b) => a + b) % 4], begin: Alignment.topRight, end: Alignment.bottomLeft)),
      child: Center(child: Icon(const [Icons.smartphone_rounded, Icons.desktop_windows_rounded, Icons.bolt_rounded][x.kind], color: Colors.white, size: icon)),
    );
    final u = x.img;
    return ClipRRect(
      borderRadius: BorderRadius.circular(icon > 40 ? 24 : 14),
      child: u == null || u.isEmpty ? ph : ColoredBox(color: Colors.white, child: Image.network(u, fit: fit, loadingBuilder: (_, child, p) => p == null ? child : ph, errorBuilder: (_, __, ___) => ph)),
    );
  }
}

Widget gap([double h = 12]) => SizedBox(height: h);

InputDecoration fld(String hint, {Widget? icon}) => InputDecoration(
    hintText: hint, prefixIcon: icon, filled: true, fillColor: C.card,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none));

Widget price(double usd) => usd == 0 ? const T('السعر عند الطلب', z: 12, w: FontWeight.w700, c: C.hot) : Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      T('\$${usd.toStringAsFixed(usd % 1 == 0 ? 0 : 1)}', z: 18, w: FontWeight.w800, c: C.hot),
      T(Cfg.syp(usd), z: 11, c: C.dim),
    ]);

// ───── كتالوج عام: أجهزة / شاشات / خدمات ─────
class CatalogPage extends StatefulWidget {
  final String title, hint;
  final List<Item> items;
  const CatalogPage(this.title, this.hint, this.items, {super.key});
  @override
  State<CatalogPage> createState() => _CatState();
}

class _CatState extends State<CatalogPage> {
  String q = '', g = 'الكل';
  int sort = 0;
  double maxP = 0;
  @override
  Widget build(BuildContext context) {
    final groups = ['الكل', 'المفضلة', ...{for (final x in widget.items) x.group}];
    final list = widget.items.where((x) => (g == 'الكل' || (g == 'المفضلة' ? Fav.i.has(x) : x.group == g)) && (q.isEmpty || '${x.group} ${x.title}'.toLowerCase().contains(q)) && (maxP == 0 || x.usd <= maxP)).toList();
    if (sort != 0) list.sort((a, b) => sort == 1 ? a.usd.compareTo(b.usd) : b.usd.compareTo(a.usd));
    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: T(widget.title, z: 26, w: FontWeight.w800)),
              PopupMenuButton<int>(
                icon: const Icon(Icons.sort_rounded), tooltip: 'ترتيب', onSelected: (v) => setState(() => sort = v),
                itemBuilder: (_) => const [PopupMenuItem(value: 0, child: Text('الافتراضي')), PopupMenuItem(value: 1, child: Text('الأرخص أولاً')), PopupMenuItem(value: 2, child: Text('الأغلى أولاً'))],
              ),
              if (widget.items.isNotEmpty && widget.items.first.kind == 0)
                PopupMenuButton<double>(
                  icon: Icon(Icons.filter_alt_rounded, color: maxP == 0 ? null : C.brand), tooltip: 'حد أقصى للسعر', onSelected: (v) => setState(() => maxP = v),
                  itemBuilder: (_) => const [PopupMenuItem(value: 0.0, child: Text('كل الأسعار')), PopupMenuItem(value: 150.0, child: Text('حتى 150\$')), PopupMenuItem(value: 300.0, child: Text('حتى 300\$')), PopupMenuItem(value: 600.0, child: Text('حتى 600\$')), PopupMenuItem(value: 1000.0, child: Text('حتى 1000\$'))],
                ),
            ]),
            gap(),
            TextField(onChanged: (v) => setState(() => q = v.trim().toLowerCase()), decoration: fld(widget.hint, icon: const Icon(Icons.search_rounded))),
            gap(10),
            SizedBox(height: 84, child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final b in groups) _BrandTile(b, b == g, () => setState(() => g = b)),
            ])),
          ]),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: T('لا نتائج. جرّب كلمة أخرى أو راسلنا على واتساب', c: C.dim))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final x = list[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Panel(r: 16, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ItemPage(x))), pad: const EdgeInsets.fromLTRB(10, 10, 8, 10), child: Row(children: [
                        SizedBox(width: 50, height: 50, child: Hero(tag: 'img_${x.key}', child: Thumb(x, 22))),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [T(x.title, w: FontWeight.w700), T(x.group, z: 12, c: C.dim)])),
                        x.out ? const T('غير متوفر', z: 12, w: FontWeight.w800, c: C.hot) : price(x.usd),
                        IconButton.filled(
                          icon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
                          onPressed: () {
                            if (x.out) { Cloud.toast('غير متوفر حالياً'); return; }
                            Cart.i.add(x);
                            HapticFeedback.lightImpact();
                            final m = ScaffoldMessenger.of(context);
                            m.hideCurrentSnackBar();
                            m.showSnackBar(SnackBar(duration: const Duration(seconds: 1), content: Text('أُضيف للسلة: ${x.title}')));
                          },
                        ),
                      ])),
                    );
                  }),
        ),
      ]),
    );
  }
}

// ───── السلة وإرسال الطلب ─────
class CartPage extends StatefulWidget {
  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartState();
}

class _CartState extends State<CartPage> {
  final note = TextEditingController();
  final nameC = TextEditingController(text: Cart.i.name), phoneC = TextEditingController(text: Cart.i.phone);
  bool delivery = false;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Cart.i,
        builder: (_, __) {
          final c = Cart.i;
          return Pg('السلة', c.count == 0 ? 'سلتك فارغة. أضف أجهزة أو شاشات أو خدمات.' : '${c.count} عناصر', [
            for (final e in c.lines.entries)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Panel(r: 16, pad: const EdgeInsets.fromLTRB(16, 8, 4, 8), child: Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  T(e.key.title, w: FontWeight.w700),
                  T('${e.key.group} · ${e.key.usd == 0 ? "السعر عند الطلب" : "\$${(e.key.usd * e.value).toStringAsFixed(0)}"}', z: 12, c: C.dim),
                ])),
                IconButton(onPressed: () => c.dec(e.key), icon: const Icon(Icons.remove_circle_outline)),
                T('${e.value}', w: FontWeight.w800),
                IconButton(onPressed: () => c.add(e.key), icon: const Icon(Icons.add_circle_outline)),
              ]))),
            if (c.count > 0) ...[
              gap(8),
              TextField(controller: nameC, decoration: fld('الاسم', icon: const Icon(Icons.person_outline))),
              gap(8),
              TextField(controller: phoneC, keyboardType: TextInputType.phone, decoration: fld('رقم الهاتف', icon: const Icon(Icons.phone_outlined))),
              gap(8),
              Row(children: [
                ChoiceChip(label: const Text('استلام من المحل'), selected: !delivery, onSelected: (_) => setState(() => delivery = false)),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('توصيل'), selected: delivery, onSelected: (_) => setState(() => delivery = true)),
              ]),
              gap(8),
              TextField(controller: note, maxLines: 2, decoration: fld('ملاحظات: رقم اللاعب (ID)، منطقتك، أو أي تفصيل')),
              gap(14),
              Panel(r: 28, pad: const EdgeInsets.all(22), grad: const LinearGradient(colors: [C.brand, C.deep]), child: SizedBox(width: double.infinity, child: Column(children: [
                const T('الإجمالي التقريبي', c: Colors.white70),
                T('\$${c.total.toStringAsFixed(0)}', z: 34, w: FontWeight.w800, c: Colors.white),
                T(Cfg.syp(c.total), c: Colors.white70),
              ]))),
              gap(6),
              const T('السعر النهائي يُؤكَّد على واتساب قبل الدفع.', z: 12, c: C.hot),
              gap(12),
              SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: () { c.send(note.text, name: nameC.text, phone: phoneC.text, delivery: delivery); note.clear(); },
                icon: const Icon(Icons.chat_rounded), label: const Text('أرسل الطلب عبر واتساب'))),
            ],
            gap(20),
            Panel(r: 24, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const T('الدفع عبر شام كاش', w: FontWeight.w800, z: 16),
              gap(4),
              const T('بعد تأكيد الطلب حوّل المبلغ إلى هذا الحساب وأرسل صورة الإشعار.', z: 12, c: C.dim),
              Row(children: [
                const Expanded(child: SelectableText(Cfg.shamCash, style: TextStyle(fontSize: 12, color: C.brand, fontWeight: FontWeight.w700))),
                IconButton(icon: const Icon(Icons.copy_rounded), onPressed: () {
                  Clipboard.setData(const ClipboardData(text: Cfg.shamCash));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رقم الحساب')));
                }),
              ]),
            ])),
            if (c.history.isNotEmpty) ...[
              gap(20),
              const T('طلباتي السابقة', w: FontWeight.w800, z: 16),
              gap(8),
              for (final h in c.history.take(10)) Padding(padding: const EdgeInsets.only(bottom: 6), child: T('${h.split('|')[0]} · \$${h.split('|')[1]} · ${h.split('|')[2]} عناصر', c: C.dim)),
            ],
          ]);
        },
      );
}

// ───── الصيانة: سعر الشاشة + تتبع الجهاز ─────
class RepairPage extends StatefulWidget {
  const RepairPage({super.key});
  @override
  State<RepairPage> createState() => _RepairState();
}

class _RepairState extends State<RepairPage> {
  Item? pick;
  final code = TextEditingController();
  int? stage;
  bool searched = false;

  Widget _step(int i) {
    final done = i <= stage!, last = i == Track.stages.length - 1;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(width: 28, height: 28, decoration: BoxDecoration(shape: BoxShape.circle, color: done ? C.ok : C.card, border: Border.all(color: done ? C.ok : C.line, width: 2)), child: done ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null),
        if (!last) Container(width: 2, height: 30, color: i < stage! ? C.ok : C.line),
      ]),
      const SizedBox(width: 14),
      Padding(padding: const EdgeInsets.only(top: 3), child: T(Track.stages[i], w: i == stage ? FontWeight.w800 : FontWeight.w500, c: done ? null : C.dim)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final p = pick;
    return Scaffold(
      appBar: AppBar(backgroundColor: C.bg, scrolledUnderElevation: 0),
      body: Pg('الصيانة', 'اعرف سعر الشاشة وتابع جهازك', [
        const T('سعر تغيير الشاشة', z: 18, w: FontWeight.w800),
        gap(8),
        Autocomplete<Item>(
          displayStringForOption: (x) => '${x.group} ${x.title}',
          optionsBuilder: (v) => v.text.trim().isEmpty ? const <Item>[] : Store.screens.where((x) => '${x.group} ${x.title}'.toLowerCase().contains(v.text.trim().toLowerCase())).take(8),
          onSelected: (x) => setState(() => pick = x),
          fieldViewBuilder: (_, ctl, fn, __) => TextField(controller: ctl, focusNode: fn, decoration: fld('اكتب موديل جهازك: A16 أو Note 14 أو Hot 60', icon: const Icon(Icons.search_rounded))),
        ),
        if (p != null) ...[
          gap(14),
          Panel(r: 28, pad: const EdgeInsets.all(22), grad: const LinearGradient(colors: [C.brand, C.deep]), child: SizedBox(width: double.infinity, child: Column(children: [
            T('${p.group} ${p.title}', c: Colors.white70),
            T('\$${p.usd.toStringAsFixed(1)}', z: 34, w: FontWeight.w800, c: Colors.white),
            T(Cfg.syp(p.usd), c: Colors.white70),
          ]))),
          gap(6),
          const T('سعر الشاشة فقط. أجرة التركيب تُحدَّد بعد الفحص.', z: 12, c: C.hot),
          gap(10),
          SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: () => openWa('أريد تغيير شاشة ${p.group} ${p.title} — السعر المعروض: \$${p.usd.toStringAsFixed(1)}'), icon: const Icon(Icons.build_rounded), label: const Text('اطلب التغيير'))),
        ],
        gap(28),
        const T('تتبّع جهازي', z: 18, w: FontWeight.w800),
        gap(8),
        Row(children: [
          Expanded(child: TextField(controller: code, textCapitalization: TextCapitalization.characters, decoration: fld('رقم الطلب، مثال: AY-1042'))),
          const SizedBox(width: 10),
          FilledButton(onPressed: () async { final s = await Cloud.repairStage(code.text.trim().toUpperCase()); setState(() { stage = s; searched = true; }); }, child: const Text('بحث')),
        ]),
        gap(16),
        if (searched && stage == null) const T('لا يوجد طلب بهذا الرقم. تأكد منه أو راسلنا على واتساب.', c: C.hot),
        if (stage != null) for (var i = 0; i < Track.stages.length; i++) _step(i),
        if (stage != null && Cloud.ready) ...[
          gap(12),
          OutlinedButton.icon(
            onPressed: () async { await Cloud.follow('repair_${code.text.trim().toUpperCase()}'); Cloud.toast('سنُبلغك عند أي تحديث على جهازك'); },
            icon: const Icon(Icons.notifications_active_rounded), label: const Text('أبلغني عند أي تحديث')),
        ],
      ]),
    );
  }
}

/// بلاطة ماركة/قسم: دائرة ملوّنة بحرف الماركة (تُستبدل بالشعار عند توفره)
class _BrandTile extends StatelessWidget {
  final String name;
  final bool sel;
  final VoidCallback onTap;
  const _BrandTile(this.name, this.sel, this.onTap);
  @override
  Widget build(BuildContext context) {
    final fav = name == 'المفضلة', all = name == 'الكل';
    final col = fav ? C.hot : (all ? C.brand : _grads[name.codeUnits.fold(0, (a, b) => a + b) % 4][0]);
    final fg = sel ? Colors.white : col;
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: 12),
        child: Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200), width: 52, height: 52,
            decoration: BoxDecoration(shape: BoxShape.circle, color: sel ? col : col.withOpacity(.14)),
            child: Center(child: fav
                ? Icon(Icons.favorite_rounded, color: fg)
                : all
                    ? Icon(Icons.apps_rounded, color: fg)
                    : Text(name.isEmpty ? '' : String.fromCharCode(name.runes.first).toUpperCase(), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: fg))),
          ),
          const SizedBox(height: 4),
          SizedBox(width: 64, child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: sel ? FontWeight.w800 : FontWeight.w500))),
        ]),
      ),
    );
  }
}
