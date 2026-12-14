import 'package:dio/dio.dart';

/// The header interceptor of this project. Open Trivia DB takes its session
/// token as a query parameter, so that is where it is added. The token stops
/// the service from sending the same question twice.
class TokenInterceptor extends Interceptor {
  TokenInterceptor(this._dio);

  static const _renewedKey = 'token_renewed';

  final Dio _dio;
  String? _token;
  Future<String>? _pending;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_needsToken(options)) return handler.next(options);
    try {
      options.queryParameters['token'] = await _currentToken();
      handler.next(options);
    } on DioException catch (error) {
      handler.reject(error);
    }
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final options = response.requestOptions;
    final data = response.data;
    final code = data is Map ? data['response_code'] : null;
    // 3: the token does not exist. 4: it has no new questions left.
    final rejected = code == 3 || code == 4;
    if (!rejected ||
        !_needsToken(options) ||
        options.extra[_renewedKey] == true) {
      return handler.next(response);
    }

    // Another request may have replaced the token already.
    if (_token == options.queryParameters['token']) _token = null;
    // One renewal only, so a lasting problem cannot loop.
    options.extra[_renewedKey] = true;
    try {
      handler.resolve(await _dio.fetch(options));
    } on DioException catch (error) {
      handler.reject(error);
    }
  }

  bool _needsToken(RequestOptions options) => options.path.endsWith('api.php');

  Future<String> _currentToken() {
    final token = _token;
    if (token != null) return Future.value(token);
    // Requests made at the same time share one token request.
    return _pending ??= _requestToken();
  }

  Future<String> _requestToken() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'api_token.php',
        queryParameters: {'command': 'request'},
      );
      return _token = response.data!['token'] as String;
    } finally {
      _pending = null;
    }
  }
}
