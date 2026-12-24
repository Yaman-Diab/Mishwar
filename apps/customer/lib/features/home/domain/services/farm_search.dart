import 'package:equatable/equatable.dart';

import '../../../location/domain/entities/geo_point.dart';
import '../../../location/domain/services/geo_distance.dart';
import '../entities/farm_filters.dart';
import '../entities/home_farm.dart';

class FarmSearchResult extends Equatable {
  final HomeFarm farm;
  final double distanceKm;

  const FarmSearchResult(this.farm, this.distanceKm);

  @override
  List<Object?> get props => [farm, distanceKm];
}

/// توحيد الكتابات الشائعة (أ/إ/آ، ة/ه، ى/ي) حتى لا يفشل البحث بسببها.
String _normalize(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي');

bool _matchesChip(HomeFarm farm, QuickChip chip) => switch (chip) {
  QuickChip.verified => farm.isVerified,
  QuickChip.pool => farm.tags.contains(FarmTag.pool),
  QuickChip.family => farm.tags.contains(FarmTag.family),
  QuickChip.romantic => farm.tags.contains(FarmTag.romantic),
  QuickChip.groups => farm.tags.contains(FarmTag.groups),
};

/// منطق الفلترة والترتيب كاملاً (نقي، بلا Flutter).
///
/// [regionLabel] الاسم المعروض للمنطقة، ليشمله البحث بالواجهة الإنكليزية.
List<FarmSearchResult> searchFarms({
  required List<HomeFarm> farms,
  required FarmFilters filters,
  required GeoPoint anchor,
  required bool sortByDistance,
  QuickChip? chip,
  String query = '',
  String Function(String region)? regionLabel,
}) {
  final needle = _normalize(query);
  final results = <FarmSearchResult>[];

  for (final farm in farms) {
    final distance = distanceKmBetween(anchor, farm.location);

    if (filters.region != null && farm.region != filters.region) continue;
    if (filters.hasPriceLimit && farm.pricePerDay > filters.priceLimit) continue;
    if (filters.hasRadiusLimit && distance > filters.radiusKm) continue;
    if (filters.guests > farm.maxGuests) continue;
    if (filters.occasion != null && farm.occasion != filters.occasion) continue;
    if (filters.type != null && farm.type != filters.type) continue;
    if (filters.date == DateFilter.weekend && farm.bookedThisWeekend) continue;
    if (filters.date == DateFilter.week && farm.bookedThisWeek) continue;
    if (chip != null && !_matchesChip(farm, chip)) continue;
    if (needle.isNotEmpty) {
      final haystack = [farm.name, farm.region, regionLabel?.call(farm.region) ?? ''];
      if (!haystack.any((text) => _normalize(text).contains(needle))) continue;
    }

    results.add(FarmSearchResult(farm, distance));
  }

  if (sortByDistance) results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  return results;
}
