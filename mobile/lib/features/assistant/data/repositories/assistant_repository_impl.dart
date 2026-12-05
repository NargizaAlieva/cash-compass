import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/error/guard.dart';
import 'package:cash_compass/features/assistant/data/datasources/assistant_remote_data_source.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:fpdart/fpdart.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  const AssistantRepositoryImpl(this._remote);

  final AssistantRemoteDataSource _remote;

  @override
  Future<Either<Failure, TransactionSuggestion>> suggestTransaction(
    String text,
  ) => guardApiCall(() async {
    final model = await _remote.suggestTransaction(text);
    return model.toEntity();
  });

  @override
  Future<Either<Failure, MonthAdvice>> getMonthAdvice(String month) =>
      guardApiCall(() async {
        final model = await _remote.getMonthAdvice(month);
        return model.toEntity();
      });

  @override
  Future<Either<Failure, CategorySuggestions>> suggestCategories({
    required TransactionKind kind,
    required List<String> notes,
  }) => guardApiCall(() async {
    final model = await _remote.suggestCategories(kind.name, notes);
    return model.toEntity();
  });
}
