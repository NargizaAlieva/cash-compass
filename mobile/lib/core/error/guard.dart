import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:fpdart/fpdart.dart';

/// Used by every RepositoryImpl: runs a call to the server and returns
/// its result as `Right`, or an [ApiException] as `Left` with the matching
/// [Failure]. So exceptions never leave the data layer.
Future<Either<Failure, T>> guardApiCall<T>(Future<T> Function() call) async {
  try {
    return Right(await call());
  } on ApiException catch (error) {
    return Left(error.toFailure());
  }
}

Future<T> withOfflineFallback<T>(
  Future<T> Function() online,
  Future<T?> Function() offline,
) async {
  try {
    return await online();
  } on NetworkException {
    final saved = await offline();
    if (saved == null) {
      rethrow;
    }
    return saved;
  }
}
