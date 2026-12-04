import 'package:equatable/equatable.dart';

/// Errors of the domain. Repositories and use cases return them as
/// `Left(failure)`; the Bloc shows [message] to the user.
///
/// Plain Dart: no Flutter, no Dio, no HTTP status codes.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [runtimeType, message];
}

final class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
