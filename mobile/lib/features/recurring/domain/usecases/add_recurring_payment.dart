import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:cash_compass/features/recurring/domain/usecases/recurring_rules.dart';
import 'package:fpdart/fpdart.dart';

class AddRecurringPayment extends UseCase<Unit, RecurringDraft> {
  const AddRecurringPayment(this._repository);

  final RecurringRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(RecurringDraft draft) async {
    switch (checkRecurring(draft)) {
      case Left(value: final failure):
        return Left(failure);
      case Right(value: final checked):
        return _repository.addPayment(checked);
    }
  }
}
