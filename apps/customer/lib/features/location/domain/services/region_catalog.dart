import '../entities/geo_point.dart';

/// ⚠️ صفحة المفضلة تحسب المسافة حالياً إلى **مركز بلدة** المزرعة تقريبياً.
/// جدول `farms` الموثّق يحوي `latitude`/`longitude` (قابلَين لـnull)،
/// والمطلوب جلبهما واستخدامهما، وإبقاء هذا التقريب بديلاً عند غيابهما فقط.
class RegionCatalog {
  const RegionCatalog._();

  /// نقطة الانطلاق البديلة حين لا يتوفر موقع المستخدم.
  static const GeoPoint damascus = GeoPoint(33.5138, 36.2765);

  static const String qatana = 'قطنا';
  static const String sahnaya = 'صحنايا';
  static const String dimas = 'الديماس';
  static const String bloudan = 'بلودان';

  static const List<String> regions = [qatana, sahnaya, dimas, bloudan];

  static const Map<String, GeoPoint> _centers = {
    qatana: GeoPoint(33.4393, 36.0786),
    sahnaya: GeoPoint(33.4244, 36.2247),
    dimas: GeoPoint(33.5857, 36.0892),
    bloudan: GeoPoint(33.7250, 36.1367),
  };

  static const Map<String, String> _labelKeys = {
    qatana: 'region_qatana',
    sahnaya: 'region_sahnaya',
    dimas: 'region_dimas',
    bloudan: 'region_bloudan',
  };

  static GeoPoint? centerOf(String? region) => _centers[region?.trim()];

  /// مفتاح ترجمة اسم المنطقة، أو null لمنطقة غير معروفة (تُعرض كما هي).
  static String? labelKeyOf(String? region) => _labelKeys[region?.trim()];
}
