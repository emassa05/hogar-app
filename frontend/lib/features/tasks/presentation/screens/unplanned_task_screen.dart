import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/api_error_code.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/l10n/error_messages.dart';
import '../../../../core/network/request_options.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/error_banner.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../catalog/domain/catalog_entities.dart';
import '../../../catalog/presentation/catalog_providers.dart';
import '../../../households/presentation/widgets/household_layout.dart';
import '../../domain/task_repository.dart';
import '../task_controllers.dart';
import '../task_strings.dart';
import '../widgets/task_sheets.dart';
import '../widgets/task_widgets.dart';

const unplannedLookbackDays = 7;
const defaultUnplannedMinutes = 20;

class UnplannedTaskScreen extends ConsumerStatefulWidget {
  const UnplannedTaskScreen({required this.householdId, super.key});
  final String householdId;
  @override
  ConsumerState<UnplannedTaskScreen> createState() =>
      _UnplannedTaskScreenState();
}

class _UnplannedTaskScreenState extends ConsumerState<UnplannedTaskScreen> {
  final _title = TextEditingController();
  TaskCategory? _category;
  late DateTime _performedOn = TaskDates.dateOnly(DateTime.now());
  int _minutes = defaultUnplannedMinutes;
  int _effort = 2;
  int _mentalLoad = 1;
  bool _showErrors = false;
  IdempotentAction? _action;
  String? _actionFingerprint;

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
    super.dispose();
  }

  bool get _valid => _title.text.trim().isNotEmpty && _category != null;

  UnplannedTaskDraft get _draft => UnplannedTaskDraft(
    title: _title.text,
    categoryKey: _category!.key,
    performedOn: _performedOn,
    actualDurationMinutes: _minutes,
    effort: _effort,
    mentalLoad: _mentalLoad,
  );

  Future<void> _pickCategory() async {
    final categories = await ref.read(taskCategoriesProvider.future);
    if (!mounted) return;
    final chosen = await showAppSheet<TaskCategory>(
      context,
      (_) => CategorySheet(categories: categories, selected: _category?.key),
    );
    if (chosen != null) setState(() => _category = chosen);
  }

  Future<void> _pickDate() async {
    final today = TaskDates.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _performedOn,
      firstDate: today.subtract(const Duration(days: unplannedLookbackDays)),
      lastDate: today,
    );
    if (picked != null) setState(() => _performedOn = picked);
  }

  Future<void> _pickDuration() async {
    final minutes = await showAppSheet<int>(
      context,
      (_) => DurationSheet(initial: _minutes),
    );
    if (minutes != null) setState(() => _minutes = minutes);
  }

  Future<void> _submit([UnplannedTaskDraft? confirmed]) async {
    if (!_valid) {
      setState(() => _showErrors = true);
      return;
    }
    final draft = confirmed ?? _draft;
    final fingerprint = draft.toRequest().toString();
    if (_action == null || fingerprint != _actionFingerprint) {
      _action = IdempotentAction();
      _actionFingerprint = fingerprint;
    }
    final actions = ref.read(taskActionsProvider(widget.householdId).notifier);
    final created = await actions.createUnplanned(draft, _action!.key);
    if (!mounted) return;
    if (created != null) {
      context.goNamed(RouteNames.tasks);
      return;
    }
    final error = ref.read(taskActionsProvider(widget.householdId)).error;
    if (error is ApiException && error.code == ApiErrorCode.similarTasksFound) {
      actions.clearError();
      final confirm = await showAppSheet<bool>(
        context,
        (_) => SimilarTasksSheet(similar: SimilarTask.listFrom(error)),
      );
      if (confirm == true && mounted) await _submit(draft.confirmed());
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = ref.watch(taskActionsProvider(widget.householdId));
    final error = actions.error;
    final today = TaskDates.dateOnly(DateTime.now());
    return HouseholdLayout(
      title: TaskStrings.unplannedTitle,
      busy: actions.busy,
      footer: PrimaryButton(
        label: TaskStrings.registerDone,
        compact: true,
        leadingIcon: AppIcons.check,
        loading: actions.busy,
        onPressed: _submit,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const InfoBanner(
            title: TaskStrings.unplannedNoticeTitle,
            message: TaskStrings.unplannedNoticeBody,
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: TaskStrings.whatHappened,
            controller: _title,
            hintText: TaskStrings.whatHappenedHint,
            maxLength: 80,
            compact: true,
            textCapitalization: TextCapitalization.sentences,
            errorText: _showErrors && _title.text.trim().isEmpty
                ? TaskStrings.titleRequired
                : ErrorMessages.field(error, 'body.title'),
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
                : null,
            onTap: _pickCategory,
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: PickerField(
                  label: TaskStrings.whenHappened,
                  value: TaskStrings.relativeDay(_performedOn, today),
                  icon: AppIcons.calendar,
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PickerField(
                  label: TaskStrings.actualDuration,
                  value: TaskStrings.duration(_minutes),
                  icon: AppIcons.timer,
                  onTap: _pickDuration,
                ),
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
                height: 38,
                onChanged: (value) => setState(() => _effort = value),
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
                height: 38,
                onChanged: (value) => setState(() => _mentalLoad = value),
              ),
            ],
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            ErrorBanner(error: error),
          ],
        ],
      ),
    );
  }
}

class SimilarTask {
  const SimilarTask({
    required this.title,
    required this.date,
    required this.assignees,
  });

  factory SimilarTask.fromJson(Map<String, dynamic> json) => SimilarTask(
    title: json['title'] as String,
    date: DateTime.parse(json['date'] as String),
    assignees: [
      for (final person in json['assignees'] as List<dynamic>)
        (person as Map<String, dynamic>)['display_name'] as String,
    ],
  );

  static List<SimilarTask> listFrom(ApiException error) => [
    for (final item in error.details['similar_tasks'] as List<dynamic>? ?? [])
      SimilarTask.fromJson(item as Map<String, dynamic>),
  ];

  final String title;
  final DateTime date;
  final List<String> assignees;
}

class SimilarTasksSheet extends StatelessWidget {
  const SimilarTasksSheet({required this.similar, super.key});
  final List<SimilarTask> similar;

  @override
  Widget build(BuildContext context) {
    final today = TaskDates.dateOnly(DateTime.now());
    return SheetFrame(
      title: TaskStrings.similarTitle,
      gap: 10,
      children: [
        Text(
          TaskStrings.similarBody,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
        for (final task in similar)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: AppTypography.cardTitle),
                const SizedBox(height: 2),
                Text(
                  [
                    TaskStrings.relativeDay(task.date, today),
                    if (task.assignees.isEmpty)
                      TaskStrings.nobodyAssigned
                    else
                      ...task.assignees,
                  ].join(' · '),
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
        SheetButtons(
          primary: PrimaryButton(
            label: TaskStrings.registerAnyway,
            compact: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          busy: false,
        ),
      ],
    );
  }
}
