import 'package:dio/dio.dart';
import '../../../core/network/api_response.dart';
import '../domain/load_distribution.dart';
import 'load_distribution_dtos.dart';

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
}
