import 'package:injectable/injectable.dart';

import '../../../farm_details/presentation/models/farm_details_sample_data.dart';
import '../../../location/domain/entities/geo_point.dart';
import '../../../location/domain/services/region_catalog.dart';
import '../../domain/entities/home_farm.dart';

/// ⚠️ بيانات تجريبية ثابتة (نقطة التصحيح الوحيدة) لحين الربط بجدول
/// `farms`. المخطط الموثّق يحوي `latitude/longitude` و`max_guests`
/// و`property_type`، ولا يحوي: التقييم المجمَّع، نوع المناسبة، "طلب
/// مرتفع"، والوسوم. الإحداثيات هنا وهمية قرب بلدة كل مزرعة. المزرعة
/// الأولى تحمل معرّف مزرعة التفاصيل التجريبية.
@lazySingleton
class HomeDemoDataSource {
  List<HomeFarm> getFarms(String localeCode) {
    final ar = localeCode == 'ar';
    String id(int n) => '00000000-0000-0000-0000-00000000000$n';

    return [
      HomeFarm(
        id: FarmDetailsSampleData.demoFarmId,
        name: ar ? 'مزرعة دار الياسمين' : 'Dar Al-Yasmin Farm',
        region: RegionCatalog.qatana,
        location: const GeoPoint(33.4480, 36.0860),
        pricePerDay: 350000,
        rating: 4.6,
        isVerified: true,
        highDemand: true,
        maxGuests: 14,
        tags: const {FarmTag.pool, FarmTag.family},
        occasion: OccasionType.family,
        type: PropertyType.farm,
        bookedThisWeekend: true,
      ),
      HomeFarm(
        id: id(2),
        name: ar ? 'مزرعة التلة' : 'Al-Talla Farm',
        region: RegionCatalog.sahnaya,
        location: const GeoPoint(33.4300, 36.2180),
        pricePerDay: 240000,
        rating: 4.8,
        isVerified: true,
        highDemand: false,
        maxGuests: 8,
        tags: const {FarmTag.family, FarmTag.romantic},
        occasion: OccasionType.family,
        type: PropertyType.farm,
      ),
      HomeFarm(
        id: id(3),
        name: ar ? 'استراحة الصنوبر' : 'Al-Sanawbar Resthouse',
        region: RegionCatalog.bloudan,
        location: const GeoPoint(33.7190, 36.1300),
        pricePerDay: 450000,
        rating: 4.4,
        isVerified: true,
        highDemand: false,
        maxGuests: 20,
        tags: const {FarmTag.pool, FarmTag.groups},
        occasion: OccasionType.groups,
        type: PropertyType.resthouse,
        bookedThisWeek: true,
      ),
      HomeFarm(
        id: id(4),
        name: ar ? 'مزرعة النبع' : 'Al-Nabaa Farm',
        region: RegionCatalog.dimas,
        location: const GeoPoint(33.5820, 36.0950),
        pricePerDay: 200000,
        rating: null,
        isVerified: false,
        highDemand: false,
        maxGuests: 6,
        tags: const {FarmTag.romantic},
        occasion: OccasionType.romantic,
        type: PropertyType.chalet,
      ),
      HomeFarm(
        id: id(5),
        name: ar ? 'مزرعة الغوطة' : 'Al-Ghouta Farm',
        region: RegionCatalog.qatana,
        location: const GeoPoint(33.4320, 36.0990),
        pricePerDay: 300000,
        rating: 4.2,
        isVerified: true,
        highDemand: false,
        maxGuests: 12,
        tags: const {FarmTag.pool, FarmTag.family},
        occasion: OccasionType.family,
        type: PropertyType.farm,
      ),
      HomeFarm(
        id: id(6),
        name: ar ? 'مزرعة السنابل' : 'Al-Sanabel Farm',
        region: RegionCatalog.sahnaya,
        location: const GeoPoint(33.4130, 36.2400),
        pricePerDay: 280000,
        rating: 4.5,
        isVerified: true,
        highDemand: true,
        maxGuests: 16,
        tags: const {FarmTag.groups},
        occasion: OccasionType.groups,
        type: PropertyType.farm,
        bookedThisWeekend: true,
      ),
      HomeFarm(
        id: id(7),
        name: ar ? 'استراحة الوادي' : 'Al-Wadi Resthouse',
        region: RegionCatalog.bloudan,
        location: const GeoPoint(33.7320, 36.1450),
        pricePerDay: 520000,
        rating: 4.9,
        isVerified: true,
        highDemand: false,
        maxGuests: 25,
        tags: const {FarmTag.pool, FarmTag.groups, FarmTag.romantic},
        occasion: OccasionType.wedding,
        type: PropertyType.resthouse,
      ),
    ];
  }
}
