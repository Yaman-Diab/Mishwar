import 'package:dartz/dartz.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../entities/location_snapshot.dart';

abstract class LocationRepository {
  /// [requestPermission] = false يفحص بصمت دون إظهار نافذة النظام.
  Future<Either<Failure, LocationSnapshot>> getLocation({
    required bool requestPermission,
    required String localeCode,
  });

  Future<Either<Failure, void>> openSettings(LocationAccess access);
}
