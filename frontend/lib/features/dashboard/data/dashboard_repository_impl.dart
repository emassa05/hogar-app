import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/dashboard_entities.dart';
import '../domain/dashboard_repository.dart';
import 'dashboard_remote_data_source.dart';
part 'dashboard_repository_impl.g.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl(this.remote);
  final DashboardRemoteDataSource remote;
  @override
  Future<Result<Dashboard>> load(String householdId) =>
      capture(() async => (await remote.load(householdId)).toDomain());
}

@Riverpod(keepAlive: true)
DashboardRepository dashboardRepository(Ref ref) => DashboardRepositoryImpl(
  DashboardRemoteDataSource(ref.watch(dioClientProvider)),
);
