import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/avatar_circle.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../households/domain/household_entities.dart';
import '../../../load/presentation/member_colors.dart';
import '../../../tasks/presentation/task_strings.dart';
import '../../../tasks/presentation/widgets/task_sheets.dart';
import '../../../tasks/presentation/widgets/task_widgets.dart';
import '../../domain/routine_entities.dart';
import '../routine_plan.dart';
import '../routine_strings.dart';

class RoutineSwitchCard extends StatelessWidget {
  const RoutineSwitchCard({
    required this.value,
    required this.onChanged,
    super.key,
  });
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    label: '${RoutineStrings.makeRoutine}. ${RoutineStrings.makeRoutineBody}',
    excludeSemantics: true,
    onTap: () => onChanged(!value),
    child: InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F2A2419),
              offset: Offset(0, 1),
              blurRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            const _IconTile(icon: AppIcons.repeat),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    RoutineStrings.makeRoutine,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    RoutineStrings.makeRoutineBody,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _Toggle(value: value),
          ],
        ),
      ),
    ),
  );
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon});
  final AppIcons icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.brandSubtle,
      borderRadius: BorderRadius.circular(10),
    ),
    child: AppIcon(icon, size: 18, color: AppColors.iconBrand),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.value});
  final bool value;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    width: 48,
    height: 28,
    padding: const EdgeInsets.all(3),
    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
    decoration: BoxDecoration(
      color: value ? AppColors.brand : AppColors.neutral,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Container(
      width: 22,
      height: 22,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x0F2A2419),
            offset: Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
    ),
  );
}

class RoutinePlanStep extends StatelessWidget {
  const RoutinePlanStep({
    required this.plan,
    required this.household,
    required this.title,
    required this.categoryKey,
    required this.startsOn,
    required this.showErrors,
    required this.onChanged,
    super.key,
  });
  final RoutinePlan plan;
  final HouseholdDetail household;
  final String title;
  final String categoryKey;
  final DateTime startsOn;
  final bool showErrors;
  final ValueChanged<RoutinePlan> onChanged;

  bool get _isAdmin => household.myRole == MemberRole.admin;

