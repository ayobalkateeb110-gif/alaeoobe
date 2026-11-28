import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data.dart';

// ───── مكونات مشتركة ─────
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
          decoration: BoxDecoration(
            color: grad == null ? C.card : null,
            gradient: grad,
            borderRadius: BorderRadius.circular(r),
            border: grad == null ? Border.all(color: C.line) : null,
          ),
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

Widget gap([double h = 12]) => SizedBox(height: h);

Widget price(double usd) => Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
      T('\$${usd.toStringAsFixed(usd % 1 == 0 ? 0 : 2)}', z: 18, w: FontWeight.w800, c: C.hot),
      T(Cfg.syp(usd), z: 11, c: C.dim),
    ]);

// ───── الرئيسية ─────
class HomePage extends StatelessWidget {
  final ValueChanged<int> go;
  const HomePage({super.key, required this.go});
  @override
  Widget build(BuildContext context) {
    const tiles = [
      (Icons.phone_android_rounded, 'الأجهزة', 'هواتف بالدولار وبالليرة', 1),
      (Icons.build_circle_rounded, 'الصيانة', 'سعر تقريبي وتتبّع جهازك', 2),
      (Icons.bolt_rounded, 'الخدمات الرقمية', 'ألعاب وشحن وتفعيلات', 3),
      (Icons.engineering_rounded, 'للفنيين', 'قطع وسوفتوير بالجملة', 4),
    ];
    const steps = ['اختر الجهاز أو الخدمة', 'أرسل الطلب على واتساب بضغطة', 'حوّل الدفعة عبر شام كاش', 'استلم من المحل أو بالتوصيل'];
    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 28), children: [
        Row(children: [
          const Expanded(child: T('مركز الأيوبي للاتصالات', z: 20, w: FontWeight.w800)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(30), border: Border.all(color: C.line)),
            child: T('\$1 = ${Cfg.rate.round()} ل.ج', z: 12, w: FontWeight.w700),
          ),
        ]),
        gap(16),
        Panel(
          r: 32,
          pad: const EdgeInsets.all(24),
          grad: const LinearGradient(colors: [C.brand, C.deep], begin: Alignment.topRight, end: Alignment.bottomLeft),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const T('هاتفك الجديد وصيانته\nوكل ما يحتاجه', z: 26, w: FontWeight.w800, c: Colors.white),
            gap(8),
            const T('أسعار واضحة بالدولار، وتوصيل مجاني ضمن الجيزة.', c: Colors.white70),
            gap(18),
            Row(children: [
              FilledButton(style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: C.brand), onPressed: () => go(2), child: const Text('تتبّع جهازي')),
              const SizedBox(width: 10),
              OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)), onPressed: () => openWa('السلام عليكم، أريد الاستفسار'), child: const Text('تواصل واتساب')),
            ]),
          ]),
        ),
        gap(16),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.08,
          children: [
            for (final (ic, t, s, n) in tiles)
              Panel(r: 28, onTap: () => go(n), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: C.brand.withOpacity(.1), borderRadius: BorderRadius.circular(14)), child: Icon(ic, color: C.brand)),
                const Spacer(),
                T(t, z: 16, w: FontWeight.w800),
                T(s, z: 12, c: C.dim),
              ])),
          ],
        ),
        gap(20),
        const T('كيف تشتري؟', z: 18, w: FontWeight.w800),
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

// ───── الأجهزة ─────
class PhonesPage extends StatefulWidget {
  const PhonesPage({super.key});
  @override
  State<PhonesPage> createState() => _PhonesState();
}

class _PhonesState extends State<PhonesPage> {
  String brand = 'الكل';

