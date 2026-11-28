import 'package:flutter/material.dart';
import '../core/config.dart';
import '../services/remote_service.dart';
import '../services/store_service.dart';
import '../widgets/common_widgets.dart';
import 'repair_page.dart';

class _HeroArt extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withAlpha(33);
    for (var i = 1; i <= 5; i++) {
      c.drawCircle(Offset(s.width * .17, s.height * .66), i * 46.0, ring);
    }
    c.save();
    c.translate(s.width * .17, s.height * .66);
    c.rotate(-.2);
    final outer = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 112, height: 214),
      const Radius.circular(28),
    );
    final screen = Rect.fromCenter(center: Offset.zero, width: 96, height: 198);
    c.drawRRect(outer, Paint()..color = const Color(0xFF0A1160));
    c.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = Colors.white70,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(screen, const Radius.circular(21)),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF7C8BFF), AppColors.hot],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ).createShader(screen),
    );
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, -88), width: 34, height: 9),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF0A1160),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_) => false;
}

class HomePage extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const HomePage({super.key, required this.onNavigate});

  Widget _quickAction(IconData icon, String label, VoidCallback onTap) =>
      InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.line),
              ),
              child: Icon(icon, color: AppColors.brand),
            ),
            gap(6),
            AppText(label, size: 12, weight: FontWeight.w600),
          ]),
        ),
      );

  void _openRepair(BuildContext context, {bool focusTrack = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RepairPage(focusTrack: focusTrack)),
    );
  }

  Widget _sectionHead(String title, {bool showMore = false}) => Row(children: [
        Expanded(child: AppText(title, size: 18, weight: FontWeight.w800)),
        if (showMore)
          TextButton(
            onPressed: () => onNavigate(1),
            child: const Text('عرض الكل'),
          ),
      ]);

  Widget _miniCard(IconData icon, String title, int tabIndex) => Panel(
        radius: 24,
        onTap: () => onNavigate(tabIndex),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.brand, size: 26),
            const Spacer(),
            AppText(title, weight: FontWeight.w700),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final samsung =
        StoreService.devices.where((p) => p.group.toLowerCase() == 'samsung');
    final top = (samsung.isNotEmpty ? samsung : StoreService.devices)
        .take(8)
        .toList();

    const gradients = [
      [Color(0xFF2536F5), Color(0xFF7C8BFF)],
      [Color(0xFFFF5A1F), Color(0xFFFFB27A)],
      [Color(0xFF0D1426), Color(0xFF3A4A80)],
      [Color(0xFF12A86B), Color(0xFF7BE0B4)],
    ];

    const steps = [
      'اختر الجهاز أو الخدمة',
      'أرسل الطلب على واتساب بضغطة',
      'حوّل الدفعة عبر شام كاش',
      'استلم من المحل أو بالتوصيل',
    ];

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: RemoteService.instance.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(children: [
              const CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.brand,
                child: Text(
                  'أ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText('أهلاً بك في', size: 12, color: AppColors.dim),
                    AppText(
                      'مركز الأيوبي للاتصالات',
                      size: 16,
                      weight: FontWeight.w800,
                    ),
                  ],
                ),
              ),
              ListenableBuilder(
                listenable: RemoteService.instance,
                builder: (_, __) {
                  final remote = RemoteService.instance;
                  return InkWell(
                    borderRadius: BorderRadius.circular(30),
                    onTap: remote.refresh,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (remote.isLoading)
                            const Padding(
                              padding: EdgeInsetsDirectional.only(end: 6),
                              child: SizedBox(
                                width: 12,
                                height: 12,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                          AppText(
                            '\$1 = ${remote.rate.round()} ل.ج',
                            size: 12,
                            weight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ]),
            gap(16),
            Panel(
              radius: 30,
              onTap: () => onNavigate(1),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: const Row(children: [
                Icon(Icons.search_rounded, color: AppColors.dim),
                SizedBox(width: 10),
                AppText('ابحث عن جهاز أو عطل أو خدمة', color: AppColors.dim),
              ]),
            ),
            gap(16),
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: Container(
                height: 240,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.brand, AppColors.deep],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: Stack(children: [
                  Positioned.fill(child: CustomPaint(painter: _HeroArt())),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SizedBox(
                        width: 170,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppText(
                              'موبايلك وكل\nما يحتاجه',
                              size: 23,
                              weight: FontWeight.w800,
                              color: Colors.white,
                            ),
                            gap(6),
                            const AppText(
                              'أجهزة وصيانة وخدمات بسعر واضح',
                              size: 12,
                              color: Colors.white70,
                            ),
                            gap(14),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.brand,
                              ),
                              onPressed: () => onNavigate(1),
                              child: const Text('تصفّح الأجهزة'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            gap(18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _quickAction(
                  Icons.timeline_rounded,
                  'تتبّع جهازي',
                  () => _openRepair(context, focusTrack: true),
                ),
                _quickAction(
                  Icons.calculate_rounded,
                  'سعر الصيانة',
                  () => _openRepair(context),
                ),
                _quickAction(
                  Icons.chat_rounded,
                  'واتساب',
                  () => openWhatsApp('السلام عليكم، أريد الاستفسار'),
                ),
                _quickAction(
                  Icons.account_balance_wallet_rounded,
                  'شام كاش',
                  () => onNavigate(4),
                ),
              ],
            ),
            if (top.isNotEmpty) ...[
              gap(22),
              _sectionHead('الأكثر طلبًا', showMore: true),
              gap(8),
              SizedBox(
                height: 184,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: top.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: SizedBox(
                      width: 152,
                      child: Panel(
                        radius: 24,
                        padding: EdgeInsets.zero,
                        onTap: () => onNavigate(1),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 100,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: gradients[i % gradients.length],
                                ),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(24),
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.smartphone_rounded,
                                  size: 54,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    top[i].title,
                                    size: 13,
                                    weight: FontWeight.w700,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Row(children: [
                                    const AppText(
                                      'من ',
                                      size: 11,
                                      color: AppColors.dim,
                                    ),
                                    AppText(
                                      '\$${fmtUsd(top[i].usd)}',
                                      size: 16,
                                      weight: FontWeight.w800,
                                      color: AppColors.hot,
                                    ),
                                  ]),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            gap(22),
            _sectionHead('خدماتنا'),
            gap(10),
            SizedBox(
              height: 210,
              child: Row(children: [
                Expanded(
                  flex: 5,
                  child: Panel(
                    radius: 28,
                    padding: const EdgeInsets.all(20),
                    onTap: () => _openRepair(context),
                    gradient: const LinearGradient(
                      colors: [AppColors.ink, Color(0xFF1B2A55)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.build_circle_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                        Spacer(),
                        AppText(
                          'الصيانة',
                          size: 22,
                          weight: FontWeight.w800,
                          color: Colors.white,
                        ),
                        AppText(
                          'اعرف التكلفة قبل أن تأتي وتابع جهازك',
                          size: 12,
                          color: Colors.white70,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 4,
                  child: Column(children: [
                    Expanded(
                      child: _miniCard(Icons.bolt_rounded, 'الخدمات الرقمية', 3),
                    ),
                    gap(12),
                    Expanded(
                      child: _miniCard(
                        Icons.desktop_windows_rounded,
                        'شاشات وقطع',
                        2,
                      ),
                    ),
                  ]),
                ),
              ]),
            ),
            gap(16),
            const Panel(
              radius: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _TrustBadge(Icons.verified_rounded, 'كفالة'),
                  _TrustBadge(Icons.local_shipping_rounded, 'توصيل مجاني'),
                  _TrustBadge(Icons.payments_rounded, 'شام كاش'),
                ],
              ),
            ),
            gap(22),
            _sectionHead('كيف تشتري؟'),
            gap(10),
            Panel(
              child: Column(children: [
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: AppColors.brand,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: AppText(steps[i], weight: FontWeight.w600)),
                    ]),
                  ),
              ]),
            ),
            gap(16),
            const Panel(
              child: Row(children: [
                Icon(Icons.place_rounded, color: AppColors.hot),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(AppConfig.address, weight: FontWeight.w700),
                      AppText(AppConfig.hours, size: 12, color: AppColors.dim),
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _TrustBadge(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Column(children: [
        Icon(icon, color: AppColors.ok, size: 26),
        gap(4),
        AppText(label, size: 12, weight: FontWeight.w700),
      ]);
}
