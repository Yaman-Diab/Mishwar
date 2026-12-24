import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:mashwar_core/mashwar_core.dart';

import '../../domain/entities/home_farm.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_demo_datasource.dart';

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  final HomeDemoDataSource _dataSource;

  const HomeRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<HomeFarm>>> getFarms(String localeCode) async {
    return Right(_dataSource.getFarms(localeCode));
  }
}
