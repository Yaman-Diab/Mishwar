import 'package:equatable/equatable.dart';

import 'geo_point.dart';

enum LocationAccess {
  /// لم يُمنح بعد، ويمكن طلبه من داخل التطبيق.
  undecided,
  granted,

  /// مرفوض نهائياً — لا يُفتح إلا من إعدادات الجهاز.
  denied,

  /// الإذن ممنوح لكن خدمة الموقع بالجهاز مطفأة.
  serviceDisabled,
}

class LocationSnapshot extends Equatable {
  final LocationAccess access;

  /// null لو لا إذن، أو تعذّرت قراءة الموقع رغم الإذن.
  final GeoPoint? point;

  /// اسم البلدة من geocoding العكسي — تحسين عرض فقط، قد يكون null.
  final String? placeName;

  const LocationSnapshot({required this.access, this.point, this.placeName});

  @override
  List<Object?> get props => [access, point, placeName];
}
