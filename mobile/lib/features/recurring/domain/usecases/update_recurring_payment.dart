import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/recurring/domain/entities/recurring_payment.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:cash_compass/features/recurring/domain/usecases/recurring_rules.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class UpdateRecurringParams extends Equatable {
  const UpdateRecurringParams(this.id, this.draft);

  final int id;
  final RecurringDraft draft;

  @override
  List<Object?> get props => [id, draft];
}

class UpdateRecurringPayment extends UseCase<Unit, UpdateRecurringParams> {
  const UpdateRecurringPayment(this._repository);

  final RecurringRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateRecurringParams params) async {
    switch (checkRecurring(params.draft)) {
      case Left(value: final failure):
        return Left(failure);
      case Right(value: final checked):
        return _repository.updatePayment(params.id, checked);
    }
  }
}
