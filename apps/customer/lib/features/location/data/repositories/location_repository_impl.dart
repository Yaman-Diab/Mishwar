import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/location_snapshot.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/device_location_datasource.dart';

@LazySingleton(as: LocationRepository)
class LocationRepositoryImpl implements LocationRepository {
  final DeviceLocationDataSource _dataSource;

  const LocationRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, LocationSnapshot>> getLocation({
    required bool requestPermission,
    required String localeCode,
  }) async {
    try {
      final access = await _dataSource.access(request: requestPermission);
      if (access != LocationAccess.granted) {
        return Right(LocationSnapshot(access: access));
      }
      final point = await _dataSource.currentPosition();
      final placeName = point == null ? null : await _dataSource.placeName(point, localeCode);
      return Right(LocationSnapshot(access: access, point: point, placeName: placeName));
    } catch (e, st) {
      // منصة بلا دعم للإضافة (MissingPluginException) أو طلب إذن متزامن.
      appLogger.e('getLocation failed', error: e, stackTrace: st);
      return const Left(ServerFailure('location_error_generic'));
    }
  }

  @override
  Future<Either<Failure, void>> openSettings(LocationAccess access) async {
    try {
      await _dataSource.openSettings(access);
      return const Right(null);
    } catch (e, st) {
      appLogger.e('openSettings failed', error: e, stackTrace: st);
      return const Left(ServerFailure('location_error_generic'));
    }
  }
}
