import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/request_options.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../households/domain/household_entities.dart';
import '../../../tasks/presentation/task_controllers.dart';
import '../../../tasks/presentation/task_strings.dart';
import '../../../tasks/presentation/widgets/task_sheets.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';
import '../../domain/task_comment.dart';
import '../comment_controller.dart';
import '../comment_strings.dart';

enum CommentAction { edit, delete, moderate }

class TaskCommentsSection extends ConsumerStatefulWidget {
  const TaskCommentsSection({
    required this.householdId,
    required this.taskId,
    required this.userId,
    super.key,
  });
  final String householdId;
  final String taskId;
  final String? userId;
  @override
  ConsumerState<TaskCommentsSection> createState() =>
      _TaskCommentsSectionState();
}

class _TaskCommentsSectionState extends ConsumerState<TaskCommentsSection> {
  final _text = TextEditingController();
  IdempotentAction? _action;
  String? _actionText;
  bool _sending = false;
  AppException? _error;

  TaskCommentsProvider get _provider =>
      taskCommentsProvider(widget.householdId, widget.taskId);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _report(Future<AppException?> operation) async {
    final error = await operation;
    if (mounted) setState(() => _error = error);
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (text.isEmpty || _sending) return;
    if (_action == null || _actionText != text) {
      _action = IdempotentAction();
      _actionText = text;
    }
    setState(() => _sending = true);
    final error = await ref.read(_provider.notifier).send(text, _action!.key);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _error = error;
      if (error == null) {
        _text.clear();
        _action = null;
      }
    });
  }

  Future<void> _openActions(TaskComment comment, bool isAdmin) async {
    final mine = comment.author.userId == widget.userId;
    final choice = await showTaskSheet<CommentAction>(
      context,
      (_) => CommentActionsSheet(canChange: mine, canModerate: isAdmin),
    );
    if (!mounted || choice == null) return;
    final controller = ref.read(_provider.notifier);
    switch (choice) {
      case CommentAction.edit:
        final text = await showTaskSheet<String>(
          context,
          (_) => CommentTextSheet(
            title: CommentStrings.edit,
            label: CommentStrings.text,
            action: CommentStrings.save,
            initial: comment.text ?? '',
            maxLength: 1000,
          ),
        );
        if (text != null) await _report(controller.edit(comment.id, text));
      case CommentAction.delete:
        await _report(controller.remove(comment.id));
      case CommentAction.moderate:
        final reason = await showTaskSheet<String>(
          context,
          (_) => const CommentTextSheet(
            title: CommentStrings.moderate,
            label: CommentStrings.reason,
            hint: CommentStrings.reasonHint,
            action: CommentStrings.hide,
            maxLength: 200,
          ),
        );
        if (reason != null) {
          await _report(controller.moderate(comment.id, reason));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(_provider);
    final isAdmin =
        ref
            .watch(taskHouseholdProvider(widget.householdId))
            .valueOrNull
            ?.myRole ==
        MemberRole.admin;
    final items = comments.valueOrNull ?? const <TaskComment>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          label: CommentStrings.coordination,
          count: comments.hasValue ? items.length : null,
        ),
        const SizedBox(height: 16),
        if (comments.hasError && !comments.hasValue) ...[
          ErrorBanner(
            error: comments.error is AppException
                ? comments.error! as AppException
                : const UnexpectedException(),
            onRetry: () => ref.invalidate(_provider),
          ),
          const SizedBox(height: 16),
        ] else if (comments.hasValue && items.isEmpty) ...[
          Text(
            CommentStrings.empty,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 16),
        ],
        for (final comment in items) ...[
          CommentCard(
            comment: comment,
            onLongPress:
                !comment.moderated &&
                    (isAdmin || comment.author.userId == widget.userId)
                ? () => _openActions(comment, isAdmin)
                : null,
          ),
          const SizedBox(height: 16),
        ],
        CommentComposer(controller: _text, sending: _sending, onSend: _send),
        if (_error != null) ...[
          const SizedBox(height: 12),
          ErrorBanner(error: _error!),
        ],
      ],
    );
  }
}

class CommentCard extends StatelessWidget {
  const CommentCard({required this.comment, this.onLongPress, super.key});
  final TaskComment comment;
  final VoidCallback? onLongPress;