  Future<void> _pickEnd(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: plan.endsOn ?? startsOn,
      firstDate: startsOn,
      lastDate: DateTime(startsOn.year + 5),
    );
    if (picked != null) onChanged(plan.copyWith(endsOn: () => picked));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Summary(title: title, categoryKey: categoryKey),
      const SizedBox(height: 16),
      _FieldLabel(RoutineStrings.frequency),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final frequency in RoutineFrequency.values)
            _FrequencyPill(
              label: RoutineStrings.frequencyLabel(frequency),
              selected: plan.frequency == frequency,
              onTap: () => onChanged(plan.copyWith(frequency: frequency)),
            ),
        ],
      ),
      ..._frequencyDetail(),
      const SizedBox(height: 16),
      PickerField(
        label: RoutineStrings.endsOn,
        value: plan.endsOn == null ? null : TaskStrings.shortDate(plan.endsOn!),
        placeholder: RoutineStrings.noEnd,
        icon: AppIcons.calendar,
        onTap: () => _pickEnd(context),
      ),
      if (plan.endsOn != null)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => onChanged(plan.copyWith(endsOn: () => null)),
            child: const Text(RoutineStrings.removeEnd),
          ),
        ),
      const SizedBox(height: 16),
      _FieldLabel(RoutineStrings.distribution),
      const SizedBox(height: 10),
      if (!_isAdmin) ...[
        const InfoBanner(message: RoutineStrings.onlyAdminsRotate),
        const SizedBox(height: 10),
      ],
      for (final (distribution, icon) in const [
        (RoutineDistribution.rotating, AppIcons.repeat),
        (RoutineDistribution.alternating, AppIcons.swap),
        (RoutineDistribution.fixed, AppIcons.users),
        (RoutineDistribution.free, AppIcons.plus),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ChoiceCard(
            title: RoutineStrings.distributionLabel(distribution),
            body: RoutineStrings.distributionBody(distribution),
            icon: icon,
            selected: plan.distribution == distribution,
            onTap: _isAdmin || !_sharedBetweenPeople(distribution)
                ? () => onChanged(plan.copyWith(distribution: distribution))
                : null,
          ),
        ),
      ..._membersSection(),
    ],
  );

  bool _sharedBetweenPeople(RoutineDistribution distribution) =>
      distribution == RoutineDistribution.rotating ||
      distribution == RoutineDistribution.alternating;

  List<Widget> _frequencyDetail() => switch (plan.frequency) {
    RoutineFrequency.daily => const [],
    RoutineFrequency.weekly => [
      const SizedBox(height: 10),
      _WeekdayPicker(
        selected: plan.weekdays,
        onToggle: (weekday) {
          final weekdays = {...plan.weekdays};
          if (!weekdays.remove(weekday)) weekdays.add(weekday);
          onChanged(plan.copyWith(weekdays: weekdays));
        },
      ),
      if (showErrors && !plan.hasValidDays) ...[
        const SizedBox(height: 6),
        const _ErrorText(RoutineStrings.chooseDays),
      ],
    ],
    RoutineFrequency.interval => [
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.sunken,
          borderRadius: BorderRadius.circular(14),
        ),
        child: MinutesStepper(
          value: plan.intervalDays,
          step: 1,
          min: minIntervalDays,
          max: maxIntervalDays,
          unit: RoutineStrings.daysUnit,
          lessLabel: RoutineStrings.fewerDays,
          moreLabel: RoutineStrings.moreDays,
          onChanged: (days) => onChanged(plan.copyWith(intervalDays: days)),
        ),
      ),
    ],
    RoutineFrequency.monthly => [
      const SizedBox(height: 10),
      Text(
        RoutineStrings.monthlyHint(startsOn.day),
        style: AppTypography.bodySmall.copyWith(color: AppColors.textTertiary),
      ),
    ],
  };

  List<Widget> _membersSection() {
    final byId = {
      for (final member in household.members) member.userId: member,
    };
    switch (plan.distribution) {
      case RoutineDistribution.rotating:
        return [
          const SizedBox(height: 4),
          SectionLabel(
            label: RoutineStrings.rotationOrder,
            count: plan.rotatingMembers.length,
          ),
          const SizedBox(height: 4),
          Text(RoutineStrings.reorder, style: AppTypography.caption),
          const SizedBox(height: 10),
          _RotationList(
            order: [
              for (final id in plan.rotation)
                if (byId[id] != null) byId[id]!,
            ],
            excluded: plan.excluded,
            onReorder: (rotation) =>
                onChanged(plan.copyWith(rotation: rotation)),
            onToggle: (id) {
              final excluded = {...plan.excluded};
              if (!excluded.remove(id)) excluded.add(id);
              onChanged(plan.copyWith(excluded: excluded));
            },
          ),
          if (showErrors && !plan.hasValidMembers)
            const _ErrorText(RoutineStrings.needRotation),
        ];
      case RoutineDistribution.alternating:
        return [
          const SizedBox(height: 4),
          _FieldLabel(RoutineStrings.chooseTwo),
          const SizedBox(height: 10),
          for (final member in household.members)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MemberChoice(
                member: member,
                selected: plan.pair.contains(member.userId),
                onTap: () {
                  final pair = [...plan.pair];
                  if (!pair.remove(member.userId)) {
                    if (pair.length == alternatingMembers) pair.removeAt(0);
                    pair.add(member.userId);
                  }
                  onChanged(plan.copyWith(pair: pair));
                },
              ),
            ),
          if (showErrors && !plan.hasValidMembers)
            const _ErrorText(RoutineStrings.needTwo),
        ];
      case RoutineDistribution.fixed:
        final me = household.members.where((member) => member.isMe).first;
        final chosen = plan.fixedMemberId ?? me.userId;
        return [
          const SizedBox(height: 4),
          _FieldLabel(RoutineStrings.chooseOne),
          const SizedBox(height: 10),
          for (final member in household.members)
            if (_isAdmin || member.isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MemberChoice(
                  member: member,
                  selected: chosen == member.userId,
                  onTap: () =>
                      onChanged(plan.copyWith(fixedMemberId: member.userId)),
                ),
              ),
        ];
      case RoutineDistribution.free:
        return const [];
    }
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary),
  );
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Text(
    message,
    style: AppTypography.bodySmall.copyWith(color: AppColors.danger),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.title, required this.categoryKey});
  final String title;
  final String categoryKey;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.borderSubtle),
    ),
    child: Row(
      children: [
        CategoryBadge(
          categoryKey: categoryKey,
          size: 34,
          iconSize: 18,
          radius: 10,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall,
          ),
        ),
      ],
    ),
  );
}