  void _order(Phone p) {
    String sel = p.vars.keys.first;
    showModalBottomSheet(
      context: context, backgroundColor: C.card, showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (ctx, set) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            T(p.name, z: 20, w: FontWeight.w800),
            gap(14),
            Wrap(spacing: 8, children: [for (final k in p.vars.keys) ChoiceChip(label: Text(k), selected: sel == k, onSelected: (_) => set(() => sel = k))]),
            gap(16),
            Row(children: [const Expanded(child: T('السعر التقريبي', c: C.dim)), price(p.vars[sel]!)]),
            gap(4),
            const T('يُؤكَّد السعر والتوفر عند الطلب. الدفع مسبقًا عبر شام كاش.', z: 12, c: C.dim),
            gap(16),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: () => openWa('أريد طلب ${p.name} — النسخة: $sel — السعر المعروض: \$${p.vars[sel]!.toStringAsFixed(0)}. أرجو تأكيد السعر والتوفر.'),
              icon: const Icon(Icons.chat_rounded), label: const Text('اطلب عبر واتساب'))),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brands = ['الكل', ...{for (final p in Repo.phones) p.brand}];
    final list = Repo.phones.where((p) => brand == 'الكل' || p.brand == brand);
    return Pg('الأجهزة', 'اضغط على الجهاز لاختيار النسخة وإرسال الطلب', [
      SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, children: [
        for (final b in brands) Padding(padding: const EdgeInsets.only(left: 8), child: ChoiceChip(label: Text(b), selected: b == brand, onSelected: (_) => setState(() => brand = b))),
      ])),
      gap(14),
      for (final p in list)
        Padding(padding: const EdgeInsets.only(bottom: 12), child: Panel(onTap: () => _order(p), child: Row(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.smartphone_rounded, color: C.brand)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            T(p.name, z: 16, w: FontWeight.w700),
            T('${p.vars.length} نسخ · ${p.brand}', z: 12, c: C.dim),
          ])),
          price(p.from),
        ]))),
    ]);
  }
}

// ───── الصيانة ─────
class RepairPage extends StatefulWidget {
  const RepairPage({super.key});
  @override
  State<RepairPage> createState() => _RepairState();
}

class _RepairState extends State<RepairPage> {
  int tab = 0;
  Phone dev = Repo.phones.first;
  Fault? fault;
  final code = TextEditingController();
  int? stage;
  bool searched = false;

  Widget _estimate() {
    final tier = dev.from < 200 ? 1.0 : (dev.from < 350 ? 1.6 : 2.5);
    final f = fault;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const T('اختر جهازك', w: FontWeight.w700),
      gap(8),
      DropdownButtonFormField<Phone>(
        value: dev, dropdownColor: C.card,
        decoration: InputDecoration(filled: true, fillColor: C.card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
        items: [for (final p in Repo.phones) DropdownMenuItem(value: p, child: Text(p.name))],
        onChanged: (v) => setState(() => dev = v!),
      ),
      gap(20),
      const T('ما المشكلة؟', w: FontWeight.w700),
      gap(8),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final x in Repo.faults) ChoiceChip(avatar: Icon(x.icon, size: 18), label: Text(x.name), selected: f == x, onSelected: (_) => setState(() => fault = x)),
      ]),
      if (f != null) ...[
        gap(20),
        Panel(r: 28, pad: const EdgeInsets.all(22), grad: const LinearGradient(colors: [C.brand, C.deep]), child: SizedBox(width: double.infinity, child: Column(children: [
          const T('التكلفة التقريبية', c: Colors.white70),
          T('\$${(f.lo * tier).round()} – \$${(f.hi * tier).round()}', z: 32, w: FontWeight.w800, c: Colors.white),
          T('${Cfg.syp(f.lo * tier)} – ${Cfg.syp(f.hi * tier)}', z: 13, c: Colors.white70),
        ]))),
        gap(8),
        const T('السعر النهائي بعد الفحص، ولا نبدأ قبل موافقتك.', z: 12, c: C.hot),
        gap(12),
        SizedBox(width: double.infinity, child: FilledButton.icon(
          onPressed: () => openWa('أريد صيانة ${dev.name} — العطل: ${f.name} — التقدير: \$${(f.lo * tier).round()}–\$${(f.hi * tier).round()}'),
          icon: const Icon(Icons.build_rounded), label: const Text('اطلب الصيانة'))),
      ],
    ]);
  }

  Widget _step(int i) {
    final done = i <= stage!, last = i == Repo.stages.length - 1;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(width: 28, height: 28, decoration: BoxDecoration(shape: BoxShape.circle, color: done ? C.ok : C.card, border: Border.all(color: done ? C.ok : C.line, width: 2)), child: done ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null),
        if (!last) Container(width: 2, height: 30, color: i < stage! ? C.ok : C.line),
      ]),
      const SizedBox(width: 14),
      Padding(padding: const EdgeInsets.only(top: 3), child: T(Repo.stages[i], w: i == stage ? FontWeight.w800 : FontWeight.w500, c: done ? null : C.dim)),
    ]);
  }

  Widget _track() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const T('أدخل رقم الطلب الذي استلمته من المحل (مثال: AY-1042)', c: C.dim),
        gap(12),
        Row(children: [
          Expanded(child: TextField(
            controller: code, textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(hintText: 'AY-0000', filled: true, fillColor: C.card, border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
          )),
          const SizedBox(width: 10),
          FilledButton(onPressed: () => setState(() { stage = Repo.track(code.text.trim().toUpperCase()); searched = true; }), child: const Text('بحث')),
        ]),
        gap(20),
        if (searched && stage == null) const T('لا يوجد طلب بهذا الرقم. تأكد منه أو راسلنا على واتساب.', c: C.hot),
        if (stage != null) for (var i = 0; i < Repo.stages.length; i++) _step(i),
      ]);

  @override
  Widget build(BuildContext context) => Pg('الصيانة', 'اعرف التكلفة قبل أن تأتي، وتابع جهازك من بيتك', [
        SizedBox(width: double.infinity, child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('تقدير السعر'), icon: Icon(Icons.calculate_rounded)),
            ButtonSegment(value: 1, label: Text('تتبّع جهازي'), icon: Icon(Icons.timeline_rounded)),
          ],
          selected: {tab}, onSelectionChanged: (s) => setState(() => tab = s.first),
        )),
        gap(20),
        tab == 0 ? _estimate() : _track(),
      ]);
}

