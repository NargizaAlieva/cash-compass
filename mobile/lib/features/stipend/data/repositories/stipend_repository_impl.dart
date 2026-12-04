import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/stipend/data/datasources/stipend_remote_data_source.dart';
import 'package:cash_compass/features/stipend/domain/entities/stipend_allowance.dart';
import 'package:cash_compass/features/stipend/domain/repositories/stipend_repository.dart';
import 'package:fpdart/fpdart.dart';

class StipendRepositoryImpl implements StipendRepository {
  const StipendRepositoryImpl(this._remote);

  final StipendRemoteDataSource _remote;

  @override
  Future<Either<Failure, StipendAllowance>> getAllowance() =>
      guardApiCall(() async => (await _remote.getAllowance()).toEntity());
}
