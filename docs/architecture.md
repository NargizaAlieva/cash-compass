# Architecture: moving to Clean Architecture

This file is the agreement for the refactoring. Every stage follows these rules,
so all features end up looking the same.

## The dependency rule

```
presentation  ──►  domain  ◄──  data
(Bloc, screens)    (entities,     (models, API,
                    interfaces,    database)
                    use cases)
```

Dependencies point **inwards only**. The domain is plain Dart (or plain Python
on the server) and knows nothing about Flutter, Dio, JSON, FastAPI or SQLAlchemy.
The data layer *implements* the interfaces the domain declares, so the domain
never depends on it.

## Mobile app

### One feature

```
lib/features/<feature>/
├── domain/
│   ├── entities/        plain classes (Equatable), no fromJson / toJson
│   ├── repositories/    abstract classes = interfaces
│   └── usecases/        one class per action, with a call() method
├── data/
│   ├── models/          <Name>Model: fromJson / toJson / toEntity()
│   ├── datasources/     <Feature>RemoteDataSource (ApiClient),
│   │                    <Feature>LocalDataSource (secure storage), if needed
│   └── repositories/    <Feature>RepositoryImpl implements the interface
└── presentation/
    ├── bloc/            Bloc, events, states
    ├── pages/           whole screens
    └── widgets/         parts of screens
```

`home/`, `profile/` and `shell/` only put other features together on screen, so
they have a `presentation/` folder and nothing else.

### Shared code

```
lib/core/
├── domain/              entities used by several features (if any appear)
├── error/
│   ├── exceptions.dart  thrown by the data layer: ServerException,
│   │                    NetworkException, UnauthorizedException
│   ├── failures.dart    returned to the domain: ServerFailure, NetworkFailure,
│   │                    UnauthorizedFailure, ValidationFailure
│   └── guard.dart       guardApiCall(): exception → Left(failure), for RepositoryImpl
├── domain/rules.dart    checkName(), checkPositiveAmount(): rules of several features
├── usecase/usecase.dart abstract UseCase<T, Params> and NoParams
├── network/             ApiClient (Dio + JWT)
├── storage/             TokenStorage
├── ui/                  shared widgets and formatters
└── config.dart
lib/router/
├── app_routes.dart      every path in one place + authRedirect()
└── app_router.dart      the GoRouter: routes, tabs, redirect
lib/injection_container.dart   the only place that knows the *Impl classes
```

### Navigation (GoRouter)

- `MaterialApp.router` with one `GoRouter`, built in `app.dart` from the
  `AuthBloc`. The router listens to the Bloc, so logging in or out moves the
  user by itself: `authRedirect()` sends everyone to `/splash` while the token
  is checked, to `/login` without a login, and from `/login` to `/home` after it.
- The five tabs are a `StatefulShellRoute.indexedStack`: each tab keeps its own
  back stack, and `MainShell` (the shell) creates the Blocs of the logged-in
  user. A screen opened from a tab is a child route of that tab
  (`/home/accounts`, `/profile/goals`), so it reads the same Blocs without
  passing them by hand; the bottom navigation shows only on the tabs.
- Forms are routes with an id: `/history/transaction/42`,
  `/profile/recurring/new`. They return their result with `context.pop(result)`
  to the screen that opened them with `await context.push(...)`.
- Screens never build routes by hand: paths come from `AppRoutes`.
- `lib/router/` is not in `core/`: it knows every screen, so, like
  `injection_container.dart`, it sits at the top and puts the app together.

### Who may import what

| Layer | May import | Must never import |
|---|---|---|
| `domain/` | `fpdart`, `equatable`, `core/domain`, `core/error/failures.dart`, `core/usecase/`, the **domain** of other features | `flutter`, `dio`, `dart:convert`, any `data/` or `presentation/` |
| `data/` | its own `domain/`, `core/network`, `core/storage`, `core/error` | `presentation/`, `flutter_bloc` |
| `presentation/` | the `domain/` of any feature (entities, use cases), `flutter`, `flutter_bloc`, `fpdart`, `core/ui` | any `data/`, `core/network`, `dio` |
| `injection_container.dart`, `main.dart` | everything | — |

A test in stage 8 checks the first row automatically.

**Why `equatable` and `fpdart` are allowed in the domain.** The rule protects
the domain from frameworks and from the outside world (UI, network, database).
Both packages are plain Dart with no Flutter and no I/O: they only add value
equality and the `Either` type, the same way the Dart core library adds `List`.

### Between features

