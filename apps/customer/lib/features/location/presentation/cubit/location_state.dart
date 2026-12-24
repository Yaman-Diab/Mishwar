import 'package:equatable/equatable.dart';

import '../../domain/entities/geo_point.dart';
import '../../domain/entities/location_snapshot.dart';
import '../../domain/services/region_catalog.dart';

class LocationState extends Equatable {
  /// null = لم يكتمل أول فحص بعد.
  final LocationAccess? access;
  final GeoPoint? point;
  final String? placeName;
  final bool locating;

  /// المستخدم ردّ على نافذة التطبيق ("فعّل" أو "مش هلق") بهذه الجلسة.
  final bool promptDismissed;

  const LocationState({
    this.access,
    this.point,
    this.placeName,
    this.locating = false,
    this.promptDismissed = false,
  });

  bool get shouldPrompt => access == LocationAccess.undecided && !promptDismissed;

  bool get isFromUser => point != null;

  /// النقطة التي تُحسب منها كل المسافات بالتطبيق.
  GeoPoint get anchor => point ?? RegionCatalog.damascus;

  LocationState copyWith({bool? locating, bool? promptDismissed}) {
    return LocationState(
      access: access,
      point: point,
      placeName: placeName,
      locating: locating ?? this.locating,
      promptDismissed: promptDismissed ?? this.promptDismissed,
    );
  }

  @override
  List<Object?> get props => [access, point, placeName, locating, promptDismissed];
}
