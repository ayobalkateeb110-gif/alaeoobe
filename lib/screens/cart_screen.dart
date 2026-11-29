import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/formatters.dart';
import '../providers/app_state.dart';
import '../providers/cart_provider.dart';
import '../services/whatsapp_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitCloudOrder(AppState app, CartProvider cart) async {
    if (app.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يرجى تسجيل الدخول من تبويب "حسابي" أولاً، أو استخدم الطلب السريع عبر واتساب.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final orderId = await app.firestore.createOrder(
        uid: app.user!.uid,
        customerName: _nameCtrl.text.trim().isNotEmpty
            ? _nameCtrl.text.trim()
            : (app.user!.displayName ?? app.user!.email ?? 'زبون'),
        customerPhone: _phoneCtrl.text.trim(),
        notes: _noteCtrl.text.trim(),
        items: cart.items,
        totalUsd: cart.totalUsd,
        exchangeRate: app.exchangeRate,
      );
      await app.notifications.syncTokenForUser(app.user!.uid);
      cart.clear();
      _noteCtrl.clear();
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('تم إرسال طلبك بنجاح ✅'),
          content: Text(
            'رقم الطلب: ${orderId.substring(0, 6).toUpperCase()}\nيمكنك متابعة حالة طلبك مباشرة من تبويب "حسابي".',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('حسناً'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذّر إرسال الطلب: $e')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('سلة المشتريات')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shopping_bag_outlined, size: 72, color: Colors.grey),
                SizedBox(height: 14),
                Text(
                  'السلة فارغة حالياً',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 6),
                Text(
                  'تصفّح الأجهزة والإكسسوارات والخدمات الرقمية وأضف ما تحتاجه هنا.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('سلة المشتريات (${cart.totalCount})'),
        actions: [
          TextButton.icon(
            onPressed: cart.clear,
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text('إفراغ'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...List.generate(cart.items.length, (i) {
            final item = cart.items[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151E32) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.product.name,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.product.priceUsd > 0
                              ? '${Formatters.usd(item.subtotalUsd)} • ${Formatters.syp(item.subtotalUsd, app.exchangeRate)}'
                              : 'السعر عند الطلب',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        if (item.note.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'ملاحظة: ${item.note}',
                            style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => cart.updateQuantity(i, -1),
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      Text(
                        '${item.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      IconButton(
                        onPressed: () => cart.updateQuantity(i, 1),
                        icon: const Icon(Icons.add_circle_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'الاسم (اختياري)',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'رقم الهاتف للتواصل',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'ملاحظات عامة على الطلب',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 18),

          // ملخص الإجمالي
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withAlpha(isDark ? 36 : 16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'الإجمالي التقديري',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.usd(cart.totalUsd),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    if (cart.totalUsd > 0)
                      Text(
                        Formatters.syp(cart.totalUsd, app.exchangeRate),
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // زر الطلب عبر واتساب (يعمل للجميع فوراً)
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
            onPressed: () {
              WhatsAppService.sendCartOrder(
                items: cart.items,
                totalUsd: cart.totalUsd,
                exchangeRate: app.exchangeRate,
                customerName: _nameCtrl.text,
                generalNote: _noteCtrl.text,
              );
            },
            icon: const Icon(Icons.chat_rounded),
            label: const Text('إرسال الطلب عبر واتساب (فوري)'),
          ),
          const SizedBox(height: 10),

          // زر تأكيد الطلب عبر الحساب السحابي
          if (app.isFirebaseReady)
            OutlinedButton.icon(
              onPressed: _submitting ? null : () => _submitCloudOrder(app, cart),
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_done_rounded),
              label: Text(
                app.user != null
                    ? 'تأكيد الطلب عبر حسابي (مع تتبّع الحالة)'
                    : 'سجّل الدخول لتأكيد الطلب مع تتبّع مباشر',
              ),
            ),
        ],
      ),
    );
  }
}
