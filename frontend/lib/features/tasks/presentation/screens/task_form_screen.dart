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
import '../../../../core/widgets/step_header.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../../../households/domain/household_entities.dart';
import '../../../households/presentation/widgets/household_layout.dart';
import '../../../load/presentation/load_providers.dart';
import '../../../routines/presentation/routine_actions.dart';
import '../../../routines/presentation/routine_plan.dart';
import '../../../routines/presentation/routine_strings.dart';
import '../../../routines/presentation/widgets/routine_widgets.dart';
import '../../domain/task_entities.dart';
import '../../domain/task_repository.dart';
import '../task_controllers.dart';
import '../task_strings.dart';
import '../widgets/task_sheets.dart';
import '../widgets/task_widgets.dart';

enum AssignmentMode { assigned, shared, free }

const durationPresets = [10, 20, 35, 45, 60];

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
  final _today = TaskDates.dateOnly(DateTime.now());
  late DateTime _dueDate = widget.task?.dueDate ?? _today;
  late String? _dueTime = widget.task?.dueTime;
  late int _duration = widget.task?.estimatedDurationMinutes ?? 35;
  late int _effort = widget.task?.effort ?? 3;
  late int _mentalLoad = widget.task?.mentalLoad ?? 3;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.medium;
  AssignmentMode _mode = AssignmentMode.assigned;
  final Set<String> _people = {};
  bool _routine = false;
  RoutinePlan? _plan;
  int _step = 1;
  bool _showErrors = false;
  IdempotentAction? _action;
  String? _actionFingerprint;

  bool get _editing => widget.task != null;
  bool get _planningRoutine => _routine && _step == 3;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(taskActionsProvider(widget.householdId).notifier).clearError();
      ref
          .read(routineActionsProvider(widget.householdId).notifier)
          .clearError();
    });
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

  bool get _dirty =>
      !_editing &&
      (_title.text.isNotEmpty ||
          _description.text.isNotEmpty ||
          _category != null ||
          _dueDate != _today ||
          _dueTime != null ||
          _routine ||
          _duration != 35 ||
          _effort != 3 ||
          _mentalLoad != 3 ||
          _priority != TaskPriority.medium ||
          _people.isNotEmpty ||
          _mode != AssignmentMode.assigned ||
          _plan != null);

  Future<void> _close({bool unplanned = false}) async {
    if (_dirty) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text(TaskStrings.discardTitle),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(TaskStrings.keepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(TaskStrings.discard),
            ),
          ],
        ),
      );
      if (!mounted || discard != true) return;
    }
    if (unplanned) {
      context.pushReplacementNamed(RouteNames.taskUnplanned);
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(RouteNames.tasks);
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

  RoutinePlan _resolvedPlan(HouseholdDetail household) =>
      (_plan ?? RoutinePlan.initial(_dueDate)).withMembers(household);

  Future<void> _createRoutine(
    HouseholdDetail household,
    String myUserId,
  ) async {
    final plan = _resolvedPlan(household);
    if (!plan.isValid) {
      setState(() => _showErrors = true);
      return;
    }
    final draft = plan.draft(_details, myUserId);
    final fingerprint = draft.toRequest().toString();
    if (_action == null || fingerprint != _actionFingerprint) {
      _action = IdempotentAction();
      _actionFingerprint = fingerprint;
    }
    final created = await ref
        .read(routineActionsProvider(widget.householdId).notifier)
        .create(draft, _action!.key);
    if (created == null || !mounted) return;
    context.goNamed(RouteNames.tasks);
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
    final taskActions = ref.watch(taskActionsProvider(widget.householdId));
    final routineActions = ref.watch(
      routineActionsProvider(widget.householdId),
    );
    final actions = _routine ? routineActions : taskActions;
    final household = ref.watch(taskHouseholdProvider(widget.householdId));
    final me = household.valueOrNull?.members
        .where((member) => member.isMe)
        .firstOrNull;
    final error = _routine && _step < 3 ? null : actions.error;
    final footer = _editing
        ? PrimaryButton(
            label: TaskStrings.saveChanges,
            compact: true,
            loading: actions.busy,
            onPressed: _save,
          )
        : FooterActions(
            children: [
              if (_step > 1)
                SecondaryButton(
                  label: TaskStrings.back,
                  onPressed: actions.busy
                      ? null
                      : () => setState(() => _step--),
                ),
              if (_planningRoutine)
                PrimaryButton(
                  label: RoutineStrings.createRoutine,
                  compact: true,
                  leadingIcon: AppIcons.check,
                  loading: actions.busy,
                  onPressed: me == null
                      ? null
                      : () => _createRoutine(household.requireValue, me.userId),
                )
              else if (_step < 3)
                PrimaryButton(
                  label: TaskStrings.continueLabel,
                  compact: true,
                  onPressed: _next,
                )
              else
                PrimaryButton(
                  label: TaskStrings.createTask,
                  compact: true,
                  leadingIcon: AppIcons.check,
                  loading: actions.busy,
                  onPressed: me == null ? null : () => _create(me.userId),
                ),
            ],
          );
    final layout = HouseholdLayout(
      title: _editing
          ? TaskStrings.editTask
          : _planningRoutine
          ? RoutineStrings.newRoutine
          : TaskStrings.newTask,
      step: _editing || _planningRoutine ? null : _step,
      busy: actions.busy,
      showBack: _editing,
      trailing: _editing || actions.busy
          ? null
          : HeaderIconButton(
              icon: AppIcons.close,
              tooltip: TaskStrings.closeTask,
              onPressed: () => _close(),
            ),
      footer: footer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_editing || _step == 1) _detailsStep(),
          if (!_editing && _step == 2) _weightStep(),
          if (_planningRoutine)
            AsyncContent<HouseholdDetail>(
              value: household,
              onRetry: () =>
                  ref.invalidate(taskHouseholdProvider(widget.householdId)),
              builder: (detail) => RoutinePlanStep(
                plan: _resolvedPlan(detail),
                household: detail,
                title: _title.text.trim(),
                categoryKey: _category!.key,
                startsOn: _dueDate,
                showErrors: _showErrors,
                onChanged: (plan) => setState(() => _plan = plan),
              ),
            ),
          if (!_editing && _step == 3 && !_routine)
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
    if (_editing) return layout;
    return PopScope(
      canPop: !_dirty && !actions.busy,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !actions.busy) unawaited(_close());
      },
      child: layout,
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
          compact: true,
          textCapitalization: TextCapitalization.sentences,
          errorText: _titleError ?? ErrorMessages.field(apiError, 'body.title'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 16),
        PickerField(
          label: TaskStrings.category,
          value: _category?.name,
          placeholder: TaskStrings.chooseCategory,
          leading: _category == null
              ? null
              : CategoryBadge(
                  categoryKey: _category!.key,
                  size: 32,
                  iconSize: 18,
                  radius: 9,
                ),
          trailing: AppIcons.chevronDown,
          error: _showErrors && _category == null
              ? TaskStrings.categoryRequired
              : ErrorMessages.field(apiError, 'body.category_key'),
          onTap: _pickCategory,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: TaskStrings.description,
          controller: _description,
          onChanged: (_) => setState(() {}),
          hintText: TaskStrings.descriptionHint,
          maxLength: 500,
          compact: true,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          errorText: ErrorMessages.field(apiError, 'body.description'),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: PickerField(
                label: _routine ? RoutineStrings.startsOn : TaskStrings.date,
                value: TaskStrings.shortDate(_dueDate),
                icon: AppIcons.calendar,
                onTap: _pickDate,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PickerField(
                label: TaskStrings.time,
                value: _dueTime ?? TaskStrings.noTime,
                icon: AppIcons.clock,
                onTap: _pickTime,
              ),
            ),
          ],
        ),
        if (!_editing) ...[
          const SizedBox(height: 16),
          RoutineSwitchCard(
            value: _routine,
            onChanged: (value) => setState(() {
              _routine = value;
              _showErrors = false;
            }),
          ),
          const SizedBox(height: 16),
          _UnplannedEntryCard(onTap: () => _close(unplanned: true)),
        ],
      ],
    );
  }

  Future<void> _pickDuration() async {
    final minutes = await showTaskSheet<int>(
      context,
      (_) => DurationSheet(initial: _duration),
    );
    if (minutes != null) setState(() => _duration = minutes);
  }

  Widget _weightStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(TaskStrings.weightTitle, style: AppTypography.titleLarge),
      ),
      const SizedBox(height: 16),
      Text(
        TaskStrings.weightBody,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
      ),
      const SizedBox(height: 16),
      WeightSection(
        icon: AppIcons.clock,
        title: TaskStrings.durationLabel,
        gap: 10,
        trailing: Text(
          TaskStrings.duration(_duration),
          style: AppTypography.metric.copyWith(height: 22 / 18),
        ),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final minutes in durationPresets)
                _DurationChip(
                  label: TaskStrings.duration(minutes),
                  selected: _duration == minutes,
                  onTap: () => setState(() => _duration = minutes),
                ),
              _DurationChip(
                label: TaskStrings.otherDuration,
                selected: !durationPresets.contains(_duration),
                onTap: _pickDuration,
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 16),
      WeightSection(
        icon: AppIcons.balance,
        title: TaskStrings.effort,
        trailing: ValueTag(TaskStrings.scaleLabel(_effort)),
        children: [
          ScaleBoxes(
            label: TaskStrings.effort,
            value: _effort,
            onChanged: (value) => setState(() => _effort = value),
          ),
          const _ScaleEnds(TaskStrings.lowScale, TaskStrings.highScale),
          Text(
            TaskStrings.effortHelp,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      WeightSection(
        icon: AppIcons.brain,
        title: TaskStrings.mentalLoad,
        trailing: ValueTag(TaskStrings.feminineScaleLabel(_mentalLoad)),
        children: [
          ScaleBoxes(
            label: TaskStrings.mentalLoad,
            value: _mentalLoad,
            onChanged: (value) => setState(() => _mentalLoad = value),
          ),
          const _ScaleEnds(
            TaskStrings.lowMentalLoad,
            TaskStrings.highMentalLoad,
          ),
          Text(
            TaskStrings.mentalLoadHelp,
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      WeightSection(
        icon: AppIcons.alert,
        title: TaskStrings.priority,
        children: [
          Row(
            children: [
              for (final (index, priority) in TaskPriority.values.indexed) ...[
                if (index > 0) const SizedBox(width: 8),
                Expanded(
                  child: _PriorityOption(
                    label: TaskStrings.priorityLabel(priority),
                    selected: _priority == priority,
                    onTap: () => setState(() => _priority = priority),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    ],
  );

  Widget _assignmentStep(HouseholdDetail household) {
    final week = ref.watch(currentWeekLoadProvider).valueOrNull;
    final loads = {
      if (week != null)
        for (final item in week.members)
          item.member.userId: (
            share: week.plannedShareOf(item),
            capacity: item.capacityPercent,
          ),
    };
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
            AppIcons.users,
          ),
          (
            AssignmentMode.shared,
            TaskStrings.shared,
            TaskStrings.sharedBody,
            AppIcons.hand,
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
            child: ChoiceCard(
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
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          if (!isAdmin) ...[
            const InfoBanner(message: TaskStrings.onlyAdminsAssign),
            const SizedBox(height: 10),
          ],
          for (final member in members)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MemberChoice(
                load: loads[member.userId],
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

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Align(
          widthFactor: 1,
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.brand : AppColors.sunken,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: selected ? AppColors.inverse : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ScaleEnds extends StatelessWidget {
  const _ScaleEnds(this.low, this.high);
  final String low;
  final String high;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(low, style: AppTypography.caption),
      Text(high, style: AppTypography.caption),
    ],
  );
}

class _PriorityOption extends StatelessWidget {
  const _PriorityOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.neutralStrong : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: selected ? AppColors.inverse : AppColors.textSecondary,
          ),
        ),
      ),
    ),
  );
}

class _UnplannedEntryCard extends StatelessWidget {
  const _UnplannedEntryCard({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${TaskStrings.unplannedEntry}. ${TaskStrings.unplannedEntryBody}',
    excludeSemantics: true,
    child: Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brandSubtle,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const AppIcon(
                  AppIcons.check,
                  size: 18,
                  color: AppColors.iconBrand,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TaskStrings.unplannedEntry,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      TaskStrings.unplannedEntryBody,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const AppIcon(
                AppIcons.chevronRight,
                size: 18,
                color: AppColors.iconSecondary,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
