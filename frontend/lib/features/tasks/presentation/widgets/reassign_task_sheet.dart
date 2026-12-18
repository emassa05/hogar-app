import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../households/domain/household_entities.dart';
import '../../domain/task_entities.dart';
import '../task_controllers.dart';
import '../task_strings.dart';
import 'task_sheets.dart';
import 'task_widgets.dart';

class ReassignTaskSheet extends ConsumerStatefulWidget {
  const ReassignTaskSheet({
    required this.task,
    required this.members,
    required this.today,
    super.key,
  });
  final HouseholdTask task;
  final List<Member> members;
  final DateTime today;
  @override
  ConsumerState<ReassignTaskSheet> createState() => _ReassignTaskSheetState();
}

class _ReassignTaskSheetState extends ConsumerState<ReassignTaskSheet> {
  late final List<Participation> _open = [
    for (final participation in widget.task.participations)
      if (!participation.isCompleted) participation,
  ];
  late Participation _part = _open.first;
  late String? _assignee = _part.assignee?.userId;

  bool get _changed => _assignee != _part.assignee?.userId;

  void _choosePart(Participation participation) => setState(() {
    _part = participation;
    _assignee = participation.assignee?.userId;
  });

  String _partLabel(Participation participation) {
    final assignee = participation.assignee;
    if (assignee != null) return TaskStrings.partOf(assignee.displayName);
    final freeParts = _open.where((item) => item.assignee == null).toList();
    return TaskStrings.freePart(freeParts.indexOf(participation) + 1);
  }

  bool _participatesElsewhere(String userId) => widget.task.participations.any(
    (participation) =>
        participation.id != _part.id && participation.isAssignedTo(userId),
  );

  Future<void> _submit() async {
    final assigned = await ref
        .read(taskActionsProvider(widget.task.householdId).notifier)
        .assign(widget.task, _part, _assignee);
    if (assigned != null && mounted) Navigator.of(context).pop(assigned);
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      text,
      style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(taskActionsProvider(widget.task.householdId));
    return SheetFrame(
      title: TaskStrings.reassignTitle,
      gap: 10,
      children: [
        Text(
          TaskStrings.reassignHelp,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        TaskSummaryCard(task: widget.task, today: widget.today),
        if (_open.length > 1) ...[
          _label(TaskStrings.reassignPart),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final participation in _open)
                TaskChoicePill(
                  label: _partLabel(participation),
                  selected: participation.id == _part.id,
                  onTap: () => _choosePart(participation),
                ),
            ],
          ),
        ],
        _label(TaskStrings.reassignWho),
        for (final member in widget.members)
          MemberChoice(
            member: member,
            selected: _assignee == member.userId,
            detail: _part.isAssignedTo(member.userId)
                ? TaskStrings.currentAssignee
                : _participatesElsewhere(member.userId)
                ? TaskStrings.alreadyParticipates
                : null,
            onTap: _participatesElsewhere(member.userId) || actions.busy
                ? null
                : () => setState(() => _assignee = member.userId),
          ),
        ChoiceCard(
          title: TaskStrings.leaveFree,
          body: TaskStrings.leaveFreeBody,
          icon: AppIcons.hand,
          selected: _assignee == null,
          onTap: actions.busy ? null : () => setState(() => _assignee = null),
        ),
        if (actions.error != null) ErrorBanner(error: actions.error!),
        SheetButtons(
          primary: PrimaryButton(
            label: TaskStrings.reassignConfirm,
            compact: true,
            loading: actions.busy,
            onPressed: _changed ? _submit : null,
          ),
          busy: actions.busy,
        ),
      ],
    );
  }
}
