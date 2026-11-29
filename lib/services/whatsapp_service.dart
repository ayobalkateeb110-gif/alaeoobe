import 'package:url_launcher/url_launcher.dart';
import '../core/config.dart';
import '../core/formatters.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class WhatsAppService {
  static Future<bool> openChat(String message, {String? customPhone}) async {
    final raw = (customPhone ?? Cfg.whatsappPhone).replaceAll(RegExp(r'[^0-9]'), '');
    final phone = raw.startsWith('09') ? '963${raw.substring(1)}' : raw;
    final encoded = Uri.encodeComponent(message);

    // المحاولة الأولى: فتح تطبيق واتساب مباشرة
    final nativeUri = Uri.parse('whatsapp://send?phone=$phone&text=$encoded');
    try {
      final launched = await launchUrl(nativeUri, mode: LaunchMode.externalApplication);
      if (launched) return true;
    } catch (_) {}

    // المحاولة الثانية: رابط wa.me الرسمي عبر المتصفح/واتساب
    final webUri = Uri.parse('https://wa.me/$phone?text=$encoded');
    try {
      return await launchUrl(webUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> callCenter() async {
    final uri = Uri(scheme: 'tel', path: Cfg.callPhone);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> inquireProduct(Product product, double exchangeRate) {
    final priceLine = product.priceUsd > 0
        ? '${Formatters.usd(product.priceUsd)} (${Formatters.syp(product.priceUsd, exchangeRate)})'
        : 'السعر عند الطلب';
    final msg = '''
مرحباً ${Cfg.centerName} 👋
أرغب بالاستفسار / الطلب عن:
• الخدمة / المنتج: ${product.name}
• القسم: ${product.category.label} (${product.brand})
• السعر المعروض: $priceLine
''';
    return openChat(msg.trim());
  }

  static Future<bool> sendCartOrder({
    required List<CartItem> items,
    required double totalUsd,
    required double exchangeRate,
    String customerName = '',
    String generalNote = '',
  }) {
    final buffer = StringBuffer();
    buffer.writeln('مرحباً ${Cfg.centerName} 🛍️');
    buffer.writeln('طلب جديد من التطبيق:');
    if (customerName.trim().isNotEmpty) {
      buffer.writeln('الاسم: ${customerName.trim()}');
    }
    buffer.writeln('');
    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      final priceStr = item.product.priceUsd > 0
          ? Formatters.usd(item.subtotalUsd)
          : 'السعر عند الطلب';
      buffer.writeln('${i + 1}. ${item.product.name} × ${item.quantity} — $priceStr');
      if (item.note.trim().isNotEmpty) {
        buffer.writeln('   ملاحظة: ${item.note.trim()}');
      }
    }
    buffer.writeln('');
    if (totalUsd > 0) {
      buffer.writeln(
        'الإجمالي التقديري: ${Formatters.usd(totalUsd)} (${Formatters.syp(totalUsd, exchangeRate)})',
      );
    }
    if (generalNote.trim().isNotEmpty) {
      buffer.writeln('ملاحظات إضافية: ${generalNote.trim()}');
    }
    return openChat(buffer.toString().trim());
  }
}
