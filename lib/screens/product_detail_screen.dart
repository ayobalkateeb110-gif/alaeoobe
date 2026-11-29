import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/formatters.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../services/whatsapp_service.dart';
import '../widgets/status_badge.dart';
import 'admin/product_editor_sheet.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final TextEditingController _noteCtrl = TextEditingController();
  int _qty = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.productId.isNotEmpty) {
        context.read<AppState>().recordViewed(widget.productId);
      }
    });
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final product = app.products.firstWhere(
      (p) => p.id == widget.productId,
      orElse: () => const Product(
        id: '',
        category: ProductCategory.phones,
        brand: '',
        name: 'المنتج غير موجود',
        priceUsd: 0,
      ),
    );

    if (product.id.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل المنتج')),
        body: const Center(child: Text('لم يتم العثور على هذا المنتج')),
      );
    }

    final isFav = app.isFavorite(product.id);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final needsIdentifier = product.category == ProductCategory.digitalServices ||
        product.category == ProductCategory.softwareServices;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.brand),
        actions: [
          IconButton(
            tooltip: 'المفضلة',
            onPressed: () => app.toggleFavorite(product.id),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? Colors.redAccent : null,
            ),
          ),
          if (app.isAdmin)
            IconButton(
              tooltip: 'تعديل المنتج (المالك)',
              icon: const Icon(Icons.edit_rounded),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ProductEditorSheet(existing: product),
                );
              },
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: product.available
                      ? () {
                          context.read<CartProvider>().addItem(
                                product,
                                quantity: _qty,
                                note: _noteCtrl.text.trim(),
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تمت الإضافة إلى السلة بنجاح')),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: const Text('أضف إلى السلة'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () => WhatsAppService.inquireProduct(product, app.exchangeRate),
                icon: const Icon(Icons.chat_rounded, color: Color(0xFF16A34A)),
                label: const Text('واتساب'),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  product.category.color.withAlpha(isDark ? 65 : 28),
                  product.category.color.withAlpha(isDark ? 25 : 10),
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            clipBehavior: Clip.antiAlias,
            child: product.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => _BigIcon(product),
                  )
                : _BigIcon(product),
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusBadge(
                label: product.category.label,
                color: product.category.color,
                icon: product.category.icon,
              ),
              StatusBadge(
                label: product.available ? 'متوفر حالياً' : 'غير متوفر',
                color: product.available ? const Color(0xFF059669) : Colors.redAccent,
                icon: product.available ? Icons.check_circle_rounded : Icons.cancel_rounded,
              ),
              if (product.tag != ProductTag.none)
                StatusBadge(
                  label: product.tag.label,
                  color: product.tag.color,
                  icon: Icons.local_offer_rounded,
                ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            product.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primary.withAlpha(isDark ? 36 : 16),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: scheme.primary.withAlpha(65)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'السعر التقريبي',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        Formatters.usd(product.priceUsd),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: scheme.primary,
                        ),
                      ),
                      if (product.priceUsd > 0)
                        Text(
                          'ما يعادل ${Formatters.syp(product.priceUsd, app.exchangeRate)}',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton.filledTonal(
                      onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '$_qty',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () => setState(() => _qty++),
                      icon: const Icon(Icons.add_rounded, size: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          if (product.description.isNotEmpty) ...[
            Text(
              'المواصفات والتفاصيل',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              product.description,
              style: const TextStyle(fontSize: 14.5, height: 1.6),
            ),
            const SizedBox(height: 18),
          ],

          Text(
            needsIdentifier
                ? 'بيانات التنفيذ (Player ID / IMEI / السيريال)'
                : 'ملاحظات إضافية (اللون المطلوب أو تفاصيل أخرى)',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: needsIdentifier
                  ? 'مثال: Player ID: 5123456789 أو IMEI الجهاز (*#06#)...'
                  : 'مثال: اللون الأسود، مع لاصق حماية...',
            ),
          ),
        ],
      ),
    );
  }
}

class _BigIcon extends StatelessWidget {
  final Product product;

  const _BigIcon(this.product);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(product.category.icon, size: 74, color: product.category.color),
          const SizedBox(height: 8),
          Text(
            product.brand,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: product.category.color,
            ),
          ),
        ],
      ),
    );
  }
}
