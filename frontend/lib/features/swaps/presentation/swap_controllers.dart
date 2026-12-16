import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result/result.dart';
import '../../../core/result/result_value.dart';
import '../../../core/session/session_controller.dart';
import '../../tasks/data/task_repository_impl.dart';
import '../../tasks/domain/task_entities.dart';
import '../../tasks/domain/task_repository.dart';
import '../../tasks/presentation/task_controllers.dart';
import '../../tasks/presentation/task_state.dart';
import '../data/swap_repository.dart';
import '../domain/swap_request.dart';
part 'swap_controllers.g.dart';

const swapCandidateLimit = 100;

@riverpod
Future<SwapRequest> swapDetail(
  Ref ref,
  String householdId,
  String swapId,
) async => (await ref.watch(swapRepositoryProvider).detail(householdId, swapId))
    .valueOrThrow;

@riverpod
Future<List<SwapRequest>> incomingSwaps(Ref ref, String householdId) async =>
    (await ref.watch(swapRepositoryProvider).incoming(householdId))
        .valueOrThrow;

@riverpod
Future<List<HouseholdTask>> swapCandidates(Ref ref, String householdId) async {
  final page =
      (await ref
              .watch(taskRepositoryProvider)
              .list(
                householdId,
                const TaskQuery(
                  statuses: {TaskStatus.pending, TaskStatus.overdue},
                ),
                limit: swapCandidateLimit,
              ))
          .valueOrThrow;
  return page.items;
}

@riverpod
class SwapActions extends _$SwapActions {
  @override
  TaskActionState build(String householdId) => const TaskActionState();

  SwapRepository get _repository => ref.read(swapRepositoryProvider);

  void clearError() {
    if (!state.busy) state = state.copyWith(error: null);
  }

  Future<SwapRequest?> propose({
    required String offeredParticipationId,
    required String requestedParticipationId,
    required String? message,
    required String actionKey,
  }) => _run(
    () => _repository.propose(
      householdId,
      offeredParticipationId: offeredParticipationId,
      requestedParticipationId: requestedParticipationId,
      message: message,
      actionKey: actionKey,
    ),
  );

  Future<SwapRequest?> accept(String swapId, String actionKey) =>
      _run(() => _repository.accept(householdId, swapId, actionKey));

  Future<SwapRequest?> decline(String swapId) =>
      _run(() => _repository.decline(householdId, swapId));

  Future<SwapRequest?> cancel(String swapId) =>
      _run(() => _repository.cancel(householdId, swapId));

  Future<SwapRequest?> _run(
    Future<Result<SwapRequest>> Function() action,
  ) async {
    if (state.busy || !ref.read(sessionControllerProvider).isAuthenticated) {
      return null;
    }
    state = const TaskActionState(busy: true);
    final result = await action();
    switch (result) {
      case Success(:final value):
        state = const TaskActionState();
        ref
          ..invalidate(incomingSwapsProvider(householdId))
          ..invalidate(swapDetailProvider(householdId, value.id))
          ..invalidate(taskListProvider(householdId))
          ..invalidate(taskDetailProvider(householdId, value.offered.taskId));
        if (value.requested case final requested?) {
          ref.invalidate(taskDetailProvider(householdId, requested.taskId));
        }
        return value;
      case Failure(:final error):
        state = TaskActionState(error: error);
        return null;
    }
  }
}
