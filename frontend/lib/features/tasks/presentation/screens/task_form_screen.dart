import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/error_messages.dart';
import '../../../../core/network/request_options.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_content.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/selectable_chip.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../../../households/domain/household_entities.dart';
import '../../../households/presentation/widgets/household_layout.dart';
import '../../domain/task_entities.dart';
import '../../domain/task_repository.dart';
import '../task_controllers.dart';
import '../task_strings.dart';
import '../widgets/task_sheets.dart';
import '../widgets/task_widgets.dart';

enum AssignmentMode { assigned, shared, free }

const durationPresets = [10, 20, 30, 45, 60];

class TaskFormScreen extends ConsumerWidget {
  const TaskFormScreen({required this.householdId, this.taskId, super.key});
  final String householdId;
  final String? taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (taskId == null) return _TaskForm(householdId: householdId);
    final task = ref.watch(taskDetailProvider(householdId, taskId!));
    return task.hasValue
        ? _TaskForm(householdId: householdId, task: task.requireValue)
        : HouseholdLayout(
            title: TaskStrings.editTask,
            child: AsyncContent<HouseholdTask>(
              value: task,
              onRetry: () =>
                  ref.invalidate(taskDetailProvider(householdId, taskId!)),
              builder: (_) => const SizedBox.shrink(),
            ),
          );
  }
}

class _TaskForm extends ConsumerStatefulWidget {
  const _TaskForm({required this.householdId, this.task});
  final String householdId;
  final HouseholdTask? task;
  @override
  ConsumerState<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends ConsumerState<_TaskForm> {
  late final _title = TextEditingController(text: widget.task?.title);
  late final _description = TextEditingController(
    text: widget.task?.description,
  );
  late TaskCategory? _category = widget.task == null
      ? null
      : TaskCategory(
          key: widget.task!.categoryKey,
          name: widget.task!.categoryName,
        );
  late DateTime _dueDate =
      widget.task?.dueDate ?? TaskDates.dateOnly(DateTime.now());
  late String? _dueTime = widget.task?.dueTime;
  late int _duration = widget.task?.estimatedDurationMinutes ?? 30;
  late int _effort = widget.task?.effort ?? 3;
  late int _mentalLoad = widget.task?.mentalLoad ?? 3;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  AssignmentMode _mode = AssignmentMode.assigned;
  final Set<String> _people = {};
  int _step = 1;
  bool _showErrors = false;
  IdempotentAction? _action;
  String? _actionFingerprint;

  bool get _editing => widget.task != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(taskActionsProvider(widget.householdId).notifier)
          .clearError(),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  String? get _titleError => _showErrors && _title.text.trim().isEmpty
      ? TaskStrings.titleRequired
      : null;

  bool get _detailsValid => _title.text.trim().isNotEmpty && _category != null;

  TaskDetails get _details => TaskDetails(
    title: _title.text,
    description: _description.text,
    categoryKey: _category!.key,
    dueDate: _dueDate,
    dueTime: _dueTime,
    estimatedDurationMinutes: _duration,
    effort: _effort,
    mentalLoad: _mentalLoad,
    priority: _priority,
  );

  TaskDraft _draft(String myUserId) => switch (_mode) {
    AssignmentMode.assigned => TaskDraft(
      details: _details,
      kind: TaskKind.individual,
      assigneeUserIds: _people.isEmpty ? [myUserId] : [_people.first],
    ),
    AssignmentMode.shared => TaskDraft(
      details: _details,
      kind: TaskKind.shared,
      participantCount: _people.length < 2 ? 2 : _people.length,
      assigneeUserIds: _people.toList(),
    ),
    AssignmentMode.free => TaskDraft(
      details: _details,
      kind: TaskKind.individual,
    ),
  };

  void _next() {
    if (_step == 1 && !_detailsValid) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _step++);
  }

