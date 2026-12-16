import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/routine_entities.dart';
part 'routine_repository.g.dart';

class RoutineRepository {
  const RoutineRepository(this.dio);
  final Dio dio;

  String _routines(String householdId) => '/households/$householdId/routines';

  Future<Result<Routine>> create(
    String householdId,
    RoutineDraft draft,
    String actionKey,
  ) => capture(
    () async => Routine.fromJson(
      ApiResponse.object(
        (await dio.post<Object?>(
          _routines(householdId),
          data: draft.toRequest(),
          options: Options(headers: {'Idempotency-Key': actionKey}),
        )).data,
      ),
    ),
  );

  Future<Result<void>> end(String householdId, String routineId) =>
      capture(() async {
        await dio.delete<Object?>('${_routines(householdId)}/$routineId');
      });
}

@Riverpod(keepAlive: true)
RoutineRepository routineRepository(Ref ref) =>
    RoutineRepository(ref.watch(dioClientProvider));
