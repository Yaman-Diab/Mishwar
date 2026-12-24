import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';

import '../../domain/services/region_catalog.dart';

/// "٢٤ كم عنك" أو "٢٤ كم عن دمشق" — الصيغة الوحيدة للمسافة بكل الشاشات.
String distanceLabel(double km, {required bool fromUser, required String localeCode}) {
  final value = NumberFormat.decimalPattern(localeCode).format(math.max(1, km.round()));
  final key = fromUser ? 'distance_from_you' : 'distance_from_damascus';
  return key.tr(namedArgs: {'distance': value});
}

/// اسم المنطقة المعروض؛ غير المعروفة تظهر كما وردت.
String regionDisplayName(String region) => RegionCatalog.labelKeyOf(region)?.tr() ?? region;
