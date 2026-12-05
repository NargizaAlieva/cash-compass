import 'package:cash_compass/core/domain/rules.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:cash_compass/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class StipendSettingsParams extends Equatable {
  const StipendSettingsParams({required this.stipendDay, this.stipendAmount});

  final int stipendDay;

  final double? stipendAmount;

  @override
  List<Object?> get props => [stipendDay, stipendAmount];
}

class UpdateStipendSettings extends UseCase<User, StipendSettingsParams> {
  const UpdateStipendSettings(this._repository);

  final AuthRepository _repository;

  @override
  Future<Either<Failure, User>> call(StipendSettingsParams params) async {
    if (params.stipendDay < 1 || params.stipendDay > 31) {
      return const Left(ValidationFailure('Choose a day from 1 to 31'));
    }
    final amount = params.stipendAmount;
    if (amount != null && (amount < 0 || amount > maxAmount)) {
      return const Left(ValidationFailure('Enter a stipend from 0'));
    }
    final notCents = amount == null ? null : checkCents(amount);
    if (notCents != null) {
      return Left(notCents);
    }
    return _repository.updateStipendSettings(
      stipendDay: params.stipendDay,
      stipendAmount: amount,
    );
  }
}
