import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/emergency_viewmodel.dart';

class EmergencyTriggeredScreen extends ConsumerWidget {
  const EmergencyTriggeredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authViewModelProvider).valueOrNull;
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final state = ref.watch(sosControllerProvider(user.id));
    final controller = ref.read(sosControllerProvider(user.id).notifier);

    if (state.cancelled) {
      return _Centered(
        background: AppTheme.success,
        icon: Icons.check_circle,
        headline: "You're OK",
        body: 'Glad you are safe. No alert was sent.',
        buttonLabel: 'Back to home',
        onPressed: () => context.go('/home'),
      );
    }

    if (state.dispatched != null) {
      return _Centered(
        background: AppTheme.primary,
        icon: Icons.support_agent,
        headline: 'Family notified',
        body: 'Your family has been contacted. Help is on the way.',
        buttonLabel: 'Back to home',
        onPressed: () => context.go('/home'),
      );
    }

    if (state.error != null) {
      return _Centered(
        background: AppTheme.danger,
        icon: Icons.error,
        headline: 'Could not send alert',
        body: 'Please try again, or call for help directly.',
        buttonLabel: 'Retry',
        onPressed: controller.sendNow,
      );
    }

    final seconds = state.remaining.inSeconds;

    return Scaffold(
      backgroundColor: AppTheme.danger,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.warning_amber, size: 120, color: Colors.white),
              const SizedBox(height: 24),
              const Text(
                'Calling family in',
                style: TextStyle(color: Colors.white, fontSize: 28),
              ),
              const SizedBox(height: 16),
              Text(
                '$seconds',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 160,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Tap 'I'm OK' if this was a mistake.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppTheme.danger,
                      ),
                      onPressed: controller.cancel,
                      child: const Text("I'm OK"),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A1A),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: controller.sendNow,
                      child: const Text('Send now'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({
    required this.background,
    required this.icon,
    required this.headline,
    required this.body,
    required this.buttonLabel,
    required this.onPressed,
  });

  final Color background;
  final IconData icon;
  final String headline;
  final String body;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 120, color: Colors.white),
              const SizedBox(height: 24),
              Text(
                headline,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 22),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: background,
                  ),
                  onPressed: onPressed,
                  child: Text(buttonLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
