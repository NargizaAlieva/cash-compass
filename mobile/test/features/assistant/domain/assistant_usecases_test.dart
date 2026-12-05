import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/repositories/assistant_repository.dart';
import 'package:cash_compass/features/assistant/domain/usecases/get_month_advice.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_categories.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_transaction.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction_prefill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockAssistantRepository extends Mock implements AssistantRepository {}

void main() {
  late MockAssistantRepository repository;

  setUp(() => repository = MockAssistantRepository());

  group('SuggestTransaction', () {
    test('sends the phrase without the spaces around it', () async {
      when(() => repository.suggestTransaction('coffee 180'))
          .thenAnswer((_) async => Right(coffee));

      final result = await SuggestTransaction(repository)('  coffee 180 ');

      expect(result, Right<Failure, TransactionSuggestion>(coffee));
    });

    test('an empty or too long phrase is not sent', () async {
      final useCase = SuggestTransaction(repository);

      expect((await useCase('   ')).isLeft(), isTrue);
      expect((await useCase('a' * (maxPhraseLength + 1))).isLeft(), isTrue);
      verifyZeroInteractions(repository);
    });
  });

  test('GetMonthAdvice asks for the month as yyyy-MM', () async {
    when(() => repository.getMonthAdvice('2026-03'))
        .thenAnswer((_) async => const Right(decemberAdvice));

    final result = await GetMonthAdvice(repository)(DateTime(2026, 3, 15));

    expect(result, const Right<Failure, MonthAdvice>(decemberAdvice));
  });

  group('SuggestCategories', () {
    test('rejects transfers, no notes and too many notes', () async {
      final useCase = SuggestCategories(repository);

      Future<bool> fails(TransactionKind kind, int count) async =>
          (await useCase(
            SuggestCategoriesParams(
              kind: kind,
              notes: List.filled(count, 'Glovo'),
            ),
          )).isLeft();

      expect(await fails(TransactionKind.transfer, 1), isTrue);
      expect(await fails(TransactionKind.expense, 0), isTrue);
      expect(
        await fails(TransactionKind.expense, maxNotesPerRequest + 1),
        isTrue,
      );
      verifyZeroInteractions(repository);
    });

    test('passes the notes to the repository', () async {
      const answer = CategorySuggestions(
        categoryIds: [3],
        source: AssistantSource.claude,
      );
      when(
        () => repository.suggestCategories(
          kind: TransactionKind.expense,
          notes: ['Yandex Go'],
        ),
      ).thenAnswer((_) async => const Right(answer));

      final result = await SuggestCategories(repository)(
        const SuggestCategoriesParams(
          kind: TransactionKind.expense,
          notes: ['Yandex Go'],
        ),
      );

      expect(result, const Right<Failure, CategorySuggestions>(answer));
    });
  });

  test('a suggestion becomes a prefill for the form', () {
    expect(
      coffee.toPrefill(),
      TransactionPrefill(
        kind: TransactionKind.expense,
        date: DateTime(2026, 12, 4),
        amount: 180,
        categoryId: 1,
        note: 'coffee',
      ),
    );
  });
}
