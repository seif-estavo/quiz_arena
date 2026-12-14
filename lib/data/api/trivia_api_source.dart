import 'package:dio/dio.dart';

import '../../models/trivia_category.dart';
import '../../models/trivia_exception.dart';
import '../../models/trivia_question.dart';
import '../repositories/trivia_repository.dart';

/// Open Trivia DB over the configured Dio client.
class TriviaApiSource implements TriviaRepository {
  TriviaApiSource(this._dio);

  final Dio _dio;

  @override
  Future<List<TriviaCategory>> getCategories() async {
    final data = await _get('api_category.php');
    return [
      for (final json in data['trivia_categories'] as List)
        TriviaCategory.fromJson(json as Map<String, dynamic>),
    ];
  }

  @override
  Future<List<TriviaQuestion>> getQuestions({
    required int categoryId,
    required String difficulty,
    required int count,
  }) async {
    final data = await _get('api.php', {
      'amount': count,
      'category': categoryId,
      'difficulty': difficulty,
      // Four options, and text the model decodes.
      'type': 'multiple',
      'encode': 'url3986',
    });
    return [
      for (final json in data['results'] as List)
        TriviaQuestion.fromJson(json as Map<String, dynamic>),
    ];
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
      );
      return response.data!;
    } on DioException catch (error) {
      final mapped = error.error;
      throw mapped is TriviaException
          ? mapped
          : const TriviaException(TriviaError.unknown);
    }
  }
}
