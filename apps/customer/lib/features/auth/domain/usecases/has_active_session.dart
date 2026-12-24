import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../repositories/auth_repository.dart';

@injectable
class HasActiveSession implements UseCase<bool, NoParams> {
  final AuthRepository _repository;

  const HasActiveSession(this._repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) => _repository.hasActiveSession();
}
