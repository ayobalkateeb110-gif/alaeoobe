/// الإعدادات المركزية لتطبيق مركز الأيوبي للاتصالات.
class Cfg {
  static const String appVersion = '2.2.0';
  static const String centerName = 'مركز الأيوبي للاتصالات';
  static const String centerTagline = 'أجهزة • إكسسوارات • خدمات رقمية • سوفتوير وصيانة';
  static const String whatsappPhone = '963954286009';
  static const String callPhone = '+963954286009';
  static const String displayPhone = '0954 286 009';
  static const String address = 'الجيزة - الشارع العام - مقابل المدرسة الشمالية';
  static const String workingHours = 'يومياً من 9:00 صباحاً حتى 10:00 مساءً';

  /// معرّف حساب المالك في Firebase Authentication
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
    'قسم السوفتوير والسيرفرات الاحترافي|فك FRP، تخطي آيكلود، إصلاح IMEI ونقل بيانات عن بُعد وبالمركز',
    'صيانة هاردوير وشاشات أصلية|تتبّع حالة جهازك لحظة بلحظة عبر كود الصيانة',
  ];
}
