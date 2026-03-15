import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../services/app_session.dart';

Future<bool> ensureLoggedIn(BuildContext context, {String? actionLabel}) async {
  if (AppSession.userToken != null) {
    return true;
  }

  AppSession.pendingRouteAfterLogin = GoRouterState.of(context).uri.toString();

  final shouldLogin = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              actionLabel == null
                  ? 'Login required'
                  : 'Login required for $actionLabel',
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text('Login to save your bookings and get personalized offers.'),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Login / Sign Up'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: const Text('Continue browsing'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  if (shouldLogin != true) {
    return false;
  }

  if (!context.mounted) {
    return false;
  }

  final result = await context.push<bool>('/login');
  return result == true || AppSession.userToken != null;
}

Future<void> showLoginNudge(BuildContext context) async {
  if (AppSession.userToken != null || AppSession.loginSuggestionShown) {
    return;
  }
  AppSession.loginSuggestionShown = true;
  await ensureLoggedIn(context);
}
