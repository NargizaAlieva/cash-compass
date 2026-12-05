import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:fpdart/fpdart.dart';

const maxPhraseLength = 200;

class SuggestTransaction extends UseCase<TransactionSuggestion, String> {
  const SuggestTransaction(this._repository);

  final AssistantRepository _repository;

  @override
  Future<Either<Failure, TransactionSuggestion>> call(String text) async {
    final phrase = text.trim();
    if (phrase.isEmpty) {
      return const Left(
        ValidationFailure('Write what you spent, e.g. "coffee 180 yesterday"'),
      );
    }
    if (phrase.length > maxPhraseLength) {
      return const Left(
        ValidationFailure('Too long: at most $maxPhraseLength characters'),
      );
    }
    return _repository.suggestTransaction(phrase);
  }
}
