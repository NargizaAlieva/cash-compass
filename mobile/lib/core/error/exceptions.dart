import 'package:cash_compass/core/error/failures.dart';
import 'package:dio/dio.dart';

/// Errors of the data layer. Thrown by [ApiClient] and the data sources,
/// and turned into a [Failure] by the repositories.
///
/// Until every feature has its own repository implementation, the old code
/// still catches [ApiException] directly. The subclasses keep the same
/// message and status code, so that code works unchanged.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    final detail = data is Map && data['detail'] is String
        ? data['detail'] as String
        : null;

    if (statusCode == 401) {
      return UnauthorizedException(detail ?? 'Please log in again');
    }
    if (detail != null) {
      return ServerException(detail, statusCode: statusCode);
    }
    if (statusCode == 422) {
      return ServerException(
        'Please check the entered data',
        statusCode: statusCode,
      );
    }
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException();
      default:
        return ServerException('Something went wrong', statusCode: statusCode);
    }
  }

  final String message;
  final int? statusCode;

  Failure toFailure() => switch (this) {
        UnauthorizedException() => UnauthorizedFailure(message),
        NetworkException() => NetworkFailure(message),
        _ => ServerFailure(message),
      };

  @override
  String toString() => message;
}

class ServerException extends ApiException {
  const ServerException(super.message, {super.statusCode});
}

class NetworkException extends ApiException {
  const NetworkException([super.message = 'No connection to the server']);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Please log in again'])
      : super(statusCode: 401);
}
