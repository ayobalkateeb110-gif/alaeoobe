import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/formatters.dart';
import '../models/product.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../services/whatsapp_service.dart';
import '../widgets/cart_action_button.dart';
import '../widgets/status_badge.dart';
import 'product_detail_screen.dart';

enum _DeliveryMode { all, remote, inCenter }

class SoftwareScreen extends StatefulWidget {
  const SoftwareScreen({super.key});

  @override
  State<SoftwareScreen> createState() => _SoftwareScreenState();
}

class _SoftwareScreenState extends State<SoftwareScreen> {
  final _searchCtrl = TextEditingController();
  _DeliveryMode _mode = _DeliveryMode.all;
  String? _selectedSubCategory;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final allSoftware = app.byCategory(ProductCategory.softwareServices);
    final subCategories = allSoftware.map((p) => p.brand).toSet().toList();
    final q = _searchCtrl.text.trim().toLowerCase();

    final filtered = allSoftware.where((p) {
      if (_selectedSubCategory != null && p.brand != _selectedSubCategory) {
        return false;
      }
      if (_mode == _DeliveryMode.remote && !p.description.contains('عن بُعد')) {
        return false;
      }
      if (_mode == _DeliveryMode.inCenter && !p.description.contains('بالمركز')) {
        return false;
      }
      if (q.isNotEmpty) {
        return '${p.name} ${p.brand} ${p.description}'.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('قسم السوفتوير والسيرفرات'),
        actions: const [CartActionButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          // بطاقة تعريفية عن خدمات السوفتوير (عن بُعد وبالمركز)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.memory_rounded, color: Colors.amberAccent, size: 24),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'خدمات السوفتوير عن بُعد أو بالمركز',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'فك FRP وتخطي الحسابات، آيكلود، إصلاح IMEI والشبكة، نقل البيانات والتعريب، وتفعيل أدوات الصيانة.',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.45),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                    ),
                    onPressed: () => WhatsAppService.openChat(
                      'مرحباً ${Cfg.centerName}، أحتاج خدمة سوفتوير (الموديل والمشكلة): ',
                    ),
                    icon: const Icon(Icons.chat_rounded, size: 18),
                    label: const Text('استشارة أو طلب خدمة سوفتوير عبر واتساب'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // بحث سريع
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'ابحث: FRP، آيكلود، IMEI، Mi Account، نقل بيانات...',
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
          const SizedBox(height: 10),

          // فلتر طريقة التنفيذ (الكل / عن بُعد / بالمركز)
          SegmentedButton<_DeliveryMode>(
            segments: const [
              ButtonSegment(value: _DeliveryMode.all, label: Text('الكل')),
              ButtonSegment(value: _DeliveryMode.remote, label: Text('عن بُعد')),
              ButtonSegment(value: _DeliveryMode.inCenter, label: Text('بالمركز')),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() => _mode = s.first),
          ),
          const SizedBox(height: 10),

          // فلاتر التصنيفات الفرعية
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: ChoiceChip(
                    label: const Text('جميع الخدمات'),
                    selected: _selectedSubCategory == null,
                    onSelected: (_) => setState(() => _selectedSubCategory = null),
                  ),
                ),
                ...subCategories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedSubCategory == cat,
                      onSelected: (sel) =>
                          setState(() => _selectedSubCategory = sel ? cat : null),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'لا توجد خدمات مطابقة للبحث الحالي',
                  style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w700),
                ),
              ),
            )
          else
            ...filtered.map((item) {
              final isRemote = item.description.contains('عن بُعد');
              final isCenter = item.description.contains('بالمركز');
              final cleanDesc = item.description
                  .replaceAll('[عن بُعد / بالمركز]', '')
                  .replaceAll('[بالمركز / عن بُعد]', '')
                  .replaceAll('[عن بُعد]', '')
                  .replaceAll('[بالمركز]', '')
                  .trim();

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF151E32) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(productId: item.id),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  Formatters.usd(item.priceUsd),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 14.5,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                if (item.priceUsd > 0)
                                  Text(
                                    Formatters.syp(item.priceUsd, app.exchangeRate),
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            StatusBadge(
                              label: item.brand,
                              color: const Color(0xFFEA580C),
                            ),
                            if (isRemote)
                              const StatusBadge(
                                label: 'عن بُعد',
                                color: Color(0xFF2563EB),
                                icon: Icons.wifi_rounded,
                              ),
                            if (isCenter)
                              const StatusBadge(
                                label: 'بالمركز',
                                color: Color(0xFF059669),
                                icon: Icons.storefront_rounded,
                              ),
                          ],
                        ),
                        if (cleanDesc.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            cleanDesc,
                            style: const TextStyle(fontSize: 12.5, color: Colors.grey, height: 1.4),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  context.read<CartProvider>().addItem(item);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('تمت إضافة "${item.name}" إلى السلة'),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add_shopping_cart_rounded, size: 17),
                                label: const Text('أضف للسلة'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF16A34A),
                              ),
                              onPressed: () =>
                                  WhatsAppService.inquireProduct(item, app.exchangeRate),
                              icon: const Icon(Icons.chat_rounded, size: 17),
                              label: const Text('اطلب'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
