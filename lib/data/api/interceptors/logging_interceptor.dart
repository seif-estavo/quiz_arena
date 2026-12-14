import 'package:dio/dio.dart';

/// Prints each request and its outcome. Added in development builds only.
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._log);

  final void Function(String message) _log;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log('API request: ${options.method} ${_describe(options.uri)}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;
    final code = data is Map ? data['response_code'] : null;
    _log(
      'API response: ${response.statusCode} ${response.requestOptions.path}'
      '${code == null ? '' : ' (response_code $code)'}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(
      'API error: ${err.requestOptions.path} ${err.type.name} '
      '${err.response?.statusCode ?? ''}',
    );
    handler.next(err);
  }

  // The session token is kept out of the logs.
  Uri _describe(Uri uri) {
    if (!uri.queryParameters.containsKey('token')) return uri;
    return uri.replace(
      queryParameters: {...uri.queryParameters, 'token': 'hidden'},
    );
  }
}