- The domain of one feature may use the **domain** of another feature (an entity
  or a use case), never its `data/` or `presentation/`.
- An entity that several features need, and that belongs to none of them, moves
  to `core/domain/`.
- Features talk at run time only through Bloc listeners in `MainShell`, as now.

Example: "What if I spend less?" needs the goals and a monthly spending amount.
The rule is about goals, so the use case lives in `goals/domain/usecases/` as
`CalculateWhatIf`, and the analytics screen calls it.

### Errors: `Either<Failure, T>`

1. The data source calls the API. On an error it throws an **exception**
   (`ServerException`, `NetworkException`, `UnauthorizedException`).
2. `RepositoryImpl` catches it and **returns** a failure instead of throwing:
   every repository method and every use case returns
   `Future<Either<Failure, T>>` (from the `fpdart` package).
   `Left(ServerFailure('Could not load transactions'))` on an error,
   `Right(transactions)` on success.
3. The Bloc reads the result with `fold`:

```dart
final result = await getTransactions(const NoParams());
result.fold(
  (failure) => emit(state.copyWith(errorMessage: failure.message)),
  (transactions) => emit(state.copyWith(transactions: transactions)),
);
```

The error path is part of the type, so the compiler makes every caller handle
it, and the Bloc never sees an HTTP error.

### Use cases

```dart
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();
  @override
  List<Object?> get props => [];
}
```

- One class per action, named with a verb: `GetTransactions`, `AddTransaction`,
  `CalculateWhatIf`. Called like a function: `await addTransaction(draft)`.
- Every action of a feature gets a use case, also the simple ones (load, delete),
  so the Bloc depends on use cases only.
- Business rules live here, not in widgets: checks before saving (amount > 0,
  a transfer needs a second account) return `Left(ValidationFailure(...))`,
  "what if" math, limit levels.
- A use case with several inputs gets its own `Params` class (Equatable).
- A Bloc gets its use cases through the constructor, never a repository.

### Naming

| What | Example |
|---|---|
| Entity | `Transaction`, `TransactionDraft` |
| Model (JSON) | `TransactionModel` |
| Repository interface | `TransactionsRepository` |
| Repository implementation | `TransactionsRepositoryImpl` |
| Data source | `TransactionsRemoteDataSource` |
| Use case | `AddTransaction` |
| Use case input | `UpdateTransactionParams` |

### Tests per layer

| Layer | What is tested | Fake |
|---|---|---|
| domain | use cases and rules, without Flutter: `Right` on success, `Left(ValidationFailure)` on bad input | repository interface (mocktail) |
| data | models (JSON); `RepositoryImpl` returns `Right` on success and the right `Left(Failure)` for each exception | data source |
| presentation | Blocs: event in, states out (`bloc_test`) | use cases |

## Server

```
server/app/
├── domain/        plain rules: anomalies, months, stipend formula, limit
│                  levels, goal forecast, how a transaction changes balances.
│                  No sqlalchemy, no fastapi.
├── repositories/  all database queries, always filtered by the owner;
│                  services get them as typing.Protocol (stage 12)
├── ai/            adapters of the assistant port: Claude API and plain rules
│                  (F3); services get them as typing.Protocol too
├── services/      use cases: load through repositories, apply domain rules, save
├── routers/       HTTP only: schema in, call a service, schema out
├── providers.py   builds the services of a request (like injection_container.dart)
├── models/        SQLAlchemy tables
└── schemas/       Pydantic request / response formats
```

Allowed directions: `routers → providers → services → repositories → models`,
each layer only downwards. `domain` is used by every layer and imports
nothing but the standard library. `import-linter` checks this in CI with five
contracts in `server/.importlinter`: the layers, a plain-Python domain,
routers without SQL or repositories, services without HTTP or SQL, and AI
adapters that only translate between the domain and the Claude API. The API
tests stay as they are: they must pass after every stage.

**A known simplification:** repositories return the SQLAlchemy models instead
of separate domain entities. Full Clean Architecture would map every table to a
plain dataclass as well. For a server of this size that doubles the models with
no gain, so only the rules in `domain/` use plain dataclasses.

### Money

Money is exact everywhere on the server: `Numeric(12, 2)` in the database
(`models/money.py`), `Decimal` in the domain, services and repositories. A
float cannot hold 0.1 exactly, so a hundred small purchases could leave a
balance like 999.9999999. Input amounts go through `MoneyIn`
(`schemas/money.py`), which rounds them to tyiyn half up (`domain/money.py`,
`to_cents`). SQLite returns sums of NUMERIC columns as float, so the
repositories round every sum back to an exact `Decimal`. Answers still send
amounts as JSON numbers, so the app reads them as before.

