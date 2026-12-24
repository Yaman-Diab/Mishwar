import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import 'home_farm.dart';

enum DateFilter { any, weekend, week }

/// شرائح الفلترة السريعة أعلى الشاشة (اختيار واحد).
enum QuickChip { pool, family, romantic, groups, verified }

/// فلاتر اللوحة السفلية. **الحد الأقصى للسعر والمسافة يعني "بلا حد"** —
/// وإلا لاختفت كل المزارع عن مستخدم بعيد (أو محاكي موقعه خارج البلد).
class FarmFilters extends Equatable {
  static const double minPrice = 150000;
  static const double maxPrice = 600000;
  static const double priceStep = 50000;
  static const int minRadiusKm = 5;
  static const int maxRadiusKm = 50;
  static const int radiusStepKm = 5;
  static const int maxGuestsInput = 50;

  final String? region;
  final double priceLimit;
  final int radiusKm;
  final DateFilter date;
  final int guests;
  final OccasionType? occasion;
  final PropertyType? type;

  const FarmFilters({
    this.region,
    this.priceLimit = maxPrice,
    this.radiusKm = maxRadiusKm,
    this.date = DateFilter.any,
    this.guests = 1,
    this.occasion,
    this.type,
  });

  bool get hasPriceLimit => priceLimit < maxPrice;

  bool get hasRadiusLimit => radiusKm < maxRadiusKm;

  int get activeCount => [
    region != null,
    hasPriceLimit,
    hasRadiusLimit,
    date != DateFilter.any,
    guests > 1,
    occasion != null,
    type != null,
  ].where((active) => active).length;

  /// الحقول القابلة لـnull تُمرَّر كـ`some(x)`/`none()` للتمييز بين
  /// "لا تغيّرها" و"امسحها".
  FarmFilters copyWith({
    Option<String>? region,
    double? priceLimit,
    int? radiusKm,
    DateFilter? date,
    int? guests,
    Option<OccasionType>? occasion,
    Option<PropertyType>? type,
  }) {
    return FarmFilters(
      region: region == null ? this.region : region.toNullable(),
      priceLimit: priceLimit ?? this.priceLimit,
      radiusKm: radiusKm ?? this.radiusKm,
      date: date ?? this.date,
      guests: guests ?? this.guests,
      occasion: occasion == null ? this.occasion : occasion.toNullable(),
      type: type == null ? this.type : type.toNullable(),
    );
  }

  @override
  List<Object?> get props => [region, priceLimit, radiusKm, date, guests, occasion, type];
}
