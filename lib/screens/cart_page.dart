import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/config.dart';
import '../services/cart_service.dart';
import '../services/remote_service.dart';
import '../widgets/common_widgets.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    final ok = await CartService.instance.send(_noteCtrl.text);
    if (!mounted) return;
    if (ok) {
      _noteCtrl.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر فتح واتساب. تأكد من تثبيته ثم حاول مجدداً.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([
          CartService.instance,
          RemoteService.instance,
        ]),
        builder: (_, __) {
          final cart = CartService.instance;
          final rate = RemoteService.instance.rate;

          return PageScaffold(
            title: 'السلة',
            subtitle: cart.count == 0
                ? 'سلتك فارغة. أضف أجهزة أو شاشات أو خدمات.'
                : '${cart.count} عناصر',
            children: [
              for (final entry in cart.lines.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Panel(
                    radius: 16,
                    padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                    child: Row(children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(entry.key.title, weight: FontWeight.w700),
                            AppText(
                              '${entry.key.group} · \$${fmtUsd(entry.key.usd * entry.value)}',
                              size: 12,
                              color: AppColors.dim,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => cart.dec(entry.key),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      AppText('${entry.value}', weight: FontWeight.w800),
                      IconButton(
                        onPressed: () => cart.add(entry.key),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ]),
                  ),
                ),
              if (cart.count > 0) ...[
                gap(8),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 2,
                  decoration: appInputDecoration(
                    'ملاحظات: رقم اللاعب (ID)، منطقتك، أو أي تفصيل',
                  ),
                ),
                gap(14),
                Panel(
                  radius: 28,
                  padding: const EdgeInsets.all(22),
                  gradient: const LinearGradient(
                    colors: [AppColors.brand, AppColors.deep],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: Column(children: [
                      const AppText('الإجمالي التقريبي', color: Colors.white70),
                      AppText(
                        '\$${fmtUsd(cart.total)}',
                        size: 34,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      AppText(
                        formatSyp(cart.total, rate),
                        color: Colors.white70,
                      ),
                    ]),
                  ),
                ),
                gap(6),
                const AppText(
                  'السعر النهائي يُؤكَّد على واتساب قبل الدفع.',
                  size: 12,
                  color: AppColors.hot,
                ),
                gap(12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submitOrder,
                    icon: const Icon(Icons.chat_rounded),
                    label: const Text('أرسل الطلب عبر واتساب'),
                  ),
                ),
              ],
              gap(20),
              Panel(
                radius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText(
                      'الدفع عبر شام كاش',
                      weight: FontWeight.w800,
                      size: 16,
                    ),
                    gap(4),
                    const AppText(
                      'بعد تأكيد الطلب حوّل المبلغ إلى هذا الحساب وأرسل صورة الإشعار.',
                      size: 12,
                      color: AppColors.dim,
                    ),
                    Row(children: [
                      const Expanded(
                        child: SelectableText(
                          AppConfig.shamCash,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.brand,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy_rounded),
                        onPressed: () {
                          Clipboard.setData(
                            const ClipboardData(text: AppConfig.shamCash),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم نسخ رقم الحساب')),
                          );
                        },
                      ),
                    ]),
                  ],
                ),
              ),
              if (cart.history.isNotEmpty) ...[
                gap(20),
                const AppText(
                  'طلباتي السابقة',
                  weight: FontWeight.w800,
                  size: 16,
                ),
                gap(8),
                for (final raw in cart.history.take(10)) _buildHistoryRow(raw),
              ],
            ],
          );
        },
      );

  Widget _buildHistoryRow(String raw) {
    final parts = raw.split('|');
    if (parts.length < 3) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: AppText(
        '${parts[0]} · \$${parts[1]} · ${parts[2]} عناصر',
        color: AppColors.dim,
      ),
    );
  }
}
