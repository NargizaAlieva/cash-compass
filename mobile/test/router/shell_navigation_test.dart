import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/accounts/presentation/bloc/accounts_bloc.dart';
import 'package:cash_compass/features/analytics/presentation/bloc/analytics_bloc.dart';
import 'package:cash_compass/features/assistant/domain/entities/assistant.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/month_advice_bloc.dart';
import 'package:cash_compass/features/assistant/presentation/bloc/quick_add_bloc.dart';
import 'package:cash_compass/features/auth/domain/entities/user.dart';
import 'package:cash_compass/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:cash_compass/features/auth/presentation/pages/auth_screen.dart';
import 'package:cash_compass/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:cash_compass/features/categories/domain/entities/category.dart';
import 'package:cash_compass/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:cash_compass/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:cash_compass/features/recurring/presentation/bloc/recurring_bloc.dart';
import 'package:cash_compass/features/statement_import/presentation/bloc/statement_import_bloc.dart';
import 'package:cash_compass/features/stipend/presentation/bloc/stipend_bloc.dart';
import 'package:cash_compass/features/transactions/domain/entities/transaction.dart';
import 'package:cash_compass/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:cash_compass/injection_container.dart';
import 'package:cash_compass/router/app_router.dart';
import 'package:cash_compass/router/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class MockAccountsBloc extends MockBloc<AccountsEvent, AccountsState>
    implements AccountsBloc {}

class MockCategoriesBloc extends MockBloc<CategoriesEvent, CategoriesState>
    implements CategoriesBloc {}

class MockTransactionsBloc
    extends MockBloc<TransactionsEvent, TransactionsState>
    implements TransactionsBloc {}

class MockBudgetsBloc extends MockBloc<BudgetsEvent, BudgetsState>
    implements BudgetsBloc {}

class MockAnalyticsBloc extends MockBloc<AnalyticsEvent, AnalyticsState>
    implements AnalyticsBloc {}

class MockStipendBloc extends MockBloc<StipendEvent, StipendState>
    implements StipendBloc {}

class MockRecurringBloc extends MockBloc<RecurringEvent, RecurringState>
    implements RecurringBloc {}

class MockGoalsBloc extends MockBloc<GoalsEvent, GoalsState>
    implements GoalsBloc {}

class MockStatementImportBloc
    extends MockBloc<StatementImportEvent, StatementImportState>
    implements StatementImportBloc {}

class MockQuickAddBloc extends MockBloc<QuickAddEvent, QuickAddState>
    implements QuickAddBloc {}

class MockMonthAdviceBloc extends MockBloc<MonthAdviceEvent, MonthAdviceState>
    implements MonthAdviceBloc {}

const aizada = User(id: 2, email: 'aizada@cashcompass.app', name: 'Aizada');

const card = Account(
  id: 1,
  name: 'Optima card',
  type: AccountType.card,
  currency: 'KGS',
  balance: 38500,
);

const food = Category(
  id: 1,
  name: 'Food',
  kind: CategoryKind.expense,
  icon: 'restaurant',
  color: '#E57373',
);

final lunch = Transaction(
  id: 1,
  kind: TransactionKind.expense,
  amount: 250,
  accountId: 1,
  categoryId: 1,
  date: DateTime(2026, 12, 3),
  note: 'Lunch',
);

