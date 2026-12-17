import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result/result.dart';
import '../../../core/session/session_controller.dart';
import '../../tasks/presentation/task_controllers.dart';
import '../../tasks/presentation/task_state.dart';
import '../data/routine_repository.dart';
import '../domain/routine_entities.dart';
part 'routine_actions.g.dart';

@riverpod
class RoutineActions extends _$RoutineActions {
  @override
  TaskActionState build(String householdId) => const TaskActionState();

  void clearError() {
    if (!state.busy) state = state.copyWith(error: null);
  }

  Future<Routine?> create(RoutineDraft draft, String actionKey) => _run(
    () => ref
        .read(routineRepositoryProvider)
        .create(householdId, draft, actionKey),
  );

  Future<bool> end(String routineId) async {
    final ended = await _run(() async {
      final result = await ref
          .read(routineRepositoryProvider)
          .end(householdId, routineId);
      return result.fold<Result<bool>>((_) => const Success(true), Failure.new);
    });
    return ended ?? false;
  }

  Future<T?> _run<T>(Future<Result<T>> Function() action) async {
    if (state.busy || !ref.read(sessionControllerProvider).isAuthenticated) {
      return null;
    }
    state = const TaskActionState(busy: true);
    final result = await action();
    ref.invalidate(taskListProvider(householdId));
    switch (result) {
      case Success<T>(:final value):
        state = const TaskActionState();
        return value;
      case Failure<T>(:final error):
        state = TaskActionState(error: error);
        return null;
    }
  }
}
