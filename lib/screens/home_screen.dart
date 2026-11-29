import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/formatters.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../services/whatsapp_service.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_carousel.dart';
import '../widgets/status_badge.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<ProductCategory> onOpenCategory;
  final VoidCallback onOpenAllCatalog;
  final VoidCallback onOpenRepairs;

  const HomeScreen({
    super.key,
    required this.onOpenCategory,
    required this.onOpenAllCatalog,
    required this.onOpenRepairs,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (app.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final deals = app.deals;
    final newArrivals = app.newArrivals;
    final popular = app.popularItems;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1D4ED8), Color(0xFF0F172A)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.phone_iphone_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Cfg.centerName,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'جودة • ثقة • سرعة في التنفيذ',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'بحث سريع',
            onPressed: onOpenAllCatalog,
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => WhatsAppService.openChat('مرحباً ${Cfg.centerName}، لدي استفسار.'),
        backgroundColor: const Color(0xFF16A34A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.chat_rounded),
        label: const Text('واتساب المركز', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 92),
        children: [
          // شريط سعر الصرف وتبديل العملة
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151E32) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.currency_exchange_rounded, color: scheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'سعر الصرف: 1\$ = ${Formatters.rate(app.exchangeRate)}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                  ActionChip(
                    label: Text(
                      _currencyLabel(app.currencyMode),
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                    onPressed: () {
                      final next = CurrencyDisplayMode.values[
                          (app.currencyMode.index + 1) % CurrencyDisplayMode.values.length];
                      app.setCurrencyMode(next);
                    },
                  ),
                ],
              ),
            ),
          ),

          // تنبيه عام من المالك إن وجد
          if (app.config.announcement.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withAlpha(32),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.withAlpha(110)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.campaign_rounded, color: Color(0xFFD97706)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        app.config.announcement,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // شريط العروض المتحرك
          const SizedBox(height: 4),
          PromoCarousel(promos: app.config.promos),
          const SizedBox(height: 16),

          // شبكة الأقسام الستة
          SectionHeader(
            title: 'أقسام المركز',
            actionLabel: 'الكل',
            onAction: onOpenAllCatalog,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: ProductCategory.values.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.02,
              ),
              itemBuilder: (context, index) {
                final cat = ProductCategory.values[index];
                final count = app.byCategory(cat).length;
                return Material(
                  color: isDark ? const Color(0xFF151E32) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onOpenCategory(cat),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF23304A)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cat.color.withAlpha(isDark ? 50 : 25),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(cat.icon, color: cat.color, size: 24),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            cat.shortLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            '$count صنف',
                            style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // بطاقة تتبع الصيانة السريعة
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Material(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: onOpenRepairs,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.amber.withAlpha(40),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.track_changes_rounded,
                          color: Colors.amber,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تتبّع جهازك في قسم الصيانة',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'أدخل كود الصيانة لمعرفة المرحلة والتكلفة وتفعيل الإشعارات',
                              style: TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // قسم عروض اليوم
          if (deals.isNotEmpty) ...[
            const SizedBox(height: 10),
            SectionHeader(
              title: 'عروض اليوم',
              actionLabel: 'عرض الكل',
              onAction: onOpenAllCatalog,
            ),
            _HorizontalProductStrip(products: deals),
          ],

          // قسم وصل حديثاً
          if (newArrivals.isNotEmpty) ...[
            const SizedBox(height: 14),
            SectionHeader(
              title: 'وصل حديثاً',
              actionLabel: 'عرض الكل',
              onAction: onOpenAllCatalog,
            ),
            _HorizontalProductStrip(products: newArrivals),
          ],

          // قسم الأكثر طلباً
          if (popular.isNotEmpty) ...[
            const SizedBox(height: 14),
            SectionHeader(
              title: 'الأكثر طلباً في المركز',
              actionLabel: 'عرض الكل',
              onAction: onOpenAllCatalog,
            ),
            _HorizontalProductStrip(products: popular),
          ],
        ],
      ),
    );
  }

  String _currencyLabel(CurrencyDisplayMode mode) {
    switch (mode) {
      case CurrencyDisplayMode.both:
        return '\$ + ل.س';
      case CurrencyDisplayMode.usdOnly:
        return 'دولار \$';
      case CurrencyDisplayMode.sypOnly:
        return 'ليرة ل.س';
    }
  }
}

class _HorizontalProductStrip extends StatelessWidget {
  final List<Product> products;

  const _HorizontalProductStrip({required this.products});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 248,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        itemCount: products.length > 12 ? 12 : products.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) => ProductCard(
          product: products[index],
          width: 170,
        ),
      ),
    );
  }
}
