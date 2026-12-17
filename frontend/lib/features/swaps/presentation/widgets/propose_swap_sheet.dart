import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/network/request_options.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../tasks/domain/task_entities.dart';
import '../../../tasks/presentation/task_strings.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';
import '../swap_controllers.dart';
import '../swap_strings.dart';
import 'swap_widgets.dart';

typedef SwapCandidate = ({HouseholdTask task, Participation participation});

String swapDetail(DateTime dueDate, String? dueTime, int? minutes) => [
  TaskStrings.shortDate(dueDate),
  if (dueTime != null && dueTime.length >= 5) dueTime.substring(0, 5),
  if (minutes != null) TaskStrings.duration(minutes),
].join(' · ');

List<SwapCandidate> swapCandidatesFor(
  List<HouseholdTask> tasks,
  HouseholdTask offered,
  String userId,
) => [
  for (final task in tasks)
    if (task.id != offered.id && !task.isCompleted)
      for (final participation in task.participations)
        if (participation.assignee != null &&
            participation.assignee!.userId != userId &&
            !participation.isCompleted)
          (task: task, participation: participation),
];

class ProposeSwapSheet extends ConsumerStatefulWidget {
  const ProposeSwapSheet({
    required this.householdId,
    required this.task,
    required this.mine,
    required this.userId,
    super.key,
  });
  final String householdId;
  final HouseholdTask task;
  final Participation mine;
  final String userId;
  @override
  ConsumerState<ProposeSwapSheet> createState() => _ProposeSwapSheetState();
}

class _ProposeSwapSheetState extends ConsumerState<ProposeSwapSheet> {
  final _message = TextEditingController();
  final _action = IdempotentAction();
  SwapCandidate? _chosen;
  bool _showErrors = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(swapActionsProvider(widget.householdId).notifier)
          .clearError(),
    );
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _choose(List<SwapCandidate> candidates) async {
    final chosen = await showTaskSheet<SwapCandidate>(
      context,
      (_) => SwapCandidateSheet(candidates: candidates),
    );
    if (chosen != null) setState(() => _chosen = chosen);
  }

  Future<void> _send() async {
    final chosen = _chosen;
    if (chosen == null) {
      setState(() => _showErrors = true);
      return;
    }
    final message = _message.text.trim();
    final created = await ref
        .read(swapActionsProvider(widget.householdId).notifier)
        .propose(
          offeredParticipationId: widget.mine.id,
          requestedParticipationId: chosen.participation.id,
          message: message.isEmpty ? null : message,
          actionKey: _action.key,
        );
    if (created != null && mounted) Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(swapActionsProvider(widget.householdId));
    final candidates = ref.watch(swapCandidatesProvider(widget.householdId));
    final chosen = _chosen;
    return SheetFrame(
      title: SwapStrings.propose,
      closable: true,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwapSideCard(
              label: SwapStrings.youGive,
              title: widget.task.title,
              detail: swapDetail(
                widget.task.dueDate,
                widget.task.dueTime,
                widget.task.estimatedDurationMinutes,
              ),
              person: widget.mine.assignee,
            ),
            const SizedBox(height: 8),
            const SwapDivider(),
            const SizedBox(height: 8),
            AsyncContent<List<HouseholdTask>>(
              value: candidates,
              onRetry: () =>
                  ref.invalidate(swapCandidatesProvider(widget.householdId)),
              builder: (tasks) {
                final options = swapCandidatesFor(
                  tasks,
                  widget.task,
                  widget.userId,
                );
                return chosen == null
                    ? SwapSideCard(
                        label: SwapStrings.otherGives,
                        title: SwapStrings.chooseTask,
                        detail: options.isEmpty
                            ? SwapStrings.noCandidates
                            : SwapStrings.chooseHint(options.length),
                        placeholder: true,
                        dashed: true,
                        trailing: const AppIcon(
                          AppIcons.chevronDown,
                          color: AppColors.iconSecondary,
                        ),
                        onTap: options.isEmpty ? null : () => _choose(options),
                      )
                    : SwapSideCard(
                        label: SwapStrings.gives(
                          chosen.participation.assignee!.displayName,
                        ),
                        title: chosen.task.title,
                        detail: swapDetail(
                          chosen.task.dueDate,
                          chosen.task.dueTime,
                          chosen.task.estimatedDurationMinutes,
                        ),
                        person: chosen.participation.assignee,
                        dashed: true,
                        trailing: const AppIcon(
                          AppIcons.chevronDown,
                          color: AppColors.iconSecondary,
                        ),
                        onTap: () => _choose(options),
                      );
              },
            ),
          ],
        ),
        if (_showErrors && chosen == null)
          const InfoBanner(
            message: SwapStrings.taskRequired,
            tone: BannerTone.danger,
            icon: AppIcons.alertCircle,
          )
        else
          const InfoBanner(
            message: SwapStrings.balanceNote,
            tone: BannerTone.warning,
            icon: AppIcons.balance,
          ),
        AppTextField(
          label: SwapStrings.message,
          controller: _message,
          hintText: SwapStrings.messageHint,
          maxLength: 200,
          maxLines: 2,
          compact: true,
          textCapitalization: TextCapitalization.sentences,
        ),
        if (actions.error != null) ErrorBanner(error: actions.error!),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: AppStrings.cancel,
                onPressed: actions.busy
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PrimaryButton(
                label: SwapStrings.send,
                compact: true,
                loading: actions.busy,
                onPressed: _send,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SwapCandidateSheet extends StatelessWidget {
  const SwapCandidateSheet({required this.candidates, super.key});
  final List<SwapCandidate> candidates;

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: SwapStrings.chooseTitle,
    closable: true,
    gap: 10,
    children: [
      for (final candidate in candidates)
        SwapSideCard(
          label: candidate.participation.assignee!.displayName,
          title: candidate.task.title,
          detail: swapDetail(
            candidate.task.dueDate,
            candidate.task.dueTime,
            candidate.task.estimatedDurationMinutes,
          ),
          person: candidate.participation.assignee,
          onTap: () => Navigator.of(context).pop(candidate),
        ),
    ],
  );
}
