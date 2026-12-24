import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../entities/location_snapshot.dart';
import '../repositories/location_repository.dart';

@injectable
class GetLocation implements UseCase<LocationSnapshot, GetLocationParams> {
  final LocationRepository _repository;

  const GetLocation(this._repository);

  @override
  Future<Either<Failure, LocationSnapshot>> call(GetLocationParams params) {
    return _repository.getLocation(
      requestPermission: params.requestPermission,
      localeCode: params.localeCode,
    );
  }
}

class GetLocationParams extends Equatable {
  final bool requestPermission;
  final String localeCode;

  const GetLocationParams({required this.requestPermission, required this.localeCode});

  @override
  List<Object?> get props => [requestPermission, localeCode];
}
