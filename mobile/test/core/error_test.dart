import 'package:cash_compass/core/error/exceptions.dart';
import 'package:cash_compass/core/error/failures.dart';
import 'package:cash_compass/core/usecase/usecase.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _response(int statusCode, [Object? data]) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: statusCode, data: data),
  );
}

void main() {
  group('ApiException.fromDio', () {
    test('401 becomes UnauthorizedException with the server text', () {
      final error = ApiException.fromDio(
        _response(401, {'detail': 'Wrong email or password'}),
      );
      expect(error, isA<UnauthorizedException>());
      expect(error.message, 'Wrong email or password');
      expect(error.statusCode, 401);
    });

    test('an error with "detail" becomes ServerException with that text', () {
      final error = ApiException.fromDio(
        _response(404, {'detail': 'Account not found'}),
      );
      expect(error, isA<ServerException>());
      expect(error.message, 'Account not found');
      expect(error.statusCode, 404);
    });

    test('422 without a text asks to check the input', () {
      final error = ApiException.fromDio(_response(422, {'detail': []}));
      expect(error, isA<ServerException>());
      expect(error.message, 'Please check the entered data');
    });

    test('a timeout becomes NetworkException', () {
      final error = ApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/test'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(error, isA<NetworkException>());
      expect(error.message, 'No connection to the server');
    });
  });

  group('toFailure', () {
    test('every exception becomes the matching failure with the same text', () {
      expect(const ServerException('Boom').toFailure(), const ServerFailure('Boom'));
      expect(const NetworkException().toFailure(),
          const NetworkFailure('No connection to the server'));
      expect(const UnauthorizedException().toFailure(),
          const UnauthorizedFailure('Please log in again'));
      expect(const ApiException('Old style').toFailure(),
          const ServerFailure('Old style'));
    });

    test('failures of different kinds are not equal', () {
      expect(const ServerFailure('x') == const NetworkFailure('x'), isFalse);
    });
  });

  test('NoParams are equal to each other', () {
    expect(const NoParams(), const NoParams());
  });
}
