import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetRecurringPayments extends UseCase<RecurringSummary, NoParams> {
  const GetRecurringPayments(this._repository);

  final RecurringRepository _repository;

  @override
  Future<Either<Failure, RecurringSummary>> call(NoParams params) =>
      _repository.getPayments();
}
