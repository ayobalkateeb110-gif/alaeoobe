import 'package:flutter/material.dart';
import '../core/config.dart';
import '../services/whatsapp_service.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const List<Map<String, String>> _items = [
    {
      'q': 'هل الأسعار المعروضة في التطبيق ثابتة أم تتغير مع سعر الصرف؟',
      'a':
          'الأسعار بالدولار تقريبية ومحدّثة وفق السوق السوري، ويتحدّث السعر بالليرة السورية تلقائياً حسب سعر الصرف المنشور يومياً من إدارة المركز.',
    },
    {
      'q': 'ما الفرق بين الشاشة الوكالة وشاشة GX / OLED التجارية؟',
      'a':
          'الشاشة الوكالة (Original) تعطي نفس سطوع وألوان المصنع وتدعم البصمة المدمجة بأعلى كفاءة، أما شاشة GX / Soft OLED فهي خيار اقتصادي ممتاز بجودة عرض عالية وسعر أقل. يتم فحص الشاشة أمامك قبل التثبيت.',
    },
    {
      'q': 'كم يستغرق شحن شدات ببجي أو جواهر فري فاير والبطاقات الرقمية؟',
      'a':
          'يتم الشحن بشكل فوري خلال دقائق بعد تأكيد الطلب والدفع. يرجى كتابة الـ Player ID بدقة في خانة الملاحظات قبل إرسال الطلب.',
    },
    {
      'q': 'كيف أستخرج رقم الـ IMEI لطلب خدمات السوفتوير أو فحص آيفون؟',
      'a':
          'افتح لوحة الاتصال في هاتفك واطلب الرمز *#06# وسيظهر رقم الـ IMEI فوراً على الشاشة، ثم انسخه وأرسله في الملاحظات أو عبر واتساب المركز.',
    },
    {
      'q': 'ما الفرق بين خدمات السوفتوير «عن بُعد» و«بالمركز»؟',
      'a':
          'خدمات «عن بُعد» تُنفّذ عبر السيرفر (مثل فك Mi Account وفحص GSX وتفعيل الأدوات أو عبر TeamViewer) دون الحاجة لزيارة المركز، أما خدمات «بالمركز» فتتطلب تسليم الجهاز (مثل نقل البيانات الكامل أو بعض عمليات الإصلاح).',
    },
    {
      'q': 'كيف أتابع حالة جهازي الموجود في قسم الصيانة؟',
      'a':
          'عند استلام جهازك بالمركز نمنحك كود تتبّع خاص (مثال: AY-1024). أدخله في تبويب «الصيانة > تتبّع جهازك» لمعرفة المرحلة الحالية والتكلفة التقديرية وتفعيل إشعارات التحديث.',
    },
    {
      'q': 'هل يشمل فحص الأعطال رسوماً مسبقة؟',
      'a':
          'يتم فحص الجهاز وتحديد العطل وإعلامك بالتكلفة التقديرية أولاً، ولا نبدأ بالإصلاح إلا بعد موافقتك.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('الأسئلة الشائعة')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ..._items.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF151E32) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? const Color(0xFF23304A) : const Color(0xFFE2E8F0),
                ),
              ),
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                title: Text(
                  item['q']!,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                ),
                children: [
                  Text(
                    item['a']!,
                    style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.grey),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
            onPressed: () => WhatsAppService.openChat(
              'مرحباً ${Cfg.centerName}، لدي سؤال غير موجود في الأسئلة الشائعة:',
            ),
            icon: const Icon(Icons.chat_rounded),
            label: const Text('لديك سؤال آخر؟ تواصل معنا عبر واتساب'),
          ),
        ],
      ),
    );
  }
}
