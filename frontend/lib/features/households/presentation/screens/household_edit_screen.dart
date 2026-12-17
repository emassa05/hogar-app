import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/error_messages.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/session/session_controller.dart';
import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/deadline_builder.dart';
import '../../../../core/widgets/section_label.dart';
import '../../../capacity/presentation/capacity_strings.dart';
import '../../domain/household_entities.dart';
import '../household_controller.dart';
import '../household_strings.dart';
import '../widgets/household_layout.dart';
import '../widgets/household_settings_row.dart';

class HouseholdEditScreen extends ConsumerStatefulWidget {
  const HouseholdEditScreen({required this.householdId, super.key});
  final String householdId;
  @override
  ConsumerState<HouseholdEditScreen> createState() =>
      _HouseholdEditScreenState();
}

class _HouseholdEditScreenState extends ConsumerState<HouseholdEditScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _threshold = TextEditingController();
  int? _loadedThreshold;
  bool _ready = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  @override
  void dispose() {
    _name.dispose();
    _threshold.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (ref.read(sessionControllerProvider).user?.activeHouseholdId !=
        widget.householdId) {
      return;
    }
    final loaded = await ref
        .read(householdControllerProvider.notifier)
        .load(widget.householdId, includeInvitation: false);
    if (loaded && mounted) {
      final household = ref.read(householdControllerProvider).household!;
      _name.text = household.name;
      _loadedThreshold = household.imbalanceThresholdPercent;
      _threshold.text = _loadedThreshold?.toString() ?? '';
      setState(() => _ready = true);
    }
  }

  static String? _validateThreshold(String? value) {
    if (value == null || value.isEmpty) return null;
    final percent = int.tryParse(value);
    return percent == null || percent < 1 || percent > 100
        ? HouseholdStrings.imbalanceThresholdRange
        : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (ref.read(sessionControllerProvider).user?.activeHouseholdId !=
        widget.householdId) {
      return;
    }
    final household = ref.read(householdControllerProvider).household;
    if (household?.id != widget.householdId ||
        household?.myRole != MemberRole.admin) {
      return;
    }
    final threshold = int.tryParse(_threshold.text);
    final saved = await ref
        .read(householdControllerProvider.notifier)
        .updateSettings(
          widget.householdId,
          household!.version,
          _name.text,
          threshold: threshold == _loadedThreshold
              ? null
              : (percent: threshold),
        );
    if (saved && mounted) context.goNamed(RouteNames.householdSettings);
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(householdControllerProvider);
    final activeId = ref.watch(
      sessionControllerProvider.select(
        (value) => value.user?.activeHouseholdId,
      ),
    );
    final household = flow.household?.id == widget.householdId
        ? flow.household
        : null;
    final eligible =
        activeId == widget.householdId &&
        household?.myRole == MemberRole.admin &&
        _ready;
    return HouseholdLayout(
      title: HouseholdStrings.editHousehold,
      onBack: () => context.goNamed(RouteNames.householdSettings),
      busy: flow.busy,
      footer: DeadlineBuilder(
        deadline: flow.blockedUntil,
        builder: (context, seconds) => PrimaryButton(
          label: HouseholdStrings.saveChanges,
          compact: true,
          loading: flow.busy,
          onPressed: eligible && seconds == 0 ? () => unawaited(_save()) : null,
        ),
      ),
      child: activeId != widget.householdId
          ? const Text(HouseholdStrings.inactiveHousehold)
          : !_ready
          ? LoadPlaceholder(
              error: flow.busy ? null : flow.error,
              onRetry: () => unawaited(_load()),
            )
          : !eligible
          ? const Text(HouseholdStrings.adminHelp)
          : Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: HouseholdStrings.householdName,
                    controller: _name,
                    enabled: !flow.busy,
                    compact: true,
                    helperText: HouseholdStrings.nameHelp,
                    validator: NameValidator.validate,
                    errorText: ErrorMessages.field(flow.error, 'name'),
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: HouseholdStrings.imbalanceThreshold,
                    controller: _threshold,
                    enabled: !flow.busy,
                    compact: true,
                    hintText: HouseholdStrings.imbalanceThresholdHint,
                    helperText: HouseholdStrings.imbalanceThresholdHelp,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    maxLength: 3,
                    validator: _validateThreshold,
                    errorText: ErrorMessages.field(
                      flow.error,
                      'imbalance_threshold_percent',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SaveFeedback(error: flow.error, savedPart: flow.savedPart),
                  const SizedBox(height: 24),
                  const SectionLabel(label: CapacityStrings.distribution),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: HouseholdSettingsRow(
                      title: CapacityStrings.entry,
                      description: CapacityStrings.entryHelp,
                      icon: AppIcons.handHeart,
                      onPressed: flow.busy
                          ? null
                          : () => context.pushNamed(
                              RouteNames.capacity,
                              pathParameters: {
                                'householdId': widget.householdId,
                              },
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
