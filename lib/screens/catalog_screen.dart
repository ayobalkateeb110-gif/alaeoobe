import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../widgets/cart_action_button.dart';
import '../widgets/product_card.dart';

enum _SortOption { defaultOrder, priceLowHigh, priceHighLow }

class CatalogScreen extends StatefulWidget {
  final ProductCategory? initialCategory;

  const CatalogScreen({super.key, this.initialCategory});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const List<ProductCategory> _storeCategories = [
    ProductCategory.phones,
    ProductCategory.accessories,
    ProductCategory.digitalServices,
  ];

  final TextEditingController _searchCtrl = TextEditingController();
  ProductCategory? _selectedCategory;
  String? _selectedBrand;
  bool _onlyAvailable = false;
  _SortOption _sort = _SortOption.defaultOrder;

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null &&
        _storeCategories.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final query = _searchCtrl.text.trim().toLowerCase();

    final storeProducts = app.products
        .where((p) => _storeCategories.contains(p.category))
        .toList();

    final categoryProducts = _selectedCategory == null
        ? storeProducts
        : storeProducts.where((p) => p.category == _selectedCategory).toList();

    final brands = categoryProducts.map((p) => p.brand).toSet().toList()..sort();
    if (_selectedBrand != null && !brands.contains(_selectedBrand)) {
      _selectedBrand = null;
    }

    var filtered = categoryProducts.where((p) {
      if (_onlyAvailable && !p.available) return false;
      if (_selectedBrand != null && p.brand != _selectedBrand) return false;
      if (query.isNotEmpty) {
        final hay =
            '${p.name} ${p.brand} ${p.description} ${p.category.label}'.toLowerCase();
        return hay.contains(query);
      }
      return true;
    }).toList();

    if (_sort == _SortOption.priceLowHigh) {
      filtered.sort((a, b) {
        final pa = a.priceUsd <= 0 ? 999999 : a.priceUsd;
        final pb = b.priceUsd <= 0 ? 999999 : b.priceUsd;
        return pa.compareTo(pb);
      });
    } else if (_sort == _SortOption.priceHighLow) {
      filtered.sort((a, b) => b.priceUsd.compareTo(a.priceUsd));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedCategory?.label ?? 'الخدمات والمنتجات'),
        actions: [
          const CartActionButton(),
          PopupMenuButton<_SortOption>(
            tooltip: 'ترتيب النتائج',
            icon: const Icon(Icons.sort_rounded),
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: _SortOption.defaultOrder,
                child: Text('الترتيب الافتراضي'),
              ),
              PopupMenuItem(
                value: _SortOption.priceLowHigh,
                child: Text('السعر: من الأقل للأعلى'),
              ),
              PopupMenuItem(
                value: _SortOption.priceHighLow,
                child: Text('السعر: من الأعلى للأقل'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'ابحث عن هاتف، شاحن، سماعة، شدات ببجي، اشتراكات...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
            ),
          ),

          // شريط أقسام الخدمات (الأجهزة، الإكسسوارات، الشحن والتفعيلات الرقمية)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChip(
                    label: const Text('الكل'),
                    selected: _selectedCategory == null,
                    onSelected: (_) => setState(() {
                      _selectedCategory = null;
                      _selectedBrand = null;
                    }),
                  ),
                ),
                ..._storeCategories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: ChoiceChip(
                      avatar: Icon(cat.icon, size: 16, color: cat.color),
                      label: Text(
                        cat == ProductCategory.digitalServices
                            ? 'الشحن والتفعيلات الرقمية'
                            : cat.label,
                      ),
                      selected: _selectedCategory == cat,
                      onSelected: (_) => setState(() {
                        _selectedCategory = cat;
                        _selectedBrand = null;
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),

          if (brands.length > 1)
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: FilterChip(
                      label: const Text('المتوفر فقط'),
                      selected: _onlyAvailable,
                      onSelected: (v) => setState(() => _onlyAvailable = v),
                    ),
                  ),
                  ...brands.map((brand) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChip(
                        label: Text(brand),
                        selected: _selectedBrand == brand,
                        onSelected: (selected) => setState(
                          () => _selectedBrand = selected ? brand : null,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Text(
                  'عدد النتائج: ${filtered.length}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded, size: 54, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          'لا توجد نتائج مطابقة لبحثك',
                          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.69,
                    ),
                    itemBuilder: (_, index) => ProductCard(product: filtered[index]),
                  ),
          ),
        ],
      ),
    );
  }
}