// ───── الخدمات الرقمية ─────
class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});
  @override
  Widget build(BuildContext context) => Pg('الخدمات الرقمية', 'شحن وتفعيلات بأسعار واضحة', [
        for (final s in Repo.services)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Panel(r: 18, child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [T(s.title, z: 16, w: FontWeight.w700), T(s.group, z: 12, c: C.dim)])),
            price(s.usd),
            const SizedBox(width: 12),
            FilledButton.tonal(onPressed: () => openWa('أريد طلب ${s.group} — ${s.title} — السعر المعروض: \$${s.usd}. أرجو تأكيد التفاصيل.'), child: const Text('اطلب')),
          ]))),
        gap(8),
        Panel(r: 28, pad: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const T('الدفع عبر شام كاش', z: 18, w: FontWeight.w800),
          gap(6),
          const T('أكّد طلبك على واتساب أولًا، ثم حوّل الدفعة وأرسل صورة الإشعار. نبدأ التنفيذ بعد التأكد من التحويل.', c: C.dim),
          gap(12),
          Row(children: [
            const Expanded(child: SelectableText(Cfg.shamCash, style: TextStyle(fontSize: 12, color: C.brand, fontWeight: FontWeight.w700))),
            IconButton(
              icon: const Icon(Icons.copy_rounded),
              onPressed: () {
                Clipboard.setData(const ClipboardData(text: Cfg.shamCash));
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ رقم الحساب')));
              },
            ),
          ]),
        ])),
        gap(16),
        const T('خدمات أخرى', w: FontWeight.w700),
        gap(8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in ['بطاريات وقطع غيار', 'شرائح وتعبئة رصيد', 'نقل البيانات لجهاز جديد', 'إكسسوارات'])
            ActionChip(label: Text(t), onPressed: () => openWa('أريد الاستفسار عن: $t')),
        ]),
      ]);
}

// ───── الفنيون ─────
class ProPage extends StatelessWidget {
  const ProPage({super.key});
  @override
  Widget build(BuildContext context) => Pg('بوابة الفنيين', 'قطع غيار وسوفتوير بأسعار الجملة', [
        Panel(r: 28, pad: const EdgeInsets.all(22), grad: const LinearGradient(colors: [C.brand, C.deep]), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const T('عندك محل صيانة؟', z: 20, w: FontWeight.w800, c: Colors.white),
          gap(6),
          const T('سجّل كفنّي معتمد واحصل على أسعار الجملة وحساب آجل وأولوية في التوريد.', c: Colors.white70),
          gap(14),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: C.brand),
            onPressed: () => openWa('أنا فنّي صيانة وأريد التسجيل في بوابة الفنيين'),
            icon: const Icon(Icons.verified_user_rounded), label: const Text('اطلب حساب فنّي'),
          ),
        ])),
        gap(20),
        const T('أمثلة من قائمة الجملة', w: FontWeight.w700),
        gap(8),
        for (final p in Repo.parts)
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Panel(r: 18, onTap: () => openWa('طلب جملة: ${p.title}'), child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [T(p.title, w: FontWeight.w700), T(p.group, z: 12, c: C.dim)])),
            price(p.usd),
          ]))),
      ]);
}
