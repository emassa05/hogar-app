import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../tasks/domain/task_entities.dart';
import '../../../tasks/presentation/widgets/task_sheets.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';
import '../routine_actions.dart';
import '../routine_strings.dart';

class EndRoutineSheet extends ConsumerWidget {
  const EndRoutineSheet({required this.task, super.key});
  final HouseholdTask task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(routineActionsProvider(task.householdId));
    return SheetFrame(
      title: RoutineStrings.endTitle(task.title),
      gap: 10,
      children: [
        Text(
          RoutineStrings.endSheetBody,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        if (actions.error != null) ErrorBanner(error: actions.error!),
        SheetButtons(
          primary: DangerButton(
            label: RoutineStrings.endConfirm,
            loading: actions.busy,
            onPressed: () async {
              final navigator = Navigator.of(context);
              final ended = await ref
                  .read(routineActionsProvider(task.householdId).notifier)
                  .end(task.routineId!);
              if (ended) navigator.pop(true);
            },
          ),
          busy: actions.busy,
        ),
      ],
    );
  }
}