  void _previous() {
    if (_step == 1) {
      householdBack(context);
    } else {
      setState(() => _step--);
    }
  }

  Future<void> _pickCategory() async {
    final categories = await ref.read(taskCategoriesProvider.future);
    if (!mounted) return;
    final chosen = await showTaskSheet<TaskCategory>(
      context,
      (_) => CategorySheet(categories: categories, selected: _category?.key),
    );
    if (chosen != null) setState(() => _category = chosen);
  }

  Future<void> _pickDate() async {
    final today = TaskDates.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickTime() async {
    final current = _dueTime == null
        ? const TimeOfDay(hour: 12, minute: 0)
        : TimeOfDay(
            hour: int.parse(_dueTime!.substring(0, 2)),
            minute: int.parse(_dueTime!.substring(3, 5)),
          );
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) {
      setState(
        () => _dueTime =
            '${picked.hour.toString().padLeft(2, '0')}:'
            '${picked.minute.toString().padLeft(2, '0')}',
      );
    }
  }

  Future<void> _create(String myUserId) async {
    if (_mode == AssignmentMode.shared && _people.isEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    final draft = _draft(myUserId);
    final fingerprint = draft.toRequest().toString();
    if (_action == null || fingerprint != _actionFingerprint) {
      _action = IdempotentAction();
      _actionFingerprint = fingerprint;
    }
    final created = await ref
        .read(taskActionsProvider(widget.householdId).notifier)
        .create(draft, _action!.key);
    if (created == null || !mounted) return;
    context.pushReplacementNamed(
      RouteNames.taskDetail,
      pathParameters: {'taskId': created.id},
    );
  }

  Future<void> _save() async {
    if (!_detailsValid) {
      setState(() => _showErrors = true);
      return;
    }
    final task = widget.task!;
    final request = _details.toRequest();
    final current = {
      'title': task.title,
      'description': task.description,
      'category_key': task.categoryKey,
      'due_date': formatLocalDate(task.dueDate),
      'due_time': task.dueTime,
      'estimated_duration_minutes': task.estimatedDurationMinutes,
      'effort': task.effort,
      'mental_load': task.mentalLoad,
      'priority': task.priority.name,
    };
    final changes = {
      for (final entry in request.entries)
        if (current[entry.key] != entry.value) entry.key: entry.value,
    };
    if (task.categoryKey != _category!.key && task.activityKey != null) {
      changes['activity_key'] = null;
    }
    if (changes.isEmpty) {
      householdBack(context);
      return;
    }
    final saved = await ref
        .read(taskActionsProvider(widget.householdId).notifier)
        .update(task, changes);
    if (saved != null && mounted) householdBack(context);
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(taskActionsProvider(widget.householdId));
    final household = ref.watch(taskHouseholdProvider(widget.householdId));
    final me = household.valueOrNull?.members
        .where((member) => member.isMe)
        .firstOrNull;
    final error = actions.error;
    final footer = _editing
        ? PrimaryButton(
            label: TaskStrings.saveChanges,
            loading: actions.busy,
            onPressed: _save,
          )
        : FooterActions(
            children: [
              if (_step > 1)
                SecondaryButton(
                  label: TaskStrings.back,
                  onPressed: actions.busy ? null : _previous,
                ),
              if (_step < 3)
                PrimaryButton(
                  label: TaskStrings.continueLabel,
                  compact: _step > 1,
                  onPressed: _next,
                )
              else
                PrimaryButton(
                  label: TaskStrings.createTask,
                  compact: true,
                  loading: actions.busy,
                  onPressed: me == null ? null : () => _create(me.userId),
                ),
            ],
          );
    return HouseholdLayout(
      title: _editing ? TaskStrings.editTask : TaskStrings.newTask,
      step: _editing ? null : _step,
      busy: actions.busy,
      onBack: _editing ? null : _previous,
      footer: footer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_editing || _step == 1) _detailsStep(),
          if (!_editing && _step == 2) _weightStep(),
          if (!_editing && _step == 3)
            AsyncContent<HouseholdDetail>(
              value: household,
              onRetry: () =>
                  ref.invalidate(taskHouseholdProvider(widget.householdId)),
              builder: _assignmentStep,
            ),
          if (error != null) ...[
            const SizedBox(height: 16),
            ErrorBanner(error: error),
          ],
        ],
      ),
    );
  }

  Widget _detailsStep() {
    final apiError = ref.watch(taskActionsProvider(widget.householdId)).error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: TaskStrings.name,
          controller: _title,
          hintText: TaskStrings.nameHint,
          helperText: TaskStrings.nameHelp,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          errorText: _titleError ?? ErrorMessages.field(apiError, 'body.title'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        _PickerField(
          label: TaskStrings.category,
          value: _category?.name,
          placeholder: TaskStrings.chooseCategory,
          error: _showErrors && _category == null
              ? TaskStrings.categoryRequired
              : ErrorMessages.field(apiError, 'body.category_key'),
          onTap: _pickCategory,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: TaskStrings.description,
          controller: _description,
          hintText: TaskStrings.descriptionHint,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          errorText: ErrorMessages.field(apiError, 'body.description'),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _PickerField(
                label: TaskStrings.date,
                value: TaskStrings.shortDate(_dueDate),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PickerField(
                label: TaskStrings.time,
                value: _dueTime ?? TaskStrings.noTime,
                onTap: _pickTime,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _weightStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(TaskStrings.weightTitle, style: AppTypography.titleLarge),
      ),
      const SizedBox(height: 8),
      Text(TaskStrings.weightBody, style: AppTypography.bodySmall),
      const SizedBox(height: 20),
      Row(
        children: [
          const Expanded(
            child: Text(
              TaskStrings.durationLabel,
              style: AppTypography.labelLarge,
            ),
          ),
          Text(
            TaskStrings.duration(_duration),
            style: AppTypography.labelMedium.copyWith(color: AppColors.brand),
          ),
        ],
      ),
      Wrap(
        spacing: 8,
        children: [
          for (final minutes in durationPresets)
            SelectableChip(
              label: TaskStrings.duration(minutes),
              selected: _duration == minutes,
              onSelected: (_) => setState(() => _duration = minutes),
            ),
        ],
      ),
      const SizedBox(height: 20),
      ScaleSelector(
        label: TaskStrings.effort,
        value: _effort,
        help: TaskStrings.effortHelp,
        onChanged: (value) => setState(() => _effort = value),
      ),
      const SizedBox(height: 20),
      ScaleSelector(
        label: TaskStrings.mentalLoad,
        value: _mentalLoad,
        help: TaskStrings.mentalLoadHelp,
        onChanged: (value) => setState(() => _mentalLoad = value),
      ),
      const SizedBox(height: 20),
      const Text(TaskStrings.priority, style: AppTypography.labelLarge),
      Wrap(
        spacing: 8,
        children: [
          for (final priority in TaskPriority.values)
            SelectableChip(
              label: TaskStrings.priorityLabel(priority),
              selected: _priority == priority,
              onSelected: (_) => setState(() => _priority = priority),
            ),
        ],
      ),
    ],
  );

  Widget _assignmentStep(HouseholdDetail household) {
    final isAdmin = household.myRole == MemberRole.admin;
    final members = [
      for (final member in household.members)
        if (isAdmin || member.isMe) member,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(TaskStrings.whoTitle, style: AppTypography.titleLarge),
        ),
        const SizedBox(height: 16),
        for (final (mode, title, body, icon) in const [
          (
            AssignmentMode.assigned,
            TaskStrings.assigned,
            TaskStrings.assignedBody,
            AppIcons.heart,
          ),
          (
            AssignmentMode.shared,
            TaskStrings.shared,
            TaskStrings.sharedBody,
            AppIcons.handHeart,
          ),
          (
            AssignmentMode.free,
            TaskStrings.free,
            TaskStrings.freeBody,
            AppIcons.plus,
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ChoiceCard(
              title: title,
              body: body,
              icon: icon,
              selected: _mode == mode,
              onTap: () => setState(() {
                _mode = mode;
                if (mode == AssignmentMode.free) _people.clear();
                if (mode == AssignmentMode.assigned && _people.length > 1) {
                  final first = _people.first;
                  _people
                    ..clear()
                    ..add(first);
                }
              }),
            ),
          ),
        if (_mode != AssignmentMode.free) ...[
          const SizedBox(height: 8),
          Text(
            _mode == AssignmentMode.assigned
                ? TaskStrings.chooseAssignee
                : TaskStrings.choosePeople,
            style: AppTypography.labelMedium,
          ),
          const SizedBox(height: 10),
          if (!isAdmin) ...[
            const InfoBanner(message: TaskStrings.onlyAdminsAssign),
            const SizedBox(height: 10),
          ],
          for (final member in members)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _MemberChoice(
                member: member,
                selected:
                    _people.contains(member.userId) ||
                    (_mode == AssignmentMode.assigned &&
                        _people.isEmpty &&
                        member.isMe),
                onTap: () => setState(() {
                  if (_mode == AssignmentMode.assigned) {
                    _people
                      ..clear()
                      ..add(member.userId);
                  } else if (!_people.remove(member.userId)) {
                    _people.add(member.userId);
                  }
                }),
              ),
            ),
          if (_showErrors && _people.isEmpty)
            Text(
              TaskStrings.chooseSomeone,
              style: AppTypography.bodySmall.copyWith(color: AppColors.danger),
            ),
        ],
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.onTap,
    this.value,
    this.placeholder,
    this.error,
  });
  final String label;
  final String? value;
  final String? placeholder;
  final String? error;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(label, style: AppTypography.fieldLabel),
      const SizedBox(height: 8),
      Semantics(
        button: true,
        label: '$label: ${value ?? placeholder ?? ''}',
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.large),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: error == null ? AppColors.surface : AppColors.dangerSubtle,
              borderRadius: BorderRadius.circular(AppRadius.large),
              border: Border.all(
                color: error == null
                    ? AppColors.border
                    : AppColors.borderDanger,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? placeholder ?? '',
                    style: AppTypography.fieldInputCompact.copyWith(
                      color: value == null
                          ? AppColors.textTertiary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const AppIcon(
                  AppIcons.chevronDown,
                  color: AppColors.iconSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
      if (error != null) ...[
        const SizedBox(height: 6),
        Text(
          error!,
          style: AppTypography.bodySmall.copyWith(color: AppColors.danger),
        ),
      ],
    ],
  );
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.title,
    required this.body,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String body;
  final AppIcons icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: '$title. $body',
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandSubtle : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.large),
          border: Border.all(
            color: selected ? AppColors.borderSelected : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.brand : AppColors.iconTertiary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: selected ? AppColors.brand : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: AppTypography.bodySmall),
                ],
              ),
            ),
            AppIcon(icon, color: AppColors.iconSecondary),
          ],
        ),
      ),
    ),
  );
}

class _MemberChoice extends StatelessWidget {
  const _MemberChoice({
    required this.member,
    required this.selected,
    required this.onTap,
  });
  final Member member;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: member.displayName,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.large),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.large),
          border: Border.all(
            color: selected ? AppColors.borderSelected : AppColors.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            PersonAvatar(
              person: TaskPerson(
                userId: member.userId,
                displayName: member.displayName,
                avatar: member.avatar,
                isActive: true,
              ),
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(member.displayName, style: AppTypography.labelLarge),
            ),
            if (selected)
              const AppIcon(AppIcons.check, color: AppColors.iconBrand),
          ],
        ),
      ),
    ),
  );
}
