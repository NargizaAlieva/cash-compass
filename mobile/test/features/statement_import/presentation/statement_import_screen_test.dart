import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/domain/usecases/suggest_categories.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/statement_import/domain/entities/statement.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/confirm_import.dart';
import 'package:cash_compass/features/statement_import/domain/usecases/preview_statement.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:cash_compass/features/statement_import/presentation/pages/statement_import_screen.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../fixtures.dart';

class MockPreviewStatement extends Mock implements PreviewStatement {}

class MockConfirmImport extends Mock implements ConfirmImport {}

class MockSuggestCategories extends Mock implements SuggestCategories {}

class MockTransactionsBloc
    extends MockBloc<TransactionsEvent, TransactionsState>
    implements TransactionsBloc {}

const card = Account(
  id: 1,
  name: 'MBank',
  type: AccountType.card,
  currency: 'KGS',
  balance: 1000,
);

const categories = [
  Category(
    id: 1,
    name: 'Food',
    kind: CategoryKind.expense,
    icon: '',
    color: '',
  ),
  Category(
    id: 5,
    name: 'Other',
    kind: CategoryKind.expense,
    icon: '',
    color: '',
  ),
  Category(
    id: 11,
    name: 'Stipend',
    kind: CategoryKind.income,
    icon: '',
    color: '',
  ),
];

void main() {
  late MockPreviewStatement previewStatement;
  late MockConfirmImport confirmImport;
  late MockSuggestCategories suggestCategories;
  late MockTransactionsBloc transactionsBloc;

  setUpAll(() {
    registerFallbackValue(
      const PreviewStatementParams(accountId: 1, file: csvFile),
    );
    registerFallbackValue(const ConfirmImportParams(accountId: 1, rows: []));
    registerFallbackValue(const TransactionsImported());
    registerFallbackValue(
      const SuggestCategoriesParams(kind: TransactionKind.expense, notes: []),
    );
  });

  setUp(() {
    previewStatement = MockPreviewStatement();
    confirmImport = MockConfirmImport();
    suggestCategories = MockSuggestCategories();
    transactionsBloc = MockTransactionsBloc();
    when(() => transactionsBloc.state).thenReturn(const TransactionsState());
    when(() => previewStatement(any())).thenAnswer((_) async => Right(preview));
    when(() => confirmImport(any())).thenAnswer((_) async => const Right(2));
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('History')),
          routes: [
            GoRoute(
              path: 'import',
              builder: (context, state) => BlocProvider(
                create: (_) => StatementImportBloc(
                  previewStatement: previewStatement,
                  confirmImport: confirmImport,
                  suggestCategories: suggestCategories,
                ),
                child: StatementImportScreen(
                  accounts: const [card],
                  categories: categories,
                  pickFile: () async => csvFile,
                ),
              ),
            ),
          ],
        ),
      ],
    );
    await tester.pumpWidget(
      BlocProvider<TransactionsBloc>.value(
        value: transactionsBloc,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    router.push('/import');
    await tester.pumpAndSettle();
  }

  testWidgets('the rows of the file are shown with their categories', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Choose CSV file'));
    await tester.pumpAndSettle();

    expect(find.text('Glovo order'), findsOneWidget);
    expect(find.textContaining('· possible duplicate'), findsOneWidget);
    expect(find.text('Choose a category'), findsOneWidget);
    expect(find.textContaining('Import 2 of 3'), findsOneWidget);
  });

  testWidgets('after the import the history reloads and the screen closes', (
    tester,
  ) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Choose CSV file'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Choose a category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other').last);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Import 2 of 3'));
    await tester.pumpAndSettle();

    final params =
        verify(() => confirmImport(captureAny())).captured.single
            as ConfirmImportParams;
    expect(params.rows.map((StatementRow row) => row.categoryId), [1, 5]);
    verify(() => transactionsBloc.add(const TransactionsImported())).called(1);
    expect(find.text('Imported 2 transactions'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('rows without a category can be filled by the assistant', (
    tester,
  ) async {
    when(() => suggestCategories(any())).thenAnswer(
      (_) async => const Right(
        CategorySuggestions(categoryIds: [5], source: AssistantSource.claude),
      ),
    );
    await pumpScreen(tester);
    await tester.tap(find.text('Choose CSV file'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Suggest categories'));
    await tester.pumpAndSettle();

    final asked = verify(() => suggestCategories(captureAny())).captured;
    expect(asked, [
      const SuggestCategoriesParams(
        kind: TransactionKind.expense,
        notes: ['Unknown shop'],
      ),
    ]);
    expect(find.text('Choose a category'), findsNothing);
    expect(find.text('Suggest categories'), findsNothing);
    expect(find.text('by AI'), findsOneWidget);
  });
}
