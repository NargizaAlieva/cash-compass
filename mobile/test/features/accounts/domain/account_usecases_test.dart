import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/features/accounts/domain/entities/account.dart';
import 'package:cash_compass/features/accounts/domain/repositories/accounts_repository.dart';
import 'package:cash_compass/features/accounts/domain/usecases/add_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/delete_account.dart';
import 'package:cash_compass/features/accounts/domain/usecases/update_account.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockAccountsRepository extends Mock implements AccountsRepository {}

void main() {
  late MockAccountsRepository repository;

  setUpAll(() => registerFallbackValue(AccountType.card));
  setUp(() => repository = MockAccountsRepository());

  test('AddAccount trims the name and keeps a zero balance', () async {
    when(
      () => repository.addAccount(
        name: 'MBank',
        type: AccountType.card,
        balance: 0,
      ),
    ).thenAnswer((_) async => const Right(unit));

    final result = await AddAccount(repository)(
      const AddAccountParams(
        name: ' MBank ',
        type: AccountType.card,
        balance: 0,
      ),
    );

    expect(result, const Right<Failure, Unit>(unit));
  });

  test('an empty name never reaches the server', () async {
    final result = await AddAccount(repository)(
      const AddAccountParams(name: '  ', type: AccountType.cash, balance: 500),
    );

    expect(
      result,
      const Left<Failure, Unit>(ValidationFailure('Enter a name')),
    );
    verifyNever(
      () => repository.addAccount(
        name: any(named: 'name'),
        type: any(named: 'type'),
        balance: any(named: 'balance'),
      ),
    );
  });

  test('UpdateAccount checks the name too', () async {
    final result = await UpdateAccount(repository)(
      UpdateAccountParams(id: 1, name: 'x' * 51, type: AccountType.card),
    );
    expect(result.getLeft().toNullable(), isA<ValidationFailure>());
  });

  test('DeleteAccount passes the server answer', () async {
    when(() => repository.deleteAccount(1)).thenAnswer(
      (_) async => const Left(ServerFailure('The account has transactions')),
    );

    expect(
      await DeleteAccount(repository)(1),
      const Left<Failure, Unit>(ServerFailure('The account has transactions')),
    );
  });
}
