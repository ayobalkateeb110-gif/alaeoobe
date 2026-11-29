/// الإعدادات المركزية لتطبيق مركز الأيوبي للاتصالات.
class Cfg {
  static const String centerName = 'مركز الأيوبي للاتصالات';
  static const String centerTagline = 'أجهزة • إكسسوارات • خدمات رقمية • سوفتوير وصيانة';
  static const String whatsappPhone = '963964669539';
  static const String displayPhone = '0964 669 539';
  static const String address = 'الجيزة - الشارع العام - مقابل المدرسة الشمالية';
  static const String workingHours = 'يومياً من 9:00 صباحاً حتى 10:00 مساءً';

  /// ضع UID حساب المالك هنا بعد إنشائه في Firebase Authentication
  static const String adminUid = 'By1gwyAhuvP1xSX6M4mGDaIvvEn1';

  /// سعر الصرف الافتراضي (ل.س لكل 1 دولار) قبل المزامنة من لوحة المالك
  static const double defaultExchangeRate = 11500;

  /// هوامش الربح/التركيب التلقائية على ملفات الكتالوج المحلية
  static const double phoneMarkupUsd = 10.0;
  static const double screenMarkupUsd = 5.0;
  static const double defaultMarkupUsd = 0.0;

  /// شريط العروض الافتراضي قبل التخصيص من لوحة المالك
  static const List<String> defaultPromoBanners = [
    'أحدث هواتف 2026 في السوق السوري|تشكيلة سامسونج، آيفون، شاومي، بوكو وهونر بأفضل الأسعار',
    'شحن فوري لجميع الألعاب والبطاقات|ببجي، فري فاير، تيليغرام بريميوم، شاهد ونتفلكس خلال دقائق',
    'قسم السوفتوير والسيرفرات الاحترافي|فك FRP، حسابات Mi Account، فحص GSX وتفعيل أدوات الصيانة',
    'صيانة هاردوير دقيقة مع تتبّع مباشر|أدخل كود الصيانة وتابع حالة جهازك لحظة بلحظة من هاتفك',
  ];
}
