import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/stipend/domain/entities/stipend_allowance.dart';
import 'package:cash_compass/features/stipend/domain/repositories/stipend_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetStipendAllowance extends UseCase<StipendAllowance, NoParams> {
  const GetStipendAllowance(this._repository);

  final StipendRepository _repository;

  @override
  Future<Either<Failure, StipendAllowance>> call(NoParams params) =>
      _repository.getAllowance();
}
