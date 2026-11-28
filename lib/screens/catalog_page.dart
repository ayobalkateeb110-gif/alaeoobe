import 'package:flutter/material.dart';
import '../core/config.dart';
import '../models/item.dart';
import '../services/cart_service.dart';
import '../widgets/common_widgets.dart';

class CatalogPage extends StatefulWidget {
  final String title;
  final String hint;
  final List<Item> items;

  const CatalogPage({
    super.key,
    required this.title,
    required this.hint,
    required this.items,
  });

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _searchCtrl = TextEditingController();
  late List<String> _groups;
  String _query = '';
  String _selectedGroup = 'الكل';

  @override
  void initState() {
    super.initState();
    _groups = _extractGroups(widget.items);
  }

  @override
  void didUpdateWidget(covariant CatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _groups = _extractGroups(widget.items);
    }
  }

  List<String> _extractGroups(List<Item> items) => [
        'الكل',
        ...{for (final item in items) if (item.group.isNotEmpty) item.group},
      ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.items.where((item) {
      final matchesGroup =
          _selectedGroup == 'الكل' || item.group == _selectedGroup;
      final matchesQuery = _query.isEmpty ||
          '${item.group} ${item.title}'.toLowerCase().contains(_query);
      return matchesGroup && matchesQuery;
    }).toList();

    return SafeArea(
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(widget.title, size: 26, weight: FontWeight.w800),
              gap(),
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                decoration: appInputDecoration(
                  widget.hint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
              gap(10),
              SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _groups.length,
                  itemBuilder: (_, i) {
                    final group = _groups[i];
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(group),
                        selected: group == _selectedGroup,
                        onSelected: (_) =>
                            setState(() => _selectedGroup = group),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: AppText(
                    'لا نتائج. جرّب كلمة أخرى أو راسلنا على واتساب',
                    color: AppColors.dim,
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final item = filtered[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Panel(
                        radius: 16,
                        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                        child: Row(children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppText(item.title, weight: FontWeight.w700),
                                AppText(
                                  item.group,
                                  size: 12,
                                  color: AppColors.dim,
                                ),
                              ],
                            ),
                          ),
                          PriceTag(usd: item.usd),
                          IconButton.filled(
                            icon: const Icon(
                              Icons.add_shopping_cart_rounded,
                              size: 20,
                            ),
                            onPressed: () {
                              CartService.instance.add(item);
                              final messenger = ScaffoldMessenger.of(context);
                              messenger.hideCurrentSnackBar();
                              messenger.showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 1),
                                  content: Text('أُضيف للسلة: ${item.title}'),
                                ),
                              );
                            },
                          ),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
