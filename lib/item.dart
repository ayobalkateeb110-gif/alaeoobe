import 'package:flutter/material.dart';
import 'account.dart';
import 'cloud.dart';
import 'data.dart';
import 'screens.dart';

/// صفحة تفاصيل المنتج: صورة، سعر، توفر، وصف، نسخ أخرى، وطلب مباشر
class ItemPage extends StatelessWidget {
  final Item x;
  const ItemPage(this.x, {super.key});

  bool get _admin => Cloud.user != null && Cfg.adminUid.isNotEmpty && Cloud.user!.uid == Cfg.adminUid;

  String get _model {
    final t = x.title.split(' ');
    final i = t.indexWhere((w) => w.contains('/'));
    return i <= 0 ? x.title : t.sublist(0, i).join(' ');
  }

  void _compare(BuildContext c) {
    final list = Store.devices.where((o) => o != x && !o.out).toList()..sort((a, b) => (a.usd - x.usd).abs().compareTo((b.usd - x.usd).abs()));
    showModalBottomSheet(
      context: c, backgroundColor: C.card, showDragHandle: true,
      builder: (ctx) => ListView(children: [
        for (final o in list.take(40))
          ListTile(
            title: Text('${o.group} ${o.title}'),
            trailing: T('\$${o.usd.toStringAsFixed(0)}', c: C.hot, w: FontWeight.w800),
            onTap: () { Navigator.pop(ctx); Navigator.push(c, MaterialPageRoute(builder: (_) => ComparePage(x, o))); },
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Store.rev,
        builder: (_, __) {
          final others = x.kind != 0 ? <Item>[] : Store.devices.where((o) => o.group == x.group && o != x && (o.title == _model || o.title.startsWith('$_model '))).take(8).toList();
          final d = (x.desc ?? '').trim();
          final msg = 'أريد الاستفسار/الطلب: ${x.group} ${x.title}${x.usd == 0 ? "" : " — السعر المعروض: \$${x.usd.toStringAsFixed(0)}"}';
          return Scaffold(
            appBar: AppBar(backgroundColor: C.bg, scrolledUnderElevation: 0, actions: [
              ListenableBuilder(listenable: Fav.i, builder: (_, __) => IconButton(icon: Icon(Fav.i.has(x) ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: C.hot), tooltip: 'المفضلة', onPressed: () => Fav.i.toggle(x))),
              if (_admin) IconButton(icon: const Icon(Icons.edit_rounded), tooltip: 'تعديل', onPressed: () => editItem(context, x)),
            ]),
            body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), children: [
              SizedBox(height: 230, child: Stack(children: [
                Positioned.fill(child: Hero(tag: 'img_${x.key}', child: Thumb(x, 84, fit: BoxFit.contain))),
                if (x.out) Positioned.fill(child: Container(decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(24)), alignment: Alignment.center, child: const T('غير متوفر حالياً', z: 20, w: FontWeight.w800, c: Colors.white))),
              ])),
              gap(16),
              T(x.group, c: C.dim),
              T(x.title, z: 26, w: FontWeight.w800),
              gap(10),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: x.usd == 0
                  ? const [T('السعر عند الطلب', z: 22, w: FontWeight.w800, c: C.hot)]
                  : [T('\$${x.usd.toStringAsFixed(x.usd % 1 == 0 ? 0 : 1)}', z: 32, w: FontWeight.w800, c: C.hot), const SizedBox(width: 10), T(Cfg.syp(x.usd), c: C.dim)]),
              gap(10),
              Align(alignment: AlignmentDirectional.centerStart, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(color: (x.out ? C.hot : C.ok).withOpacity(.12), borderRadius: BorderRadius.circular(20)),
                child: T(x.out ? 'غير متوفر حالياً' : 'متوفر', z: 12, w: FontWeight.w700, c: x.out ? C.hot : C.ok),
              )),
              gap(14),
              Panel(r: 18, child: SizedBox(width: double.infinity, child: T(d.isNotEmpty ? d : 'اطلب الآن وسنؤكد لك التوفر والتفاصيل على واتساب.', c: d.isNotEmpty ? null : C.dim))),
              if (others.isNotEmpty) ...[
                gap(18),
                const T('نسخ أخرى', w: FontWeight.w800),
                gap(8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final o in others) ActionChip(label: Text('${o.title} · \$${o.usd.toStringAsFixed(0)}'), onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ItemPage(o)))),
                ]),
              ],
              gap(22),
              Row(children: [
                Expanded(child: FilledButton.icon(
                  onPressed: x.out ? null : () { Cart.i.add(x); Cloud.toast('أُضيف للسلة: ${x.title}'); },
                  icon: const Icon(Icons.add_shopping_cart_rounded), label: const Text('أضف للسلة'))),
                const SizedBox(width: 10),
                Expanded(child: OutlinedButton.icon(onPressed: () => openWa(msg), icon: const Icon(Icons.chat_rounded), label: const Text('واتساب'))),
              ]),
              if (x.kind == 0) ...[
                gap(8),
                SizedBox(width: double.infinity, child: TextButton.icon(onPressed: () => _compare(context), icon: const Icon(Icons.compare_arrows_rounded), label: const Text('قارن مع جهاز آخر'))),
              ],
            ]),
          );
        },
      );
}

/// مقارنة جهازين: السعر والذاكرة والتوفر (الملفات لا تحوي مواصفات أخرى)
class ComparePage extends StatelessWidget {
  final Item a, b;
  const ComparePage(this.a, this.b, {super.key});
  String _mem(Item x) {
    final m = x.title.split(' ').where((w) => w.contains('/'));
    return m.isEmpty ? '—' : m.first;
  }

  @override
  Widget build(BuildContext context) {
    final diff = b.usd - a.usd;
    Widget col(Item x) => Expanded(child: Column(children: [SizedBox(height: 110, width: double.infinity, child: Thumb(x, 40)), gap(8), T('${x.group}\n${x.title}', z: 13, w: FontWeight.w800)]));
    Widget row(String k, String v1, String v2) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(children: [
            T(k, z: 12, c: C.dim),
            gap(4),
            Row(children: [Expanded(child: Center(child: T(v1, w: FontWeight.w800))), Expanded(child: Center(child: T(v2, w: FontWeight.w800)))]),
          ]),
        );
    String usd(Item x) => x.usd == 0 ? 'عند الطلب' : '\$${x.usd.toStringAsFixed(0)}';
    return Scaffold(
      appBar: AppBar(backgroundColor: C.bg, scrolledUnderElevation: 0, title: const Text('مقارنة')),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [col(a), const SizedBox(width: 12), col(b)]),
        gap(14),
        Panel(r: 20, child: Column(children: [
          row('السعر', usd(a), usd(b)),
          row('بالليرة', a.usd == 0 ? '—' : Cfg.syp(a.usd), b.usd == 0 ? '—' : Cfg.syp(b.usd)),
          row('الذاكرة (رام/تخزين)', _mem(a), _mem(b)),
          row('التوفر', a.out ? 'غير متوفر' : 'متوفر', b.out ? 'غير متوفر' : 'متوفر'),
        ])),
        gap(12),
        if (a.usd > 0 && b.usd > 0) T(diff == 0 ? 'السعران متساويان' : 'الأرخص: ${diff > 0 ? a.title : b.title} بفارق \$${diff.abs().toStringAsFixed(0)}', c: C.hot, w: FontWeight.w700),
      ]),
    );
  }
}
