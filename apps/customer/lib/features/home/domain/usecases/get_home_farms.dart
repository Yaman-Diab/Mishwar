import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../entities/home_farm.dart';
import '../repositories/home_repository.dart';

@injectable
class GetHomeFarms implements UseCase<List<HomeFarm>, String> {
  final HomeRepository _repository;

  const GetHomeFarms(this._repository);

  /// [params] رمز اللغة الحالية.
  @override
  Future<Either<Failure, List<HomeFarm>>> call(String params) => _repository.getFarms(params);
}
