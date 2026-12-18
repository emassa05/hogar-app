import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/session_controller.dart';
import 'household_controller.dart';

final currentMemberDisplayNameProvider = Provider.autoDispose<String>((ref) {
  final user = ref.watch(
    sessionControllerProvider.select((state) => state.user),
  );
  if (user == null) return '';
  if (user.activeHouseholdId == null) return user.name;
  final household = ref.watch(activeHouseholdProvider).valueOrNull;
  if (household == null || household.id != user.activeHouseholdId) return '';
  return household.members
          .where((member) => member.isMe)
          .firstOrNull
          ?.displayName ??
      '';
});
