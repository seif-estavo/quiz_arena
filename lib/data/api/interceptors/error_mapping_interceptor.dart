import 'package:dio/dio.dart';

import '../../../models/trivia_exception.dart';

/// Turns Dio errors and the service's response codes into TriviaException.
class ErrorMappingInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final data = response.data;
    final code = data is Map ? data['response_code'] : null;
    if (code == null || code == 0) return handler.next(response);

    // HTTP says success, but the service could not answer.
    handler.reject(
      DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
        error: TriviaException(_fromCode(code)),
      ),
    );
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.error is TriviaException) return handler.next(err);
    handler.next(err.copyWith(error: TriviaException(_fromDio(err))));
  }

  TriviaError _fromCode(Object code) {
    switch (code) {
      case 1:
        return TriviaError.noResults;
      case 3:
      case 4:
        return TriviaError.session;
      case 5:
        return TriviaError.tooManyRequests;
      default:
        return TriviaError.unknown;
    }
  }

  TriviaError _fromDio(DioException error) {
    final status = error.response?.statusCode ?? 0;
    if (status == 429) return TriviaError.tooManyRequests;
    if (status >= 500) return TriviaError.server;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TriviaError.timeout;
      case DioExceptionType.connectionError:
        return TriviaError.noConnection;
      default:
        return TriviaError.unknown;
    }
  }
}
