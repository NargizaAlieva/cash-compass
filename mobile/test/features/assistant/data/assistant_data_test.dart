import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/assistant/data/datasources/assistant_remote_data_source.dart';
import 'package:cash_compass/features/assistant/data/models/assistant_models.dart';
import 'package:cash_compass/features/assistant/data/repositories/assistant_repository_impl.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockRemoteDataSource extends Mock implements AssistantRemoteDataSource {}

void main() {
  test('the suggestion JSON becomes the entity', () {
    const json = {
      'kind': 'expense',
      'amount': 180,
      'date': '2026-12-04',
      'category_id': 1,
      'note': 'coffee',
      'source': 'claude',
    };
    expect(TransactionSuggestionModel(json).toEntity(), coffee);
  });

  test('a suggestion without an amount keeps it empty', () {
    const json = {
      'kind': 'income',
      'amount': null,
      'date': '2026-12-04',
      'category_id': null,
      'note': 'gift',
      'source': 'rules',
    };
    final suggestion = TransactionSuggestionModel(json).toEntity();
    expect(suggestion.amount, isNull);
    expect(suggestion.kind, TransactionKind.income);
    expect(suggestion.source, AssistantSource.rules);
  });

  test('advice and categories JSON become entities', () {
    expect(
      const MonthAdviceModel({
        'month': '2026-12',
        'summary': 'In 2026-12 you spent 9280 som and got 8000 som.',
        'tips': ['Most of the money went to Food: 44% of all spending.'],
        'source': 'rules',
      }).toEntity(),
      decemberAdvice,
    );
    expect(
      const CategorySuggestionsModel({
        'category_ids': [3, null],
        'source': 'claude',
      }).toEntity(),
      const CategorySuggestions(
        categoryIds: [3, null],
        source: AssistantSource.claude,
      ),
    );
  });

  group('AssistantRepositoryImpl', () {
    late MockRemoteDataSource remote;
    late AssistantRepositoryImpl repository;

    setUp(() {
      remote = MockRemoteDataSource();
      repository = AssistantRepositoryImpl(remote);
    });

    test('sends the kind by name', () async {
      when(() => remote.suggestCategories('income', ['Stipend'])).thenAnswer(
        (_) async => const CategorySuggestionsModel({
          'category_ids': [11],
          'source': 'rules',
        }),
      );

      final result = await repository.suggestCategories(
        kind: TransactionKind.income,
        notes: ['Stipend'],
      );

      expect(result.getRight().toNullable()!.categoryIds, [11]);
    });

    test('no connection becomes NetworkFailure', () async {
      when(() => remote.getMonthAdvice('2026-12'))
          .thenThrow(const NetworkException('No internet connection'));

      final result = await repository.getMonthAdvice('2026-12');

      expect(
        result,
        const Left<Failure, MonthAdvice>(
          NetworkFailure('No internet connection'),
        ),
      );
    });
  });
}