class _FrequencyPill extends StatelessWidget {
  const _FrequencyPill({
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
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.brand : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: selected ? null : Border.all(color: AppColors.border),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: selected ? AppColors.inverse : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    ),
  );
}

class _WeekdayPicker extends StatelessWidget {
  const _WeekdayPicker({required this.selected, required this.onToggle});
  final Set<int> selected;
  final ValueChanged<int> onToggle;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var weekday = 0; weekday < 7; weekday++) ...[
        if (weekday > 0) const SizedBox(width: 6),
        SizedBox.square(
          dimension: 40,
          child: Semantics(
            button: true,
            selected: selected.contains(weekday),
            label: RoutineStrings.weekdayNames[weekday],
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onToggle(weekday),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected.contains(weekday)
                      ? AppColors.brand
                      : AppColors.surface,
                  shape: BoxShape.circle,
                  border: selected.contains(weekday)
                      ? null
                      : Border.all(color: AppColors.border),
                ),
                child: Text(
                  RoutineStrings.weekdayLetters[weekday],
                  style: AppTypography.labelLarge.copyWith(
                    color: selected.contains(weekday)
                        ? AppColors.inverse
                        : AppColors.textTertiary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}

class _RotationList extends StatelessWidget {
  const _RotationList({
    required this.order,
    required this.excluded,
    required this.onReorder,
    required this.onToggle,
  });
  final List<Member> order;
  final Set<String> excluded;
  final ValueChanged<List<String>> onReorder;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    var position = 0;
    final positions = {
      for (final member in order)
        if (!excluded.contains(member.userId)) member.userId: ++position,
    };
    return ReorderableListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      onReorder: (from, to) {
        final ids = order.map((member) => member.userId).toList();
        final moved = ids.removeAt(from);
        ids.insert(to > from ? to - 1 : to, moved);
        onReorder(ids);
      },
      children: [
        for (final (index, member) in order.indexed)
          Padding(
            key: ValueKey(member.userId),
            padding: const EdgeInsets.only(bottom: 8),
            child: _RotationRow(
              index: index,
              member: member,
              position: positions[member.userId],
              onTap: () => onToggle(member.userId),
            ),
          ),
      ],
    );
  }
}

class _RotationRow extends StatelessWidget {
  const _RotationRow({
    required this.index,
    required this.member,
    required this.position,
    required this.onTap,
  });
  final int index;
  final Member member;
  final int? position;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: position != null,
    label: position == null
        ? '${member.displayName}. ${RoutineStrings.excluded}'
        : '$position. ${member.displayName}',
    excludeSemantics: true,
    child: Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.only(left: 14, top: 10, bottom: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Opacity(
            opacity: position == null ? 0.5 : 1,
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.sunken,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    position == null ? '–' : '$position',
                    style: AppTypography.dataSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                AvatarCircle(
                  avatar: member.avatar,
                  name: member.displayName,
                  size: 28,
                  borderWidth: 1.5,
                  borderColor: memberColor(member.avatar),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    member.displayName,
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: const SizedBox(
                    width: 44,
                    height: 28,
                    child: Center(
                      child: AppIcon(
                        AppIcons.drag,
                        size: 20,
                        color: AppColors.iconTertiary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
