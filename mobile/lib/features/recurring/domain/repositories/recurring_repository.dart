import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:fpdart/fpdart.dart';

abstract class RecurringRepository {
  Future<Either<Failure, RecurringSummary>> getPayments();

  Future<Either<Failure, Unit>> addPayment(RecurringDraft draft);

  Future<Either<Failure, Unit>> updatePayment(int id, RecurringDraft draft);

  Future<Either<Failure, Unit>> setActive(int id, {required bool isActive});

  Future<Either<Failure, Unit>> deletePayment(int id);
}