## Plan and status

Every stage is its own branch and pull request, and every pull request keeps
all tests green and the app running.

| Stage | What | Status |
|---|---|---|
| 0 | Rules and structure (this file) | ✅ done |
| 1 | `core/`: errors, `UseCase`, `fpdart`, network, storage | ✅ done |
| 2 | Navigation with GoRouter (`lib/router/`) | ✅ done |
| 3 | Pilot feature: Categories | ✅ done |
| 4 | Transactions | ✅ done |
| 5 | Accounts, Budgets, Recurring, Goals (with `CalculateWhatIf`) | ✅ done |
| 6 | Analytics, Stipend | ✅ done |
| 7 | Auth (its use cases drive the router redirect) | ✅ done |
| 8 | Dependency injection: `injection_container.dart` | ✅ done |
| 9 | Layer tests, router tests and the import check | ✅ done |
| 10 | Server: `repositories/` | ✅ done |
| 11 | Server: `domain/` | ✅ done |
| 12 | Server: thin routers, services as use cases | ✅ done |
| 13 | Server: domain tests, `import-linter` in CI | ✅ done |
| 14 | README, slides, defense notes | ⬜ |

Starting point (stage 0): 127 server tests and 59 Flutter tests pass,
`flutter analyze` finds no issues.

Stage 1: `ApiException` stays as the base class of `ServerException`,
`NetworkException` and `UnauthorizedException`, with the same messages, so the
features that are not moved yet keep catching it. `toFailure()` turns any of
them into the matching `Failure`. 66 Flutter tests pass.

Stage 2: GoRouter replaces `_AuthGate`, `IndexedStack` and every
`Navigator.push(MaterialPageRoute(...))`; no screen passes Blocs by hand with
`BlocProvider.value` any more. 73 Flutter tests pass.

Stage 3: Categories is the first feature in all three layers and the
template for the others:

```
features/categories/
├── domain/
│   ├── entities/category.dart                Category, CategoryKind
│   ├── repositories/categories_repository.dart   the interface
│   └── usecases/  get_categories, add_category, update_category,
│                  delete_category, category_rules (name and color checks)
├── data/
│   ├── models/category_model.dart            fromJson + toEntity()
│   ├── datasources/categories_remote_data_source.dart
│   └── repositories/categories_repository_impl.dart
└── presentation/
    ├── bloc/      CategoriesBloc gets the four use cases
    ├── pages/     categories_screen.dart
    └── widgets/   category_form_dialog.dart
```

Every RepositoryImpl wraps its calls in `guardApiCall` (`core/error/guard.dart`),
which turns an `ApiException` into `Left(failure)`. Tests per layer: use cases
(9), model and repository (7), Bloc (5). 90 Flutter tests pass.

Stage 4: Transactions follows the same template. The rules of a transaction
live in `domain/usecases/transaction_rules.dart` (`checkTransaction`): the
amount is above 0, a transfer goes to another account and has no category,
income and expenses need a category, only an expense can be impulsive, the
note is trimmed. `AddTransaction` and `UpdateTransaction` save only a checked
draft, so a broken rule never reaches the server. `TransactionsBloc` still
counts changes (`changeCount`) for the other Blocs. 104 Flutter tests pass.

Stage 5: Accounts, Budgets, Recurring and Goals follow the same template.
Rules shared by several features (a name of 1-50 characters, an amount above
0) are in `core/domain/rules.dart`. The "what if" math left the analytics
widget: `goals/domain/usecases/calculate_what_if.dart` (`CalculateWhatIf`)
returns how much is kept a month and a year and how many months sooner the
first open goal is reached. It is a pure calculation that cannot fail, so it
answers at once, without `Future` and `Either`, and the slider stays instant;
the analytics screen only shows its result. 121 Flutter tests pass.

Stage 6: Analytics and Stipend only read what the server calculates, so each
has one use case: `GetMonthAnalytics` (any day of a month asks for that
month) and `GetStipendAllowance`. The JSON of the month (totals, categories,
days, comparison, impulses, anomalies) is read in
`analytics/data/models/month_analytics_model.dart`. Every feature with data
is now in three layers; only Auth is left. 125 Flutter tests pass.

