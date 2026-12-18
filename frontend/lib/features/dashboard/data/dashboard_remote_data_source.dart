import 'package:dio/dio.dart';
import '../../../core/network/api_response.dart';
import 'dashboard_dtos.dart';

class DashboardRemoteDataSource {
  const DashboardRemoteDataSource(this.dio);
  final Dio dio;
  Future<DashboardDto> load(String householdId) async => DashboardDto.fromJson(
    ApiResponse.object(
      (await dio.get<Object?>('/households/$householdId/dashboard')).data,
    ),
  );
}
