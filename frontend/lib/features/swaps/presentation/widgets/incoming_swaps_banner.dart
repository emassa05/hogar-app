import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/app_buttons.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/info_banner.dart';
import '../swap_controllers.dart';
import '../swap_strings.dart';

class IncomingSwapsBanner extends ConsumerWidget {
  const IncomingSwapsBanner({required this.householdId, super.key});
  final String householdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incoming =
        ref.watch(incomingSwapsProvider(householdId)).valueOrNull ?? const [];
    if (incoming.isEmpty) return const SizedBox.shrink();
    final first = incoming.first;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InfoBanner(
        icon: AppIcons.swap,
        title: incoming.length == 1
            ? SwapStrings.proposedBy(first.requester.displayName)
            : SwapStrings.incoming(incoming.length),
        message: first.requested == null
            ? first.offered.title
            : '${first.offered.title} ⇄ ${first.requested!.title}',
        action: TextLinkButton(
          label: SwapStrings.view,
          onPressed: () => unawaited(
            context.pushNamed(
              RouteNames.swapDetail,
              pathParameters: {'swapId': first.id},
            ),
          ),
        ),
      ),
    );
  }
}
