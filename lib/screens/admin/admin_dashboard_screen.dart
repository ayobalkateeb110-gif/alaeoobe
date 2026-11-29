import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/formatters.dart';
import '../../models/order_model.dart';
import '../../models/repair_ticket.dart';
import '../../providers/app_state.dart';
import '../../services/whatsapp_service.dart';
import '../../widgets/status_badge.dart';
import 'product_editor_sheet.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late TextEditingController _rateCtrl;
  late TextEditingController _promosCtrl;
  late TextEditingController _announceCtrl;
  late TextEditingController _latestVerCtrl;
  late TextEditingController _updateUrlCtrl;
  late TextEditingController _updateNotesCtrl;
  bool _savingConfig = false;

  @override
  void initState() {
    super.initState();
    final cfg = context.read<AppState>().config;
    _rateCtrl = TextEditingController(text: cfg.exchangeRate.toStringAsFixed(0));
    _promosCtrl = TextEditingController(
      text: cfg.promos.map((p) => p.toLine()).join('\n'),
    );
    _announceCtrl = TextEditingController(text: cfg.announcement);
    _latestVerCtrl = TextEditingController(text: cfg.latestVersion);
    _updateUrlCtrl = TextEditingController(text: cfg.updateUrl);
    _updateNotesCtrl = TextEditingController(text: cfg.updateNotes);
  }

  @override
  void dispose() {
    _rateCtrl.dispose();
    _promosCtrl.dispose();
    _announceCtrl.dispose();
    _latestVerCtrl.dispose();
    _updateUrlCtrl.dispose();
    _updateNotesCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveConfig() async {
    final rate = double.tryParse(_rateCtrl.text.trim());
    if (rate == null || rate <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال سعر صرف صالح')),
      );
      return;
    }

    setState(() => _savingConfig = true);
    try {
      final promos = _promosCtrl.text
          .split(RegExp(r'\r?\n'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      await context.read<AppState>().firestore.updateAppConfig(
            exchangeRate: rate,
            promos: promos,
            announcement: _announceCtrl.text.trim(),
            latestVersion: _latestVerCtrl.text.trim(),
            updateUrl: _updateUrlCtrl.text.trim(),
            updateNotes: _updateNotesCtrl.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم نشر التحديثات لجميع الزبائن بنجاح ✅')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('فشل التحديث: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingConfig = false);
    }
  }

  void _openRepairDialog({RepairTicket? existing}) {
    final codeCtrl = TextEditingController(
      text: existing?.code ?? 'AY-${DateTime.now().millisecondsSinceEpoch % 10000}',
    );
    final nameCtrl = TextEditingController(text: existing?.customerName ?? '');
    final phoneCtrl = TextEditingController(text: existing?.customerPhone ?? '');
    final deviceCtrl = TextEditingController(text: existing?.deviceName ?? '');
    final issueCtrl = TextEditingController(text: existing?.issueDescription ?? '');
    final noteCtrl = TextEditingController(text: existing?.technicianNote ?? '');
    final costCtrl = TextEditingController(
      text: existing != null ? existing.estimatedCostUsd.toString() : '0',
    );
    int status = existing?.status ?? 0;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'تذكرة صيانة جديدة' : 'تحديث تذكرة ${existing.code}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  enabled: existing == null,
                  decoration: const InputDecoration(labelText: 'كود التتبّع'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'اسم الزبون'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'رقم هاتف الزبون'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: deviceCtrl,
                  decoration: const InputDecoration(labelText: 'نوع وموديل الجهاز'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: issueCtrl,
                  decoration: const InputDecoration(labelText: 'وصف العطل'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: 'ملاحظة الفني للزبون'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: costCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'التكلفة التقديرية (\$)'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: status,
                  decoration: const InputDecoration(labelText: 'مرحلة الصيانة'),
                  items: List.generate(
                    RepairTicket.stageTitles.length,
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(RepairTicket.stageTitles[i]),
                    ),
                  ),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => status = v);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () async {
                final ticket = RepairTicket(
                  code: codeCtrl.text.trim().toUpperCase(),
                  customerName: nameCtrl.text.trim(),
                  customerPhone: phoneCtrl.text.trim(),
                  deviceName: deviceCtrl.text.trim(),
                  issueDescription: issueCtrl.text.trim(),
                  technicianNote: noteCtrl.text.trim(),
                  estimatedCostUsd: double.tryParse(costCtrl.text.trim()) ?? 0,
                  status: status,
                  updatedAt: DateTime.now(),
                );
                await context.read<AppState>().firestore.saveRepairTicket(ticket);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة المالك - مركز الأيوبي'),
          actions: [
            IconButton(
              tooltip: 'إضافة منتج جديد',
              icon: const Icon(Icons.add_box_rounded),
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const ProductEditorSheet(),
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.tune_rounded), text: 'الإعدادات والعروض'),
              Tab(icon: Icon(Icons.receipt_long_rounded), text: 'الطلبات'),
              Tab(icon: Icon(Icons.build_rounded), text: 'الصيانة'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // التبويب 1: سعر الصرف والعروض وتنبيه التحديث الجديد
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _rateCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'سعر صرف الدولار (ل.س)',
                    prefixIcon: Icon(Icons.currency_exchange_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _announceCtrl,
                  decoration: const InputDecoration(
                    labelText: 'شريط تنبيه أعلى الرئيسية (اختياري)',
                    prefixIcon: Icon(Icons.campaign_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _promosCtrl,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'شريط العروض (سطر لكل عرض: العنوان|الوصف)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'تنبيه «تحديث جديد متوفر» للزبائن',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _latestVerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رقم أحدث إصدار (مثال: 2.3.0)',
                    prefixIcon: Icon(Icons.system_update_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _updateUrlCtrl,
                  decoration: const InputDecoration(
                    labelText: 'رابط تحميل الـ APK الجديد (GitHub / Drive / Telegram)',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _updateNotesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'وصف مختصر لما هو جديد في التحديث (اختياري)',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _savingConfig ? null : _saveConfig,
                  icon: const Icon(Icons.publish_rounded),
                  label: Text(_savingConfig ? 'جاري النشر...' : 'نشر جميع الإعدادات للزبائن'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const ProductEditorSheet(),
                    );
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: const Text('إضافة منتج أو خدمة جديدة للكتالوج'),
                ),
              ],
            ),

            // التبويب 2: إدارة الطلبات
            StreamBuilder<List<CustomerOrder>>(
              stream: app.firestore.watchAllOrders(),
              builder: (context, snap) {
                final orders = snap.data ?? const [];
                if (orders.isEmpty) {
                  return const Center(child: Text('لا توجد طلبات واردة بعد.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (_, i) {
                    final order = orders[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${order.customerName} (#${order.id.substring(0, 6).toUpperCase()})',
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
                            ...order.items.map(
                              (it) => Text(
                                '• ${it['name']} × ${it['quantity']} ${it['note'] != null && it['note'].toString().isNotEmpty ? "(${it['note']})" : ""}',
                                style: const TextStyle(fontSize: 12.5),
                              ),
                            ),
                            if (order.notes.isNotEmpty)
                              Text(
                                'ملاحظة: ${order.notes}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButton<int>(
                                    value: order.status,
                                    isExpanded: true,
                                    items: List.generate(
                                      CustomerOrder.statusLabels.length,
                                      (idx) => DropdownMenuItem(
                                        value: idx,
                                        child: Text(CustomerOrder.statusLabels[idx]),
                                      ),
                                    ),
                                    onChanged: (val) {
                                      if (val != null) {
                                        app.firestore.updateOrderStatus(order.id, val);
                                      }
                                    },
                                  ),
                                ),
                                if (order.customerPhone.isNotEmpty)
                                  IconButton(
                                    tooltip: 'مراسلة الزبون عبر واتساب',
                                    icon: const Icon(Icons.chat_rounded, color: Color(0xFF16A34A)),
                                    onPressed: () => WhatsAppService.openChat(
                                      'مرحباً ${order.customerName}، بخصوص طلبك من مركز الأيوبي:',
                                      customPhone: order.customerPhone,
                                    ),
                                  ),
                                IconButton(
                                  tooltip: 'حذف الطلب',
                                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                  onPressed: () => app.firestore.deleteOrder(order.id),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            // التبويب 3: إدارة الصيانة
            Scaffold(
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => _openRepairDialog(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('تذكرة صيانة'),
              ),
              body: StreamBuilder<List<RepairTicket>>(
                stream: app.firestore.watchAllRepairs(),
                builder: (context, snap) {
                  final tickets = snap.data ?? const [];
                  if (tickets.isEmpty) {
                    return const Center(child: Text('لا توجد تذاكر صيانة مسجّلة.'));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                    itemCount: tickets.length,
                    itemBuilder: (_, i) {
                      final t = tickets[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(
                            '${t.code} — ${t.deviceName}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          subtitle: Text(
                            '${t.customerName} • ${t.issueDescription}\nالتكلفة: ${Formatters.usd(t.estimatedCostUsd)}',
                          ),
                          isThreeLine: true,
                          trailing: StatusBadge(label: t.statusLabel, color: t.statusColor),
                          onTap: () => _openRepairDialog(existing: t),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