Stage 7: Auth, the last feature. Use cases `Login`, `Register`,
`RestoreSession`, `Logout` and `UpdateStipendSettings`, with the email,
password and name rules in `auth/domain/usecases/auth_rules.dart`.
`AuthRepositoryImpl` combines two data sources: `AuthRemoteDataSource` (the
/auth endpoints) and `AuthLocalDataSource` (the token in secure storage); an
expired token is forgotten there, so the router sends the user to /login.
`home`, `profile` and `shell` moved from `ui/` to `presentation/`. Every
feature of the app now follows the dependency rule, checked by search:
no `domain/` imports Flutter, Dio or another layer, no `presentation/`
imports `data/`, Dio or `ApiException`. 135 Flutter tests pass.

Stage 8: the app is built in one place, `lib/injection_container.dart`, with
`get_it`. `initDependencies()` registers, from the outside in: `TokenStorage`
and `ApiClient`, the data sources and repositories (each under its abstract
interface, so the rest of the app never sees an `Impl`), the use cases (all
lazy singletons) and the Blocs (factories). `main.dart` calls it and starts
the app; `CashCompassApp` takes `sl<AuthBloc>()` and `MainShell` takes the
other eight Blocs with `sl<XBloc>()`, so `MultiRepositoryProvider` is gone.
Blocs stay factories: they live as long as the shell, so after logout the next
user starts with empty data. Two tests guard this: `test/architecture/
dependency_rule_test.dart` reads the imports of every file in `lib/features`
and fails if `domain/` imports another layer, Flutter or Dio, if
`presentation/` imports `data/` or the network, or if `data/` imports
`presentation/`; `injection_container_test.dart` builds every Bloc from the
container. 140 Flutter tests pass.

Stage 9: tests that need the container. `test/router/shell_navigation_test.dart`
puts fake Blocs into `sl` and drives the real router with a logged-in user:
Home with five tabs, a tab of the bottom bar, a form inside the tab without
the bottom bar, an id in the path for editing, an unknown id, and logout,
which leads to /login and closes the Blocs of the shell. One of these tests
found a crash: a form path opened before the accounts were loaded called
`accounts.first` on an empty list. The router now shows "Add an account
first" there, like the buttons already did. New layer tests:
`guardApiCall` (value → `Right`, `ApiException` → `Left`, other errors are
not hidden) and `GetStipendAllowance`. Every layer of every feature now has
tests: use cases, models and repositories, Blocs, plus the router and the
dependency rule. 151 Flutter tests pass.

Stage 10: every database query of the server moved to `server/app/repositories/`,
one class per table: `UserRepository`, `AccountRepository`,
`CategoryRepository`, `TransactionRepository`, `BudgetRepository`,
`RecurringRepository`, `GoalRepository`. The base class `Repository` gives
`get_own(user_id, id)` and `list_own(user_id)`: the owner is part of the SQL
query, so another user's id simply finds nothing. `TransactionRepository` also
holds the sums for analytics, budgets and the stipend (by kind, by category,
by day, impulse purchases, spent today) and `TransactionFilter` for the search
of GET /transactions. Routers and services no longer import `select`; a search
for SQL outside `repositories/`, `models/` and `core/database.py` finds
nothing. The API stays the same: the 127 API tests pass unchanged, and
`tests/test_repositories.py` adds 4 tests of the owner filter and the sums.
131 server tests pass. Commits still happen in the routers; stage 12 moves
them into the services.

Stage 11: the rules of the server moved to `server/app/domain/`, plain Python
that imports only the standard library: `months` (month ranges, the day of
month that does not exist in short months), `balances` (how a transaction
changes balances), `budgets` (limit levels), `goals` (average saving and the
forecast date), `anomalies` (median and MAD detector), `analytics` (pace,
forecast, changes), `stipend` (next stipend, daily allowance) and `recurring`
(missed charges, never charging twice in one month). Results are frozen
dataclasses; the services turn them into Pydantic schemas. The services now
only load data through the repositories, call these rules and save:
`services/months.py` and `services/anomalies.py` are gone, and the rule for a
new day of a regular payment left the router. `tests/test_domain.py` checks
the rules without a server in 14 tests (0.1 s). 145 server tests pass.

Stage 12: a router now only takes the request, calls one method of a service
and returns the answer: no `if`, no loops, no `commit()`. Every feature has a
service class with its use cases (`AccountService.delete`,
`TransactionService.create`, `RecurringService.process_due`, ...). A service
gets its repositories as interfaces from `services/ports.py`
(`typing.Protocol`), decides, and commits. When a rule says no, it raises an
error from `domain/errors.py` (`NotFound`, `Conflict`, `RuleBroken`,
`InvalidCredentials`), and one handler in `main.py` turns it into the same
404 / 409 / 422 / 401 answer as before, so the app sees no difference.
`app/providers.py` builds the services for each request and holds
`get_current_user`; `core/deps.py` is gone. `tests/test_services.py` checks
use cases with fake repositories in a few lines each. 149 server tests pass.

