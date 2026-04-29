import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

/// Logs every request, response, and error to the console in debug mode.
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor() : _log = Logger(printer: PrettyPrinter(methodCount: 0));

  final Logger _log;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log.d('[→] ${options.method} ${options.uri}\n'
        'Headers: ${options.headers}\n'
        'Data: ${options.data}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log.i('[←] ${response.statusCode} ${response.requestOptions.uri}\n'
        'Data: ${response.data}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log.e('[✗] ${err.type.name} ${err.requestOptions.uri}\n'
        'Message: ${err.message}');
    handler.next(err);
  }
}
