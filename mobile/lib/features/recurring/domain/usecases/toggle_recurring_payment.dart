import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/recurring/domain/repositories/recurring_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class ToggleRecurringParams extends Equatable {
  const ToggleRecurringParams({required this.id, required this.isActive});

  final int id;
  final bool isActive;

  @override
  List<Object?> get props => [id, isActive];
}

class ToggleRecurringPayment extends UseCase<Unit, ToggleRecurringParams> {
  const ToggleRecurringPayment(this._repository);

  final RecurringRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ToggleRecurringParams params) =>
      _repository.setActive(params.id, isActive: params.isActive);
}
