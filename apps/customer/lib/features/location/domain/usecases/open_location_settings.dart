import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../entities/location_snapshot.dart';
import '../repositories/location_repository.dart';

@injectable
class OpenLocationSettings implements UseCase<void, LocationAccess> {
  final LocationRepository _repository;

  const OpenLocationSettings(this._repository);

  @override
  Future<Either<Failure, void>> call(LocationAccess params) {
    return _repository.openSettings(params);
  }
}
