import 'package:flutter/material.dart';
import '../core/config.dart';
import '../models/item.dart';
import '../services/remote_service.dart';
import '../services/store_service.dart';
import '../widgets/common_widgets.dart';

class RepairPage extends StatefulWidget {
  final bool focusTrack;
  const RepairPage({super.key, this.focusTrack = false});

  @override
  State<RepairPage> createState() => _RepairPageState();
}

class _RepairPageState extends State<RepairPage> {
  final _codeCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _trackFocus = FocusNode();
  final _trackKey = GlobalKey();

  Item? _selectedScreen;
  RepairOrder? _order;
  bool _searched = false;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    if (widget.focusTrack) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _trackKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
          );
          _trackFocus.requestFocus();
        }
      });
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _scrollCtrl.dispose();
    _trackFocus.dispose();
    super.dispose();
  }

  Future<void> _searchOrder() async {
    final code = _codeCtrl.text.trim();
    if (code.isEmpty) return;

    setState(() => _checking = true);
    await RemoteService.instance.refresh();
    if (!mounted) return;

    setState(() {
      _order = RemoteService.instance.findOrder(code);
      _searched = true;
      _checking = false;
    });
  }

  Widget _buildStep(int index, int currentStage) {
    final done = index <= currentStage;
    final last = index == RemoteService.stages.length - 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? AppColors.ok : AppColors.card,
              border: Border.all(
                color: done ? AppColors.ok : AppColors.line,
                width: 2,
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : null,
          ),
          if (!last)
            Container(
              width: 2,
              height: 30,
              color: index < currentStage ? AppColors.ok : AppColors.line,
            ),
        ]),
        const SizedBox(width: 14),
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: AppText(
            RemoteService.stages[index],
            weight: index == currentStage ? FontWeight.w800 : FontWeight.w500,
            color: done ? null : AppColors.dim,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = _selectedScreen;
    final order = _order;
    final clampedStage = order == null
        ? null
        : order.stage.clamp(0, RemoteService.stages.length - 1);

    return Scaffold(
      appBar: AppBar(backgroundColor: AppColors.bg, scrolledUnderElevation: 0),
      body: PageScaffold(
        controller: _scrollCtrl,
        title: 'الصيانة',
        subtitle: 'اعرف سعر الشاشة وتابع جهازك',
        children: [
          const AppText('سعر تغيير الشاشة', size: 18, weight: FontWeight.w800),
          gap(8),
          Autocomplete<Item>(
            displayStringForOption: (x) => '${x.group} ${x.title}',
            optionsBuilder: (v) {
              final q = v.text.trim().toLowerCase();
              if (q.isEmpty) return const <Item>[];
              return StoreService.screens
                  .where((x) => '${x.group} ${x.title}'.toLowerCase().contains(q))
                  .take(8);
            },
            onSelected: (x) => setState(() => _selectedScreen = x),
            fieldViewBuilder: (_, ctl, fn, __) => TextField(
              controller: ctl,
              focusNode: fn,
              onChanged: (v) {
                if (v.trim().isEmpty && _selectedScreen != null) {
                  setState(() => _selectedScreen = null);
                }
              },
              decoration: appInputDecoration(
                'اكتب موديل جهازك: A16 أو Note 14 أو Hot 60',
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
          ),
          if (screen != null) ...[
            gap(14),
            ListenableBuilder(
              listenable: RemoteService.instance,
              builder: (_, __) => Panel(
                radius: 28,
                padding: const EdgeInsets.all(22),
                gradient: const LinearGradient(
                  colors: [AppColors.brand, AppColors.deep],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(children: [
                    AppText(
                      '${screen.group} ${screen.title}',
                      color: Colors.white70,
                    ),
                    AppText(
                      '\$${fmtUsd(screen.usd)}',
                      size: 34,
                      weight: FontWeight.w800,
                      color: Colors.white,
                    ),
                    AppText(
                      formatSyp(screen.usd, RemoteService.instance.rate),
                      color: Colors.white70,
                    ),
                  ]),
                ),
              ),
            ),
            gap(6),
            const AppText(
              'سعر الشاشة فقط. أجرة التركيب تُحدَّد بعد الفحص.',
              size: 12,
              color: AppColors.hot,
            ),
            gap(10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => openWhatsApp(
                  'أريد تغيير شاشة ${screen.group} ${screen.title} — السعر المعروض: \$${fmtUsd(screen.usd)}',
                ),
                icon: const Icon(Icons.build_rounded),
                label: const Text('اطلب التغيير'),
              ),
            ),
          ],
          gap(28),
          Container(
            key: _trackKey,
            child: const AppText(
              'تتبّع جهازي',
              size: 18,
              weight: FontWeight.w800,
            ),
          ),
          gap(8),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _codeCtrl,
                focusNode: _trackFocus,
                textCapitalization: TextCapitalization.characters,
                onSubmitted: (_) => _searchOrder(),
                decoration: appInputDecoration('رقم الطلب، مثال: AY-1042'),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: _checking ? null : _searchOrder,
              child: _checking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('بحث'),
            ),
          ]),
          gap(16),
          if (_searched && order == null)
            const AppText(
              'لا يوجد طلب بهذا الرقم. تأكد منه أو راسلنا على واتساب.',
              color: AppColors.hot,
            ),
          if (order != null && clampedStage != null) ...[
            if ((order.device?.isNotEmpty ?? false) ||
                (order.note?.isNotEmpty ?? false)) ...[
              Panel(
                radius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (order.device?.isNotEmpty ?? false)
                      AppText(order.device!, weight: FontWeight.w800),
                    if (order.note?.isNotEmpty ?? false)
                      AppText(order.note!, size: 13, color: AppColors.dim),
                  ],
                ),
              ),
              gap(14),
            ],
            for (var i = 0; i < RemoteService.stages.length; i++)
              _buildStep(i, clampedStage),
          ],
        ],
      ),
    );
  }
}
