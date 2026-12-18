import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/household_event.dart';
import '../domain/load_breakdown.dart';
import '../domain/load_distribution.dart';
import '../domain/load_repository.dart';
import '../domain/load_statistics.dart';
import 'household_event_dtos.dart';
import 'load_remote_data_source.dart';
part 'load_repository_impl.g.dart';

class LoadRepositoryImpl implements LoadRepository {
  const LoadRepositoryImpl(this.remote);
  final LoadRemoteDataSource remote;
  @override
  Future<Result<LoadDistribution>> distribution(
    String householdId, {
    required LoadPeriod period,
    required DateTime date,
  }) => capture(
    () async => (await remote.distribution(
      householdId,
      period: period,
      date: date,
    )).toDomain(),
  );

  @override
  Future<Result<MemberLoadBreakdown>> memberBreakdown(
    String householdId,
    String userId, {
    required LoadPeriod period,
    required DateTime date,
  }) => capture(
    () async => (await remote.memberBreakdown(
      householdId,
      userId,
      period: period,
      date: date,
    )).toDomain(),
  );

  @override
  Future<Result<LoadStatistics>> statistics(
    String householdId, {
    required DateTime from,
    required DateTime to,
  }) => capture(
    () async =>
        (await remote.statistics(householdId, from: from, to: to)).toDomain(),
  );

  @override
  Future<Result<HouseholdEventPage>> history(
    String householdId, {
    required DateTime from,
    required DateTime to,
    String? userId,
    ActivityKind? kind,
    String? cursor,
  }) => capture(
    () async => (await remote.history(
      householdId,
      from: from,
      to: to,
      userId: userId,
      types: kind?.types.map((type) => type.wireName).toSet(),
      cursor: cursor,
    )).toDomain(),
  );
}

@Riverpod(keepAlive: true)
LoadRepository loadRepository(Ref ref) =>
    LoadRepositoryImpl(LoadRemoteDataSource(ref.watch(dioClientProvider)));
