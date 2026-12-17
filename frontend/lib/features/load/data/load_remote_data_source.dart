import 'package:dio/dio.dart';
import '../../../core/network/api_response.dart';
import '../domain/load_distribution.dart';
import 'household_event_dtos.dart';
import 'load_breakdown_dtos.dart';
import 'load_distribution_dtos.dart';
import 'load_statistics_dtos.dart';

class LoadRemoteDataSource {
  const LoadRemoteDataSource(this.dio);
  final Dio dio;

  static String localDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<LoadDistributionDto> distribution(
    String householdId, {
    required LoadPeriod period,
    required DateTime date,
  }) async => LoadDistributionDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        '/households/$householdId/load',
        queryParameters: {'period': period.name, 'date': localDate(date)},
      )).data,
    ),
  );

  Future<MemberLoadBreakdownDto> memberBreakdown(
    String householdId,
    String userId, {
    required LoadPeriod period,
    required DateTime date,
  }) async => MemberLoadBreakdownDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        '/households/$householdId/load/members/$userId',
        queryParameters: {
          'period': period.name,
          'date': localDate(date),
          'kind': 'planned',
        },
      )).data,
    ),
  );

  Future<LoadStatisticsDto> statistics(
    String householdId, {
    required DateTime from,
    required DateTime to,
  }) async => LoadStatisticsDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        '/households/$householdId/statistics',
        queryParameters: {
          'period': 'custom',
          'from': localDate(from),
          'to': localDate(to),
        },
      )).data,
    ),
  );

  Future<HouseholdEventPageDto> history(
    String householdId, {
    required DateTime from,
    required DateTime to,
    required String? userId,
    required Set<String>? types,
    required String? cursor,
  }) async => HouseholdEventPageDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>(
        '/households/$householdId/history',
        queryParameters: {
          'from': localDate(from),
          'to': localDate(to),
          'user_id': ?userId,
          'types': ?types?.join(','),
          'cursor': ?cursor,
        },
      )).data,
    ),
  );
}
