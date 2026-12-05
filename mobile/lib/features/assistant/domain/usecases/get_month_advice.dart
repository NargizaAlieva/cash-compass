import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetMonthAdvice extends UseCase<MonthAdvice, DateTime> {
  const GetMonthAdvice(this._repository);

  final AssistantRepository _repository;

  @override
  Future<Either<Failure, MonthAdvice>> call(DateTime month) =>
      _repository.getMonthAdvice(monthKey(month));
}

String monthKey(DateTime month) =>
    '${month.year}-${month.month.toString().padLeft(2, '0')}';
