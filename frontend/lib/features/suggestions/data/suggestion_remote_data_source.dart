import 'package:dio/dio.dart';
import '../../../core/network/api_response.dart';
import 'suggestion_dtos.dart';

class SuggestionRemoteDataSource {
  const SuggestionRemoteDataSource(this.dio);
  final Dio dio;

  String _path(String householdId, [String? suggestionId]) =>
      '/households/$householdId/suggestions'
      '${suggestionId == null ? '' : '/$suggestionId'}';

  Future<SuggestionPageDto> list(
    String householdId, {
    required List<String> statuses,
  }) async => SuggestionPageDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        _path(householdId),
        queryParameters: {
          if (statuses.isNotEmpty) 'status': statuses.join(','),
          'limit': 50,
        },
      )).data,
    ),
  );

  Future<SuggestionDto> _post(
    String path, {
    Object? data,
    Options? options,
  }) async => SuggestionDto.fromJson(
    ApiResponse.object(
      (await dio.post<Object?>(path, data: data, options: options)).data,
    ),
  );

  Future<SuggestionDto> respond(
    String householdId,
    String suggestionId, {
    required bool accept,
  }) => _post(
    '${_path(householdId, suggestionId)}/agreement',
    data: {'decision': accept ? 'accept' : 'decline'},
  );

  Future<SuggestionDto> approve(
    String householdId,
    String suggestionId,
    String actionKey,
  ) => _post(
    '${_path(householdId, suggestionId)}/approval',
    options: Options(headers: {'Idempotency-Key': actionKey}),
  );

  Future<SuggestionDto> dismiss(String householdId, String suggestionId) =>
      _post('${_path(householdId, suggestionId)}/dismissal');
}
