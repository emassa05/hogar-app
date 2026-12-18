import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/session/session_controller.dart';

class ActiveHouseholdScope extends ConsumerWidget {
  const ActiveHouseholdScope({required this.builder, super.key});
  final Widget Function(String householdId) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final householdId = ref.watch(
      sessionControllerProvider.select(
        (value) => value.user?.activeHouseholdId,
      ),
    );
    return householdId == null ? const SizedBox.shrink() : builder(householdId);
  }
}
