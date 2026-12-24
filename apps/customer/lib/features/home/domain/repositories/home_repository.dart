import 'package:dartz/dartz.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../entities/home_farm.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<HomeFarm>>> getFarms(String localeCode);
}
