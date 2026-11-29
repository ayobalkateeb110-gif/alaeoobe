import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/formatters.dart';
import '../models/order_model.dart';
import '../providers/app_state.dart';
import '../services/whatsapp_service.dart';
import '../widgets/cart_action_button.dart';
import '../widgets/product_card.dart';
import '../widgets/status_badge.dart';
import 'admin/admin_dashboard_screen.dart';
import 'faq_screen.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _isRegister = false;
  bool _busy = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAuth(AppState app) async {
    if (_emailCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال البريد الإلكتروني وكلمة المرور')),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      if (_isRegister) {
        await app.auth.register(
          name: _nameCtrl.text.trim().isEmpty
              ? 'عميل مركز الأيوبي'
              : _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passCtrl.text,
        );
      } else {
        await app.auth.signIn(_emailCtrl.text.trim(), _passCtrl.text);
      }
      _passCtrl.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.user;
    final favs = app.favoriteProducts;
    final recents = app.recentlyViewedProducts;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابي والإعدادات'),
        actions: const [CartActionButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151E32) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
              ),
            ),
            child: user != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            child: const Icon(Icons.person_rounded, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.displayName?.isNotEmpty == true
                                      ? user.displayName!
                                      : 'عميل مركز الأيوبي',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  user.email ?? '',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'تسجيل الخروج',
                            onPressed: app.auth.signOut,
                            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                          ),
                        ],
                      ),
                      if (app.isAdmin) ...[
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFD97706),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const AdminDashboardScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.admin_panel_settings_rounded),
                            label: const Text('فتح لوحة المالك (إدارة المركز)'),
                          ),
                        ),
                      ],
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isRegister ? 'إنشاء حساب جديد' : 'تسجيل الدخول',
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        app.isFirebaseReady
                            ? 'سجّل الدخول لمتابعة طلباتك واستلام التنبيهات الفورية.'
                            : 'يعمل التطبيق حالياً بوضع الضيف (الطلب عبر واتساب).',
                        style: const TextStyle(color: Colors.grey, fontSize: 12.5),
                      ),
                      const SizedBox(height: 12),
                      if (_isRegister) ...[
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'الاسم الكامل',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      TextField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'البريد الإلكتروني',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _passCtrl,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: Icon(Icons.lock_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _busy ? null : () => _submitAuth(app),
                          child: _busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(_isRegister ? 'إنشاء الحساب' : 'دخول'),
                        ),
                      ),
                      Center(
                        child: TextButton(
                          onPressed: () => setState(() => _isRegister = !_isRegister),
                          child: Text(
                            _isRegister
                                ? 'لديك حساب بالفعل؟ سجّل الدخول'
                                : 'لا تملك حساباً؟ أنشئ حساباً جديداً',
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          // زر الأسئلة الشائعة (FAQ)
          const SizedBox(height: 14),
          Material(
            color: isDark ? const Color(0xFF151E32) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
                ),
              ),
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(28),
                child: Icon(Icons.help_outline_rounded,
                    color: Theme.of(context).colorScheme.primary),
              ),
              title: const Text('الأسئلة الشائعة (FAQ)',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('الكفالة، الشاشات، الشحن، الـ IMEI وتتبع الصيانة',
                  style: TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FaqScreen()),
              ),
            ),
          ),

          // سجل التصفح السريع (شاهدت مؤخراً)
          if (recents.isNotEmpty) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'شاهدتَ مؤخراً (${recents.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: app.clearRecentlyViewed,
                  child: const Text('مسح السجل'),
                ),
              ],
            ),
            SizedBox(
              height: 245,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recents.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => ProductCard(product: recents[i], width: 165),
              ),
            ),
          ],

          if (user != null && app.isFirebaseReady) ...[
            const SizedBox(height: 18),
            const Text(
              'طلباتي',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<CustomerOrder>>(
              stream: app.firestore.watchUserOrders(user.uid),
              builder: (context, snap) {
                final orders = snap.data ?? const [];
                if (orders.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('لا توجد طلبات مسجلة حتى الآن.',
                        style: TextStyle(color: Colors.grey)),
                  );
                }
                return Column(
                  children: orders.map((order) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF151E32) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'طلب #${order.id.substring(0, 6).toUpperCase()}',
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                              StatusBadge(
                                label: order.statusLabel,
                                color: order.statusColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'التاريخ: ${Formatters.date(order.createdAt)} • ${order.items.length} صنف',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'الإجمالي: ${Formatters.usd(order.totalUsd)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],

          if (favs.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'المفضلة (${favs.length})',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 245,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: favs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => ProductCard(product: favs[i], width: 165),
              ),
            ),
          ],

          const SizedBox(height: 20),
          const Text(
            'تفضيلات العرض',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151E32) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('المظهر', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(value: ThemeMode.system, label: Text('تلقائي')),
                    ButtonSegment(value: ThemeMode.light, label: Text('فاتح')),
                    ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
                  ],
                  selected: {app.themeMode},
                  onSelectionChanged: (s) => app.setThemeMode(s.first),
                ),
                const SizedBox(height: 14),
                const Text('عرض الأسعار', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                SegmentedButton<CurrencyDisplayMode>(
                  segments: const [
                    ButtonSegment(value: CurrencyDisplayMode.both, label: Text('\$ + ل.س')),
                    ButtonSegment(value: CurrencyDisplayMode.usdOnly, label: Text('دولار')),
                    ButtonSegment(value: CurrencyDisplayMode.sypOnly, label: Text('ليرة')),
                  ],
                  selected: {app.currencyMode},
                  onSelectionChanged: (s) => app.setCurrencyMode(s.first),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF151E32) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        Cfg.centerName,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(
                      'v${Cfg.appVersion}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(Icons.phone_rounded, size: 18, color: Colors.grey),
                    SizedBox(width: 6),
                    Text(Cfg.callPhone,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: Colors.grey),
                    SizedBox(width: 6),
                    Expanded(child: Text(Cfg.address, style: TextStyle(fontSize: 13))),
                  ],
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 18, color: Colors.grey),
                    SizedBox(width: 6),
                    Expanded(child: Text(Cfg.workingHours, style: TextStyle(fontSize: 13))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: WhatsAppService.callCenter,
                        icon: const Icon(Icons.call_rounded, size: 18),
                        label: const Text('اتصال'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A)),
                        onPressed: () =>
                            WhatsAppService.openChat('مرحباً ${Cfg.centerName}'),
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text('واتساب'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
