import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:fpdart/fpdart.dart';

abstract class AssistantRepository {
  Future<Either<Failure, TransactionSuggestion>> suggestTransaction(
    String text,
  );

  Future<Either<Failure, MonthAdvice>> getMonthAdvice(String month);

  Future<Either<Failure, CategorySuggestions>> suggestCategories({
    required TransactionKind kind,
    required List<String> notes,
  });
}
