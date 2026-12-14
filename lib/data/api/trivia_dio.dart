import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../config/environment.dart';
import 'interceptors/error_mapping_interceptor.dart';
import 'interceptors/logging_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'interceptors/token_interceptor.dart';

/// The one Dio client used for every trivia request. The optional arguments
/// let tests replace the network and the clock.
Dio createTriviaDio(
  Environment environment, {
  HttpClientAdapter? adapter,
  Future<void> Function(Duration)? wait,
  DateTime Function()? now,
  void Function(String)? log,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: environment.baseUrl,
      connectTimeout: environment.timeout,
      receiveTimeout: environment.timeout,
      headers: environment.headers,
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  // Each request, response and error passes through these in this order.
  dio.interceptors.addAll([
    if (environment.logRequests && !kReleaseMode)
      LoggingInterceptor(log ?? debugPrint),
    TokenInterceptor(dio),
    RetryInterceptor(
      dio,
      spacing: environment.requestSpacing,
      wait: wait,
      now: now,
    ),
    ErrorMappingInterceptor(),
  ]);
  return dio;
}
