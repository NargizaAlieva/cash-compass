import 'package:cash_compass/core/error/failures.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// One action of the domain, e.g. `AddTransaction`.
///
/// Called like a function: `await addTransaction(draft)`.
/// Returns `Right(result)` on success and `Left(failure)` on an error,
/// so the caller has to handle both.
abstract class UseCase<T, Params> {
  const UseCase();

  Future<Either<Failure, T>> call(Params params);
}

class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
