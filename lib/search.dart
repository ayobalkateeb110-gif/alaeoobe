import 'package:flutter/material.dart';
import 'data.dart';
import 'screens.dart';

/// بحث شامل في الأجهزة والشاشات والخدمات معًا
class AppSearch extends SearchDelegate<void> {
  AppSearch() : super(searchFieldLabel: 'ابحث في كل شيء');

  @override
  List<Widget> buildActions(BuildContext c) => [if (query.isNotEmpty) IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => query = '')];
  @override
  Widget buildLeading(BuildContext c) => IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => close(c, null));
  @override
  Widget buildResults(BuildContext c) => _list(c);
  @override
  Widget buildSuggestions(BuildContext c) => _list(c);

  Widget _list(BuildContext c) {
    final q = query.trim().toLowerCase();
    if (q.length < 2) return const Center(child: T('اكتب حرفين على الأقل: جهاز أو شاشة أو خدمة', c: C.dim));
    final all = [...Store.devices, ...Store.screens, ...Store.services];
    final r = all.where((x) => '${x.group} ${x.title}'.toLowerCase().contains(q)).take(60).toList();
    if (r.isEmpty) return const Center(child: T('لا نتائج. راسلنا على واتساب وسنوفّره لك', c: C.dim));
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: r.length,
      itemBuilder: (_, i) {
        final x = r[i];
        return ListTile(
          title: Text(x.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(x.group),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            price(x.usd),
            IconButton(
              icon: const Icon(Icons.add_shopping_cart_rounded),
              onPressed: () {
                Cart.i.add(x);
                ScaffoldMessenger.of(c).showSnackBar(SnackBar(duration: const Duration(seconds: 1), content: Text('أُضيف للسلة: ${x.title}')));
              },
            ),
          ]),
        );
      },
    );
  }
}