Stage 13: `import-linter` checks the dependency rule of the server in CI
(`lint-imports` runs before `pytest`), like `dependency_rule_test.dart` does
for the app. Its first run found one real break: the transactions router
imported `TransactionFilter` from the repositories. The filter is a plain
dataclass, so it moved to `domain/filters.py`, and now no router can reach the
database layer. Each contract was checked by adding a forbidden import on
purpose (`sqlalchemy` in the domain, `Session` in a router, `HTTPException` in
a service, a service in a repository, a router in a model): every one breaks
the build. With the rule tests on both sides, every layer of the project is
now tested: domain rules, use cases with fakes, repositories, API, Blocs and
the router of the app.

## Final features

| Feature | What | Status |
|---|---|---|
| F1 | Money as exact numbers (`Decimal`, `Numeric(12, 2)`) | ✅ done |
| F2 | Bank statement import (CSV; PDF when a real statement is available) | ✅ done |
| F3 | AI assistant behind a port, key only on the server | ✅ done |
| F4 | Offline mode: local cache and a queue of changes | ✅ done |
| F5 | README, slides, defense notes (stage 14) | ⬜ |

F1: migration `0005_money_numeric` turns the seven money columns from
`double precision` into `numeric(12, 2)`, rounding what is stored
(`round(x::numeric, 2)`), and can be rolled back. Checked on PostgreSQL 17:
0.1 + 0.2 stored as float became 0.30, `alembic check` finds no difference
with the models. The domain, repositories, ports and services use `Decimal`
and `ZERO` instead of `float` and `0.0`; money results are rounded half up to
tyiyn, percents stay rounded to 0.1. The app checks the same rule before
sending: `checkCents` in `core/domain/rules.dart` stops an amount with more than
2 digits after the point, in transactions, accounts, budgets, recurring
payments, goals and the stipend. Nothing changes in the router: the rule lives
in the use cases, and the screens show its `ValidationFailure` as before.
`tests/test_money.py` (10 tests) and `test/core/rules_test.dart` cover the
rule. 159 server tests and 157 Flutter tests pass; the demo data gives the same
numbers as before (balance 39,650, saving 5,770 a month).

F2: a CSV statement becomes transactions in two steps, and the server keeps
no half-imported file. `POST /import/preview` reads the file and saves
nothing; the app shows the lines, the user fixes categories and unticks what
is already there; `POST /import/confirm` saves the checked lines in one
commit. The rules are plain Python in `domain/statement.py`: the columns are
found by their header in English or Russian (one signed amount or separate
income and expense columns), the separator is the one that gives a header
row (`;` first, so `450,00` stays one number), UTF-8 or Windows-1251,
amounts such as `1 250,50` and `(350)`, dates such as `05.12.2026`. A
category is suggested from the user's own past choice for the same
description, then by keywords (Glovo → Food). A line is a possible duplicate
when the account already has a transaction of that day, amount and kind;
each saved transaction matches one line only. `StatementImportService` uses
the same `apply_to_balances` as manual transactions. The router only passes
the uploaded bytes on; `python-multipart` reads the upload.

In the app, `features/statement_import/` has the three layers: entities
`StatementFile`, `StatementRow`, `StatementPreview`; use cases
`PreviewStatement` (stops a file that is not CSV, empty or over 1 MB before
the upload) and `ConfirmImport` (every checked row needs a category);
`StatementImportBloc`, created for the screen by the route. GoRouter has a
new route inside the History tab, `/history/import`, so the bottom bar hides
like on other forms and Back returns to the history. The file is picked in
the presentation layer (`file_picker`); the domain only sees a name and bytes.
After the import the screen sends `TransactionsImported` to
`TransactionsBloc`, which reloads and raises `changeCount`, and `MainShell`
refreshes balances, budgets, analytics, the stipend and goals as after any
change. Checked live on PostgreSQL with `docs/samples/statement_example.csv`:
7 of 8 categories suggested, the balance changed by exactly the net of the
file, and a second upload marked all 8 lines as duplicates. 189 server tests
and 175 Flutter tests pass.

