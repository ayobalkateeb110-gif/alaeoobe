import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/config.dart';
import '../core/formatters.dart';
import '../models/repair_ticket.dart';
import '../providers/app_state.dart';
import '../services/whatsapp_service.dart';
import '../widgets/status_badge.dart';

class RepairTrackingScreen extends StatefulWidget {
  const RepairTrackingScreen({super.key});

  @override
  State<RepairTrackingScreen> createState() => _RepairTrackingScreenState();
}

class _RepairTrackingScreenState extends State<RepairTrackingScreen> {
  final TextEditingController _codeCtrl = TextEditingController();
  RepairTicket? _ticket;
  String? _error;
  bool _loading = false;
  bool _subscribed = false;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _lookup() async {
    final code = _codeCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;

    final app = context.read<AppState>();
    setState(() {
      _loading = true;
      _error = null;
      _ticket = null;
      _subscribed = false;
    });

    try {
      final result = await app.firestore.getRepairByCode(code);
      if (!mounted) return;
      if (result == null) {
        setState(() => _error = 'لم يتم العثور على تذكرة صيانة بالكود "$code".');
      } else {
        setState(() => _ticket = result);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _subscribeNotifications() async {
    if (_ticket == null) return;
    final ok = await context.read<AppState>().notifications.subscribeToRepairCode(_ticket!.code);
    if (!mounted) return;
    setState(() => _subscribed = ok);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'تم تفعيل الإشعارات للكود ${_ticket!.code} بنجاح 🔔'
              : 'تعذّر تفعيل الإشعارات حالياً على هذا الجهاز',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('تتبّع حالة الصيانة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'استعلم عن جهازك بسهولة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'أدخل كود وصل الصيانة (مثال: AY-1024) لمتابعة خطوات الإصلاح لحظة بلحظة.',
                  style: TextStyle(color: Colors.white70, fontSize: 12.5),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => _lookup(),
                        style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText: 'أدخل كود الصيانة...',
                          hintStyle: const TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                      ),
                      onPressed: _loading ? null : _lookup,
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('بحث'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (_error != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.redAccent.withAlpha(25),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.redAccent.withAlpha(90)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, color: Colors.redAccent),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_error!)),
                ],
              ),
            ),

          if (_ticket != null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151E32) : Colors.white,
                borderRadius: BorderRadius.circular(18),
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
                          _ticket!.deviceName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ),
                      StatusBadge(
                        label: _ticket!.statusLabel,
                        color: _ticket!.statusColor,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'كود الصيانة: ${_ticket!.code}  •  العميل: ${_ticket!.customerName}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12.5),
                  ),
                  const Divider(height: 24),
                  Text(
                    'العطل المبلّغ عنه: ${_ticket!.issueDescription}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (_ticket!.technicianNote.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'ملاحظة الفني: ${_ticket!.technicianNote}',
                      style: TextStyle(color: Theme.of(context).colorScheme.primary),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    _ticket!.estimatedCostUsd > 0
                        ? 'التكلفة التقديرية: ${Formatters.usd(_ticket!.estimatedCostUsd)} (${Formatters.syp(_ticket!.estimatedCostUsd, app.exchangeRate)})'
                        : 'التكلفة: قيد التحديد بعد الفحص',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 18),

                  // خط المراحل الخمس
                  ...List.generate(RepairTicket.stageTitles.length, (i) {
                    final done = i <= _ticket!.status;
                    final isCurrent = i == _ticket!.status;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: done
                                ? _ticket!.statusColor
                                : Colors.grey.withAlpha(55),
                            child: Icon(
                              RepairTicket.stageIcons[i],
                              size: 16,
                              color: done ? Colors.white : Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              RepairTicket.stageTitles[i],
                              style: TextStyle(
                                fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                                color: done ? null : Colors.grey,
                              ),
                            ),
                          ),
                          if (done)
                            Icon(Icons.check_rounded, size: 18, color: _ticket!.statusColor),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _subscribed ? null : _subscribeNotifications,
                          icon: Icon(
                            _subscribed
                                ? Icons.notifications_active_rounded
                                : Icons.notifications_none_rounded,
                          ),
                          label: Text(_subscribed ? 'الإشعار مفعّل' : 'أبلغني عند التحديث'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () => WhatsAppService.openChat(
                          'مرحباً ${Cfg.centerName}، أستفسر عن صيانة الجهاز ${_ticket!.deviceName} بكود ${_ticket!.code}',
                        ),
                        icon: const Icon(Icons.chat_rounded, color: Color(0xFF16A34A)),
                        label: const Text('استفسار'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),
          // بطاقة حجز صيانة سريعة عبر واتساب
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
                const Text(
                  'لديك جهاز بحاجة لصيانة هاردوير أو سوفتوير؟',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 6),
                const Text(
                  'تواصل معنا مباشرة لوصف العطل والحصول على استشارة فنية وتكلفة مبدئية مجاناً.',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => WhatsAppService.openChat(
                      'مرحباً ${Cfg.centerName}، أرغب بالاستفسار عن صيانة جهاز:',
                    ),
                    icon: const Icon(Icons.build_circle_rounded),
                    label: const Text('طلب استشارة صيانة عبر واتساب'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
