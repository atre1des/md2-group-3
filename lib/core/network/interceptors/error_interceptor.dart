import 'package:dio/dio.dart';
import 'package:unirate/core/error/exceptions.dart';

/// Converts Dio errors into typed [AppException]s so repositories never
/// need to inspect raw [DioException].
class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final converted = _convert(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: converted,
        message: converted.message,
        type: err.type,
        response: err.response,
      ),
    );
  }

  AppException _convert(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        return const NetworkException();

      case DioExceptionType.badResponse:
        final status = err.response?.statusCode ?? 0;
        final body = err.response?.data;
        final message = _extractMessage(body) ?? 'HTTP $status error.';
        return ServerException(statusCode: status, message: message);

      case DioExceptionType.badCertificate:
        return const ServerException(statusCode: 0, message: 'SSL certificate error.');

      case DioExceptionType.cancel:
        return const ServerException(statusCode: 0, message: 'Request cancelled.');

      case DioExceptionType.unknown:
        if (err.error is AppException) return err.error as AppException;
        return ParseException(err.message ?? 'Unknown error.');
    }
  }

  String? _extractMessage(dynamic body) {
    if (body is Map<String, dynamic>) {
      return (body['message'] ?? body['error'])?.toString();
    }
    return null;
  }
}