F3: the assistant only suggests. A phrase like `кофе 180 вчера` becomes a
draft for the transaction form, a month becomes two to four tips, statement
lines without a category get one; the user checks everything and nothing is
saved by the AI. On the server the service depends on a port,
`Assistant` in `services/ports.py`, with two adapters in `app/ai/`:
`ClaudeAssistant` (Claude API, model `claude-opus-5-5`, structured JSON
output checked against a schema, low effort for short answers, server-side
fallback to another model on a refusal) and `RuleBasedAssistant` (the plain
rules of `domain/assistant.py`: amount, written date or "вчера", income
words, the same keyword categories as the import). `AssistantService` asks
Claude when a key is set and the user is under the daily limit (30 answers,
`AI_DAILY_LIMIT`), and falls back to the rules on any error, so the
feature works without a key and when the API is down.
Every answer says which one answered (`source`), and the app shows it. What
Claude returns is checked again: a category must be one of the user's of the
right kind, an amount must be positive, a date must parse. Advice sends only
totals and category names, not the notes of purchases. The key is read
from `ANTHROPIC_API_KEY` on the server only; the app never sees it, and the
tests use a fake client, never the real API. A fifth import-linter contract
keeps `app.ai` away from the database, schemas and FastAPI, and keeps the
`anthropic` package out of the domain, services and routers.

In the app, `features/assistant/` has the three layers: entities
`TransactionSuggestion`, `MonthAdvice`, `CategorySuggestions` and
`AssistantSource`; use cases `SuggestTransaction` (an empty phrase or one over
200 characters is not sent), `GetMonthAdvice` and `SuggestCategories` (no
transfers, at most 100 notes); `QuickAddBloc` and `MonthAdviceBloc`, created
by their routes. GoRouter has a new route inside the History tab,
`/history/quick-add`: it closes with the suggestion, and the form opens at
`/history/transaction/new` with a `TransactionPrefill` passed as `extra`, so
saving goes through `TransactionsBloc` as usual. Analytics shows a "Tips for
this month" section loaded only by a button, because every answer of the AI
costs money; the title stays neutral, and a label under the tips says who
answered. The import screen has "Suggest categories", handled by
`StatementImportBloc` with the `SuggestCategories` use case; a category the
user picks while waiting is kept. Checked live on PostgreSQL without a key:
4 of 5 test phrases fully understood, advice from the real numbers of the
demo month, no transaction created. 204 server tests and 200 Flutter tests
pass.

F4: offline mode lives in the data layer, so the domain and the screens
barely change. `core/storage/local_store.dart` keeps JSON on the device
(`shared_preferences`, which also works on the web), and
`withOfflineFallback` in `core/error/guard.dart` asks the server first and,
on a `NetworkException`, returns what was saved last time. Accounts,
categories and transactions are saved after every successful load; the user
is saved too, so the app opens offline instead of the login screen. Budgets,
analytics, the stipend, goals and regular payments are calculated by the
server and are not cached: offline they show their usual error.

A transaction added offline goes to a queue in
`TransactionsLocalDataSource` with a negative id, so it never meets an id
of the server. `getTransactions` returns a `TransactionsSnapshot`: the
saved and pending transactions by date, and `isOffline`. A pending
transaction can be changed or deleted offline (the repository sees the
negative id and changes the queue). `SyncPendingTransactions` sends the
queue oldest first and takes each sent one off at once; without internet it
stops and the rest waits. A transaction the server refuses (e.g. its
category was deleted) keeps the reason (`syncError`) and is not sent again
until the user fixes it in the form. Two syncs at the same time share one
run, and changes of the queue take turns, so nothing is sent twice or lost.
`TransactionsBloc` syncs before every load; the other screens reload only
when the server really changed (`changeCount`), so offline they keep the
saved data instead of showing errors. Home and History show an
`OfflineBanner` with Retry, History also has pull to refresh, and a pending
transaction says "Not sent yet". Logout and a new login clear everything
saved; the logout dialog warns when unsent transactions would be lost.

Known limits: balances do not change until a pending transaction is sent
(the server calculates them), and if the internet drops after the server
saved a transaction but before the answer came, it can be sent twice. An
idempotency key would fix the second one.

Checked live in the web build against a local server on PostgreSQL: after
the server was stopped, a reload opened the app with the saved balance
(39,650) and history and the offline banner; a transaction of 180 added
offline was shown as "Not sent yet" and survived another reload; after the
server was started, Retry sent it, the balance became 39,470, and the
database has exactly one such transaction. 222 Flutter tests pass.