void main() {
  late MockAuthBloc authBloc;
  late StreamController<AuthState> authStates;
  late MockAccountsBloc accountsBloc;
  late GoRouter router;
  late MockQuickAddBloc quickAddBloc;

  setUp(() async {
    await sl.reset();
    authBloc = MockAuthBloc();
    authStates = StreamController<AuthState>();
    whenListen(
      authBloc,
      authStates.stream,
      initialState: const AuthState.authenticated(aizada),
    );

    accountsBloc = MockAccountsBloc();
    when(() => accountsBloc.state).thenReturn(
      const AccountsState(status: AccountsStatus.success, accounts: [card]),
    );
    sl.registerFactory<AccountsBloc>(() => accountsBloc);
    sl.registerFactory<CategoriesBloc>(() {
      final bloc = MockCategoriesBloc();
      when(() => bloc.state).thenReturn(
        const CategoriesState(
          status: CategoriesStatus.success,
          categories: [food],
        ),
      );
      return bloc;
    });
    sl.registerFactory<TransactionsBloc>(() {
      final bloc = MockTransactionsBloc();
      when(() => bloc.state).thenReturn(
        TransactionsState(
          status: TransactionsStatus.success,
          transactions: [lunch],
        ),
      );
      return bloc;
    });
    sl.registerFactory<BudgetsBloc>(() {
      final bloc = MockBudgetsBloc();
      when(() => bloc.state).thenReturn(const BudgetsState());
      return bloc;
    });
    sl.registerFactory<AnalyticsBloc>(() {
      final bloc = MockAnalyticsBloc();
      when(() => bloc.state)
          .thenReturn(AnalyticsState(month: DateTime(2026, 12)));
      return bloc;
    });
    sl.registerFactory<StipendBloc>(() {
      final bloc = MockStipendBloc();
      when(() => bloc.state).thenReturn(const StipendState());
      return bloc;
    });
    sl.registerFactory<RecurringBloc>(() {
      final bloc = MockRecurringBloc();
      when(() => bloc.state).thenReturn(const RecurringState());
      return bloc;
    });
    sl.registerFactory<GoalsBloc>(() {
      final bloc = MockGoalsBloc();
      when(() => bloc.state).thenReturn(const GoalsState());
      return bloc;
    });

    sl.registerFactory<StatementImportBloc>(() {
      final bloc = MockStatementImportBloc();
      when(() => bloc.state).thenReturn(const StatementImportState());
      return bloc;
    });

    quickAddBloc = MockQuickAddBloc();
    when(() => quickAddBloc.state).thenReturn(const QuickAddState());
    sl.registerFactory<QuickAddBloc>(() => quickAddBloc);
    sl.registerFactory<MonthAdviceBloc>(() {
      final bloc = MockMonthAdviceBloc();
      when(() => bloc.state).thenReturn(const MonthAdviceState());
      return bloc;
    });

    router = createRouter(authBloc);
  });

  tearDown(() async {
    router.dispose();
    await authStates.close();
    await sl.reset();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a logged-in user lands on Home with five tabs', (tester) async {
    await pumpApp(tester);

    expect(router.state.matchedLocation, AppRoutes.home);
    expect(find.text('Hello, Aizada!'), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
  });

  testWidgets('a tab of the bottom bar opens its screen', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, AppRoutes.history);
    expect(find.text('Transactions'), findsOneWidget);
  });

  testWidgets('a form opens inside the tab and hides the bottom bar', (
    tester,
  ) async {
    await pumpApp(tester);

    router.go(AppRoutes.transaction('home'));
    await tester.pumpAndSettle();

    expect(find.text('New transaction'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('History opens the statement import without the bottom bar', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Import statement'));
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, AppRoutes.statementImport);
    expect(find.text('Choose CSV file'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('an id in the path opens that transaction for editing', (
    tester,
  ) async {
    await pumpApp(tester);

    router.go(AppRoutes.transaction('history', id: lunch.id));
    await tester.pumpAndSettle();

    expect(find.text('Edit transaction'), findsOneWidget);
  });

  testWidgets('an unknown id shows "not found" instead of an empty form', (
    tester,
  ) async {
    await pumpApp(tester);

    router.go(AppRoutes.transaction('home', id: 99));
    await tester.pumpAndSettle();

    expect(find.text('This transaction was not found'), findsOneWidget);
  });

  testWidgets('without accounts a form path explains what to do first', (
    tester,
  ) async {
    when(() => accountsBloc.state)
        .thenReturn(const AccountsState(status: AccountsStatus.success));
    await pumpApp(tester);

    router.go(AppRoutes.transaction('home'));
    await tester.pumpAndSettle();

    expect(find.text('Add an account first'), findsOneWidget);
  });

  testWidgets('logout leads to the login screen and closes the Blocs', (
    tester,
  ) async {
    await pumpApp(tester);

    authStates.add(const AuthState.unauthenticated());
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    verify(() => accountsBloc.close()).called(1);
  });

  testWidgets('quick add opens the form filled with the suggestion', (
    tester,
  ) async {
    final suggestion = TransactionSuggestion(
      kind: TransactionKind.expense,
      amount: 180,
      date: DateTime(2026, 12, 4),
      categoryId: food.id,
      note: 'coffee',
      source: AssistantSource.rules,
    );
    whenListen(
      quickAddBloc,
      Stream.value(
        QuickAddState(status: QuickAddStatus.ready, suggestion: suggestion),
      ),
      initialState: const QuickAddState(),
    );
    await pumpApp(tester);
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Quick add'));
    await tester.pumpAndSettle();

    expect(router.state.matchedLocation, AppRoutes.transaction('history'));
    expect(find.text('New transaction'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '180'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'coffee'), findsOneWidget);
    final foodChip = find.widgetWithText(ChoiceChip, 'Food');
    expect(tester.widget<ChoiceChip>(foodChip).selected, isTrue);
    expect(
      find.text('Filled by simple rules: check it and tap Save'),
      findsOneWidget,
    );
  });
}
