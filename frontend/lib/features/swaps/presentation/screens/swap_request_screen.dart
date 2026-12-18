import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/request_options.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../households/presentation/widgets/household_layout.dart';
import '../../../tasks/domain/task_entities.dart';
import '../../../tasks/presentation/task_controllers.dart';
import '../../../tasks/presentation/task_strings.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';
import '../../domain/swap_request.dart';
import '../swap_controllers.dart';
import '../swap_strings.dart';
import '../widgets/swap_widgets.dart';

class SwapRequestScreen extends ConsumerStatefulWidget {
  const SwapRequestScreen({
    required this.householdId,
    required this.swapId,
    super.key,
  });
  final String householdId;
  final String swapId;
  @override
  ConsumerState<SwapRequestScreen> createState() => _SwapRequestScreenState();
}

class _SwapRequestScreenState extends ConsumerState<SwapRequestScreen> {
  final _accept = IdempotentAction();

  SwapActions get _actions =>
      ref.read(swapActionsProvider(widget.householdId).notifier);

  Widget? _footer(SwapRequest request, String? userId, bool busy) {
    if (!request.isPending) return null;
    if (request.isFrom(userId)) {
      return SecondaryButton(
        label: SwapStrings.cancel,
        leadingIcon: AppIcons.trash,
        danger: true,
        loading: busy,
        onPressed: () => _actions.cancel(request.id),
      );
    }
    if (!request.canAnswer(userId)) return null;
    return Row(
      children: [
        if (request.recipient != null) ...[
          Expanded(
            child: SecondaryButton(
              label: SwapStrings.decline,
              onPressed: busy ? null : () => _actions.decline(request.id),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: PrimaryButton(
            label: SwapStrings.accept,
            compact: true,
            leadingIcon: AppIcons.check,
            loading: busy,
            onPressed: () => _actions.accept(request.id, _accept.key),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(
      swapDetailProvider(widget.householdId, widget.swapId),
    );
    final actions = ref.watch(swapActionsProvider(widget.householdId));
    final userId = ref.watch(
      sessionControllerProvider.select((session) => session.user?.id),
    );
    final request = value.valueOrNull;
    HouseholdTask? taskFor(SwapSide? side) => side == null
        ? null
        : ref
              .watch(taskDetailProvider(widget.householdId, side.taskId))
              .valueOrNull;
    final offered = taskFor(request?.offered);
    final requestedTask = taskFor(request?.requested);
    return HouseholdLayout(
      title: SwapStrings.title,
      busy: actions.busy,
      footer: request == null ? null : _footer(request, userId, actions.busy),
      child: AsyncContent<SwapRequest>(
        value: value,
        onRetry: () => ref.invalidate(
          swapDetailProvider(widget.householdId, widget.swapId),
        ),
        builder: (request) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwapStatusCard(request: request, userId: userId),
            if (actions.error != null) ...[
              const SizedBox(height: 16),
              ErrorBanner(error: actions.error!),
            ],
            const SizedBox(height: 20),
            const SectionLabel(label: SwapStrings.theSwap),
            const SizedBox(height: 16),
            _SideCard(
              task: offered,
              side: request.offered,
              person: request.requester,
            ),
            if (request.requested case final requested?) ...[
              const SizedBox(height: 8),
              const SwapDivider(),
              const SizedBox(height: 8),
              _SideCard(
                task: requestedTask,
                side: requested,
                person: request.recipient,
              ),
              if (request.isPending &&
                  offered != null &&
                  requestedTask != null &&
                  request.recipient != null)
                SwapImpact(
                  offered: offered,
                  requested: requestedTask,
                  requester: request.requester,
                  recipient: request.recipient!,
                ),
            ],
            if (request.message case final message?) ...[
              const SizedBox(height: 20),
              const SectionLabel(label: SwapStrings.theMessage),
              const SizedBox(height: 16),
              _MessageBubble(author: request.requester, text: message),
            ],
          ],
        ),
      ),
    );
  }
}

class _SideCard extends StatelessWidget {
  final HouseholdTask? task;
  const _SideCard({
    required this.task,
    required this.side,
    required this.person,
  });
  final SwapSide side;
  final TaskPerson? person;
  @override
  Widget build(BuildContext context) => SwapSideCard(
    label: person == null
        ? SwapStrings.anyone
        : SwapStrings.gives(person!.displayName),
    title: side.title,
    detail: [
      TaskStrings.shortDate(side.dueDate),
      if (task != null) SwapStrings.points(participationPoints(task!)),
    ].join(' · '),
    person: person,
  );
}

class SwapStatusCard extends StatelessWidget {
  const SwapStatusCard({
    required this.request,
    required this.userId,
    super.key,
  });
  final SwapRequest request;
  final String? userId;

  String get _answerer => request.recipient?.displayName ?? SwapStrings.anyone;

  ({String title, Color background, Color border, Color accent, AppIcons icon})
  get _look => switch (request.status) {
    SwapStatus.pending => (
      title: request.isFrom(userId)
          ? SwapStrings.waitingFor(_answerer)
          : SwapStrings.proposedBy(request.requester.displayName),
      background: AppColors.warningSubtle,
      border: AppColors.borderWarning,
      accent: AppColors.warning,
      icon: AppIcons.clock,
    ),
    SwapStatus.accepted => (
      title: SwapStrings.accepted,
      background: AppColors.successSubtle,
      border: AppColors.borderSuccess,
      accent: AppColors.success,
      icon: AppIcons.check,
    ),
    SwapStatus.declined => (
      title: SwapStrings.declined,
      background: AppColors.surface,
      border: AppColors.border,
      accent: AppColors.iconTertiary,
      icon: AppIcons.close,
    ),
    SwapStatus.cancelled => (
      title: SwapStrings.cancelled,
      background: AppColors.surface,
      border: AppColors.border,
      accent: AppColors.iconTertiary,
      icon: AppIcons.close,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final look = _look;
    final answered = request.status != SwapStatus.pending;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: look.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: look.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: look.accent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AppIcon(look.icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(look.title, style: AppTypography.cardTitle),
                    const SizedBox(height: 2),
                    Text(
                      SwapStrings.sentAgo(request.createdAt, DateTime.now()),
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (request.isPending) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const _Step(
                  label: SwapStrings.stepSent,
                  state: _StepState.done,
                ),
                _Step(
                  label: SwapStrings.stepAnswer(_answerer),
                  state: answered ? _StepState.done : _StepState.current,
                ),
                const _Step(
                  label: SwapStrings.stepApplied,
                  state: _StepState.next,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              SwapStrings.pendingBody,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _StepState { done, current, next }

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.state});
  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 2,
                color: state == _StepState.done
                    ? Colors.transparent
                    : AppColors.warning,
              ),
            ),
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (state) {
                  _StepState.done => AppColors.success,
                  _StepState.current => AppColors.warning,
                  _StepState.next => AppColors.surface,
                },
                border: state == _StepState.next
                    ? Border.all(color: AppColors.border, width: 1.5)
                    : null,
              ),
              child: switch (state) {
                _StepState.done => const AppIcon(
                  AppIcons.check,
                  size: 14,
                  color: Colors.white,
                ),
                _StepState.current => Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
                _StepState.next => null,
              },
            ),
            Expanded(
              child: Container(
                height: 2,
                color: state == _StepState.next
                    ? Colors.transparent
                    : AppColors.border,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(
            color: state == _StepState.next
                ? AppColors.textTertiary
                : AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.author, required this.text});
  final TaskPerson author;
  final String text;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PersonAvatar(person: author, size: 32),
      const SizedBox(width: 10),
      Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                author.displayName,
                style: AppTypography.bodySmall.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