  String _time(DateTime moment) {
    final local = moment.toLocal();
    final day = TaskStrings.relativeDay(
      TaskDates.dateOnly(local),
      TaskDates.dateOnly(DateTime.now()),
    );
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day $hour:$minute';
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      PersonAvatar(person: comment.author, size: 32),
      const SizedBox(width: 10),
      Expanded(
        child: Semantics(
          hint: onLongPress == null ? null : CommentStrings.actions,
          child: Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onLongPress: onLongPress,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            comment.author.displayName,
                            style: AppTypography.bodySmall.copyWith(
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          [
                            _time(comment.createdAt),
                            if (comment.editedAt != null) CommentStrings.edited,
                          ].join(' · '),
                          style: AppTypography.dataSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment.moderated
                          ? CommentStrings.moderated
                          : comment.text ?? '',
                      style: AppTypography.bodySmall.copyWith(
                        color: comment.moderated
                            ? AppColors.textTertiary
                            : AppColors.textSecondary,
                        fontStyle: comment.moderated ? FontStyle.italic : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class CommentComposer extends StatelessWidget {
  const CommentComposer({
    required this.controller,
    required this.sending,
    required this.onSend,
    super.key,
  });
  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 48),
    padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.borderStrong),
    ),
    child: Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 4,
            maxLength: 1000,
            enabled: !sending,
            textCapitalization: TextCapitalization.sentences,
            style: AppTypography.bodyMedium,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              counterText: '',
              hintText: CommentStrings.placeholder,
              hintStyle: AppTypography.bodyMedium.copyWith(
                color: AppColors.textDisabled,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Semantics(
          button: true,
          label: CommentStrings.send,
          excludeSemantics: true,
          child: Material(
            color: AppColors.brand,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: sending ? null : onSend,
              borderRadius: BorderRadius.circular(10),
              child: SizedBox.square(
                dimension: 34,
                child: Center(
                  child: sending
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const AppIcon(AppIcons.send, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class CommentActionsSheet extends StatelessWidget {
  const CommentActionsSheet({
    required this.canChange,
    required this.canModerate,
    super.key,
  });
  final bool canChange;
  final bool canModerate;

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: CommentStrings.actions,
    children: [
      SheetActionGroup(
        actions: [
          if (canChange)
            SheetAction(
              icon: AppIcons.pencil,
              iconColor: AppColors.iconBrand,
              iconBackground: AppColors.categoryOneSubtle,
              title: CommentStrings.edit,
              body: CommentStrings.editBody,
              onTap: () => Navigator.of(context).pop(CommentAction.edit),
            ),
          if (canModerate && !canChange)
            SheetAction(
              icon: AppIcons.eyeOff,
              iconColor: AppColors.iconWarning,
              iconBackground: AppColors.warningSubtle,
              title: CommentStrings.moderate,
              body: CommentStrings.moderateBody,
              onTap: () => Navigator.of(context).pop(CommentAction.moderate),
            ),
          if (canChange)
            SheetAction(
              icon: AppIcons.trash,
              iconColor: AppColors.iconDanger,
              iconBackground: AppColors.dangerSubtle,
              title: CommentStrings.delete,
              body: CommentStrings.deleteBody,
              danger: true,
              showChevron: false,
              onTap: () => Navigator.of(context).pop(CommentAction.delete),
            ),
        ],
      ),
    ],
  );
}

class CommentTextSheet extends StatefulWidget {
  const CommentTextSheet({
    required this.title,
    required this.label,
    required this.action,
    required this.maxLength,
    this.initial = '',
    this.hint,
    super.key,
  });
  final String title;
  final String label;
  final String action;
  final int maxLength;
  final String initial;
  final String? hint;
  @override
  State<CommentTextSheet> createState() => _CommentTextSheetState();
}

class _CommentTextSheetState extends State<CommentTextSheet> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SheetFrame(
      title: widget.title,
      children: [
        AppTextField(
          label: widget.label,
          controller: _text,
          hintText: widget.hint,
          maxLength: widget.maxLength,
          maxLines: 4,
          compact: true,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
        ),
        SheetButtons(
          primary: PrimaryButton(
            label: widget.action,
            compact: true,
            onPressed: _text.text.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop(_text.text.trim()),
          ),
          busy: false,
        ),
      ],
    ),
  );
}
