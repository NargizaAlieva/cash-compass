import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/recurring/data/datasources/recurring_remote_data_source.dart';
import 'package:cash_compass/features/recurring/data/models/recurring_payment_model.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:fpdart/fpdart.dart';

class RecurringRepositoryImpl implements RecurringRepository {
  const RecurringRepositoryImpl(this._remote);

  final RecurringRemoteDataSource _remote;

  @override
  Future<Either<Failure, RecurringSummary>> getPayments() =>
      guardApiCall(() async => (await _remote.getPayments()).toEntity());

  @override
  Future<Either<Failure, Unit>> addPayment(RecurringDraft draft) =>
      guardApiCall(() async {
        await _remote.addPayment(recurringDraftToJson(draft));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> updatePayment(int id, RecurringDraft draft) =>
      guardApiCall(() async {
        await _remote.updatePayment(id, recurringDraftToJson(draft));
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> setActive(int id, {required bool isActive}) =>
      guardApiCall(() async {
        await _remote.updatePayment(id, {'is_active': isActive});
        return unit;
      });

  @override
  Future<Either<Failure, Unit>> deletePayment(int id) => guardApiCall(() async {
    await _remote.deletePayment(id);
    return unit;
  });
}
