import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/formatters.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final double? width;

  const ProductCard({
    super.key,
    required this.product,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final isFav = app.isFavorite(product.id);
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: width,
      child: Material(
        color: isDark ? const Color(0xFF151E32) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(productId: product.id),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF23304A)
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // صورة المنتج أو بطاقة الفئة الأنيقة
                Stack(
                  children: [
                    Container(
                      height: 112,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            product.category.color.withAlpha(isDark ? 55 : 24),
                            product.category.color.withAlpha(isDark ? 25 : 10),
                          ],
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                        ),
                      ),
                      child: product.imageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: product.imageUrl,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => _PlaceholderIcon(product),
                            )
                          : _PlaceholderIcon(product),
                    ),
                    if (product.tag != ProductTag.none)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: product.tag.color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            product.tag.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    if (!product.available)
                      Positioned.fill(
                        child: Container(
                          color: Colors.black.withAlpha(130),
                          alignment: Alignment.center,
                          child: const Text(
                            'غير متوفر حالياً',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: InkWell(
                        onTap: () => app.toggleFavorite(product.id),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: (isDark ? Colors.black : Colors.white).withAlpha(190),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 16,
                            color: isFav ? Colors.redAccent : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // تفاصيل النص والسعر
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.brand,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: product.category.color,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: _PriceColumn(
                                priceUsd: product.priceUsd,
                                exchangeRate: app.exchangeRate,
                                mode: app.currencyMode,
                              ),
                            ),
                            if (product.available)
                              InkWell(
                                onTap: () {
                                  context.read<CartProvider>().addItem(product);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('تمت إضافة "${product.name}" إلى السلة'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: scheme.primary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.add_shopping_cart_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderIcon extends StatelessWidget {
  final Product product;

  const _PlaceholderIcon(this.product);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            product.category.icon,
            size: 38,
            color: product.category.color,
          ),
          const SizedBox(height: 4),
          Text(
            product.brand,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: product.category.color.withAlpha(200),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  final double priceUsd;
  final double exchangeRate;
  final CurrencyDisplayMode mode;

  const _PriceColumn({
    required this.priceUsd,
    required this.exchangeRate,
    required this.mode,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    if (priceUsd <= 0) {
      return Text(
        'عند الطلب',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: primaryColor,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mode != CurrencyDisplayMode.sypOnly)
          Text(
            Formatters.usd(priceUsd),
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: primaryColor,
            ),
          ),
        if (mode != CurrencyDisplayMode.usdOnly)
          Text(
            Formatters.syp(priceUsd, exchangeRate),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: mode == CurrencyDisplayMode.sypOnly ? 13 : 10.5,
              fontWeight:
                  mode == CurrencyDisplayMode.sypOnly ? FontWeight.w800 : FontWeight.w600,
              color: mode == CurrencyDisplayMode.sypOnly ? primaryColor : Colors.grey,
            ),
          ),
      ],
    );
  }
}
