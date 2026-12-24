import 'package:equatable/equatable.dart';

import '../../../location/domain/entities/geo_point.dart';

enum FarmTag { pool, family, romantic, groups }

enum OccasionType { family, romantic, groups, wedding }

enum PropertyType { farm, resthouse, chalet }

class HomeFarm extends Equatable {
  final String id;
  final String name;

  /// القيمة كما بعمود `farms.region`.
  final String region;
  final GeoPoint location;
  final double pricePerDay;
  final double? rating;
  final bool isVerified;
  final bool highDemand;
  final int maxGuests;
  final Set<FarmTag> tags;
  final OccasionType occasion;
  final PropertyType type;
  final bool bookedThisWeekend;
  final bool bookedThisWeek;

  const HomeFarm({
    required this.id,
    required this.name,
    required this.region,
    required this.location,
    required this.pricePerDay,
    required this.rating,
    required this.isVerified,
    required this.highDemand,
    required this.maxGuests,
    required this.tags,
    required this.occasion,
    required this.type,
    this.bookedThisWeekend = false,
    this.bookedThisWeek = false,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    region,
    location,
    pricePerDay,
    rating,
    isVerified,
    highDemand,
    maxGuests,
    tags,
    occasion,
    type,
    bookedThisWeekend,
    bookedThisWeek,
  ];
}
