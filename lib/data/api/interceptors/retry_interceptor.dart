import 'package:dio/dio.dart';

/// Keeps question requests apart to respect the rate limit, and tries again
/// with a growing delay after timeouts, server errors and "too fast" answers.
class RetryInterceptor extends Interceptor {
  RetryInterceptor(
    this._dio, {
    required this.spacing,
    this.maxRetries = 2,
    this.backoff = const Duration(seconds: 1),
    Future<void> Function(Duration)? wait,
    DateTime Function()? now,
  }) : _wait = wait ?? Future<void>.delayed,
       _now = now ?? DateTime.now;

  static const _attemptKey = 'retry_attempt';

  final Dio _dio;
  final Duration spacing;
  final int maxRetries;
  final Duration backoff;
  final Future<void> Function(Duration) _wait;
  final DateTime Function() _now;
  DateTime? _nextSlot;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Only the questions endpoint is rate limited.
    if (options.path.endsWith('api.php')) {
      final now = _now();
      final free = _nextSlot;
      final slot = free == null || free.isBefore(now) ? now : free;
      // Reserved before waiting, so requests made together queue up.
      _nextSlot = slot.add(spacing);
      final delay = slot.difference(now);
      if (delay > Duration.zero) await _wait(delay);
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    final data = response.data;
    // 5 is the service's own "rate limit" code.
    final limited = data is Map && data['response_code'] == 5;
    if (!limited || !_canRetry(response.requestOptions)) {
      return handler.next(response);
    }
    try {
      handler.resolve(await _retry(response.requestOptions));
    } on DioException catch (error) {
      handler.reject(error);
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_isTemporary(err) || !_canRetry(err.requestOptions)) {
      return handler.next(err);
    }
    try {
      handler.resolve(await _retry(err.requestOptions));
    } on DioException catch (error) {
      handler.reject(error);
    }
  }

  // Being offline is not retried: saved questions are used straight away.
  bool _isTemporary(DioException error) {
    final status = error.response?.statusCode ?? 0;
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        status == 429 ||
        status >= 500;
  }

  int _attempts(RequestOptions options) =>
      options.extra[_attemptKey] as int? ?? 0;

  bool _canRetry(RequestOptions options) => _attempts(options) < maxRetries;

  Future<Response<dynamic>> _retry(RequestOptions options) async {
    final attempt = _attempts(options);
    // 1 second, then 2.
    await _wait(backoff * (1 << attempt));
    options.extra[_attemptKey] = attempt + 1;
    return _dio.fetch(options);
  }
}
