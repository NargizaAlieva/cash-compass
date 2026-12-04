import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:fpdart/fpdart.dart';

class DeleteRecurringPayment extends UseCase<Unit, int> {
  const DeleteRecurringPayment(this._repository);

  final RecurringRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(int id) => _repository.deletePayment(id);
}
