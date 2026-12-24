import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mashwar_customer/features/home/data/datasources/home_demo_datasource.dart';
import 'package:mashwar_customer/features/home/domain/entities/farm_filters.dart';
import 'package:mashwar_customer/features/home/domain/services/date_ranges.dart';
import 'package:mashwar_customer/features/home/domain/services/farm_search.dart';
import 'package:mashwar_customer/features/location/domain/entities/geo_point.dart';
import 'package:mashwar_customer/features/location/domain/services/geo_distance.dart';
import 'package:mashwar_customer/features/location/domain/services/region_catalog.dart';

void main() {
  final farms = HomeDemoDataSource().getFarms('ar');

  List<FarmSearchResult> search({
    FarmFilters filters = const FarmFilters(),
    GeoPoint anchor = RegionCatalog.damascus,
    bool sort = false,
    QuickChip? chip,
    String query = '',
  }) => searchFarms(
    farms: farms,
    filters: filters,
    anchor: anchor,
    sortByDistance: sort,
    chip: chip,
    query: query,
  );

  test('haversine: Damascus to Bloudan is about 27 km in a straight line', () {
    final km = distanceKmBetween(
      RegionCatalog.damascus,
      RegionCatalog.centerOf(RegionCatalog.bloudan)!,
    );
    expect(km, closeTo(26.8, 1.5));
  });

  test('default filters hide nothing, even for a user far away', () {
    // موقع محاكي أندرويد الافتراضي — أبعد بكثير من أقصى مدى البحث.
    expect(search(anchor: const GeoPoint(37.42, -122.08)), hasLength(farms.length));
    expect(const FarmFilters().activeCount, 0);
  });

  test('a radius below the maximum does filter by distance', () {
    final results = search(filters: const FarmFilters(radiusKm: 20));
    expect(results, isNotEmpty);
    expect(results.every((r) => r.distanceKm <= 20), isTrue);
    expect(results.length, lessThan(farms.length));
  });

  test('results are ordered nearest first only when asked', () {
    final sorted = search(sort: true).map((r) => r.distanceKm).toList();
    expect(sorted, [...sorted]..sort());
    expect(search().map((r) => r.farm), farms);
  });

  test('price, guests, date and chip filters combine', () {
    final results = search(
      filters: const FarmFilters(priceLimit: 300000, guests: 10, date: DateFilter.weekend),
      chip: QuickChip.family,
    );
    expect(results.map((r) => r.farm.name), ['مزرعة الغوطة']);
  });

  test('query tolerates common Arabic spelling variants', () {
    expect(search(query: 'مزرعه التله').single.farm.name, 'مزرعة التلة');
    expect(search(query: 'الديماس').single.farm.region, RegionCatalog.dimas);
  });

  test('copyWith distinguishes "keep" from "clear"', () {
    final filters = const FarmFilters().copyWith(region: some(RegionCatalog.qatana));
    expect(filters.copyWith(guests: 2).region, RegionCatalog.qatana);
    expect(filters.copyWith(region: none()).region, isNull);
  });

  test('upcoming weekend is Friday and Saturday', () {
    final fromWednesday = upcomingWeekend(DateTime(2026, 12, 23));
    expect(fromWednesday.start, DateTime(2026, 12, 25));
    expect(fromWednesday.end, DateTime(2026, 12, 26));

    final onSaturday = upcomingWeekend(DateTime(2026, 12, 26));
    expect(onSaturday.start, DateTime(2026, 12, 26));
    expect(onSaturday.end, DateTime(2026, 12, 26));

    expect(upcomingWeekend(DateTime(2026, 12, 27)).start, DateTime(2027, 1, 1));
  });
}
