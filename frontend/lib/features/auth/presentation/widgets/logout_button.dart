import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/session/session_controller.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../data/auth_repository_impl.dart';
import '../auth_strings.dart';

class LogoutButton extends ConsumerStatefulWidget {
  const LogoutButton({super.key});

  @override
  ConsumerState<LogoutButton> createState() => _LogoutButtonState();
}

class _LogoutButtonState extends ConsumerState<LogoutButton> {
  bool _busy = false;

  Future<void> _logout() async {
    final session = ref.read(sessionControllerProvider.notifier);
    final epoch = session.epoch;
    final confirmed = await confirmWithSheet(
      context,
      title: AuthStrings.confirmLogout,
      body: AuthStrings.logoutBody,
      confirmLabel: AuthStrings.logout,
    );
    if (!mounted || !confirmed || session.epoch != epoch) return;
    setState(() => _busy = true);
    try {
      final token = session.tokens?.refreshToken;
      if (token != null) await ref.read(authRepositoryProvider).logout(token);
    } finally {
      await session.expire(expectedEpoch: epoch);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: _busy ? null : _logout,
    icon: const Icon(Icons.logout),
    label: const Text(AuthStrings.logout),
  );
}
