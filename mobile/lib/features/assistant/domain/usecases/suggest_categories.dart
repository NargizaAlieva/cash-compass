import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

const maxNotesPerRequest = 100;

class SuggestCategoriesParams extends Equatable {
  const SuggestCategoriesParams({required this.kind, required this.notes});

  final TransactionKind kind;
  final List<String> notes;

  @override
  List<Object?> get props => [kind, notes];
}

class SuggestCategories
    extends UseCase<CategorySuggestions, SuggestCategoriesParams> {
  const SuggestCategories(this._repository);

  final AssistantRepository _repository;

  @override
  Future<Either<Failure, CategorySuggestions>> call(
    SuggestCategoriesParams params,
  ) async {
    if (params.kind == TransactionKind.transfer) {
      return const Left(ValidationFailure('Transfers have no category'));
    }
    if (params.notes.isEmpty) {
      return const Left(ValidationFailure('Nothing to categorize'));
    }
    if (params.notes.length > maxNotesPerRequest) {
      return const Left(
        ValidationFailure('At most $maxNotesPerRequest rows at a time'),
      );
    }
    return _repository.suggestCategories(
      kind: params.kind,
      notes: params.notes,
    );
  }
}
