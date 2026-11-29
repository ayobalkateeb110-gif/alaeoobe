import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/formatters.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../services/whatsapp_service.dart';
import '../widgets/cart_action_button.dart';
import '../widgets/promo_carousel.dart';
import '../widgets/status_badge.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<ProductCategory> onOpenServiceCategory;
  final VoidCallback onOpenAllServices;
  final VoidCallback onOpenSoftware;
  final VoidCallback onOpenRepairs;
  final VoidCallback onOpenAccount;

  const HomeScreen({
    super.key,
    required this.onOpenServiceCategory,
    required this.onOpenAllServices,
    required this.onOpenSoftware,
    required this.onOpenRepairs,
    required this.onOpenAccount,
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

    final phonesCount = app.byCategory(ProductCategory.phones).length;
    final accCount = app.byCategory(ProductCategory.accessories).length;
    final digitalCount = app.byCategory(ProductCategory.digitalServices).length;
    final softwareCount = app.byCategory(ProductCategory.softwareServices).length;
    final maintenanceCount = app.byCategory(ProductCategory.screens).length +
        app.byCategory(ProductCategory.hardwareRepair).length;

    final sections = [
      _HomeSectionTile(
        title: 'الأجهزة الذكية',
        subtitle: 'سامسونج، آيفون، شاومي، بوكو وهونر بأحدث أسعار السوق',
        badge: '$phonesCount جهاز',
        icon: Icons.smartphone_rounded,
        color: const Color(0xFF2563EB),
        onTap: () => onOpenServiceCategory(ProductCategory.phones),
      ),
      _HomeSectionTile(
        title: 'الإكسسوارات',
        subtitle: 'شواحن أصلية، باور بانك، سماعات وكفرات حماية',
        badge: '$accCount منتج',
        icon: Icons.headphones_rounded,
        color: const Color(0xFF0891B2),
        onTap: () => onOpenServiceCategory(ProductCategory.accessories),
      ),
      _HomeSectionTile(
        title: 'الشحن والبطاقات',
        subtitle: 'ببجي، فري فاير، جواكر، تيليغرام، نتفلكس وشاهد',
        badge: '$digitalCount خدمة',
        icon: Icons.sports_esports_rounded,
        color: const Color(0xFF7C3AED),
        onTap: () => onOpenServiceCategory(ProductCategory.digitalServices),
      ),
      _HomeSectionTile(
        title: 'السوفتوير والسيرفرات',
        subtitle: 'FRP، آيكلود، إصلاح IMEI، نقل بيانات عن بُعد وبالمركز',
        badge: '$softwareCount خدمة',
        icon: Icons.memory_rounded,
        color: const Color(0xFFEA580C),
        onTap: onOpenSoftware,
      ),
      _HomeSectionTile(
        title: 'الصيانة والشاشات',
        subtitle: 'شاشات، قطع غيار، هاردوير وتتبع مباشر لجهازك',
        badge: '$maintenanceCount خدمة',
        icon: Icons.build_circle_rounded,
        color: const Color(0xFF059669),
        onTap: onOpenRepairs,
      ),
      _HomeSectionTile(
        title: 'تواصل فوري',
        subtitle: 'استشارة مجانية أو طلب مباشر عبر واتساب المركز',
        badge: Cfg.displayPhone,
        icon: Icons.support_agent_rounded,
        color: const Color(0xFF16A34A),
        onTap: () =>
            WhatsAppService.openChat('مرحباً ${Cfg.centerName}، لدي استفسار.'),
      ),
    ];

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
              child: const Icon(Icons.phone_iphone_rounded,
                  color: Colors.white, size: 20),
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
          const CartActionButton(),
          IconButton(
            tooltip: 'حسابي',
            onPressed: onOpenAccount,
            icon: const Icon(Icons.person_outline_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            WhatsAppService.openChat('مرحباً ${Cfg.centerName}، لدي استفسار.'),
        backgroundColor: const Color(0xFF16A34A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.chat_rounded),
        label: const Text('واتساب المركز',
            style: TextStyle(fontWeight: FontWeight.w700)),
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
                  color: isDark
                      ? const Color(0xFF23304A)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.currency_exchange_rounded,
                      color: scheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'سعر الصرف: 1\$ = ${Formatters.rate(app.exchangeRate)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                  ActionChip(
                    label: Text(
                      _currencyLabel(app.currencyMode),
                      style: const TextStyle(
                          fontSize: 11.5, fontWeight: FontWeight.w700),
                    ),
                    onPressed: () {
                      final next = CurrencyDisplayMode.values[
                          (app.currencyMode.index + 1) %
                              CurrencyDisplayMode.values.length];
                      app.setCurrencyMode(next);
                    },
                  ),
                ],
              ),
            ),
          ),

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
                    const Icon(Icons.campaign_rounded,
                        color: Color(0xFFD97706)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        app.config.announcement,
                        style: const TextStyle(
                            fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 4),
          PromoCarousel(promos: app.config.promos),
          const SizedBox(height: 16),

          // شبكة أقسام المركز المعاد تصميمها لتملأ الصفحة بأناقة ووضوح
          SectionHeader(
            title: 'أقسام مركز الأيوبي',
            actionLabel: 'تصفّح الخدمات',
            onAction: onOpenAllServices,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sections.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.06,
              ),
              itemBuilder: (context, index) {
                final sec = sections[index];
                return Material(
                  color: isDark ? const Color(0xFF151E32) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: sec.onTap,
                    child: Container(
                      padding: const EdgeInsets.all(14),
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: sec.color.withAlpha(isDark ? 55 : 26),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(sec.icon, color: sec.color, size: 24),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: sec.color.withAlpha(isDark ? 45 : 20),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  sec.badge,
                                  style: TextStyle(
                                    color: sec.color,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            sec.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sec.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.grey,
                              height: 1.35,
                            ),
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
                              style:
                                  TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // شريط مزايا المركز ومعلومات التواصل السريع
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151E32) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF23304A)
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: const [
                  _TrustChip(
                      icon: Icons.verified_rounded,
                      label: 'ضمان موثوق',
                      color: Color(0xFF2563EB)),
                  _TrustChip(
                      icon: Icons.bolt_rounded,
                      label: 'تنفيذ فوري',
                      color: Color(0xFFD97706)),
                  _TrustChip(
                      icon: Icons.engineering_rounded,
                      label: 'خبرة فنية',
                      color: Color(0xFF059669)),
                ],
              ),
            ),
          ),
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

class _HomeSectionTile {
  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _HomeSectionTile({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class _TrustChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _TrustChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
