import 'package:eldersense/core/theme/app_theme.dart';
import 'package:eldersense/domain/entities/emergency_alert.dart';
import 'package:eldersense/providers/service_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class GuardSosScreen extends ConsumerWidget {
  const GuardSosScreen({super.key, required this.alert});

  final EmergencyAlert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fmt = DateFormat('MMM d · h:mm a');

    return Scaffold(
      backgroundColor: AppTheme.danger,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'GUARD MODE',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  TextButton(
                    onPressed: () => _acknowledge(context, ref),
                    child: const Text(
                      'Dismiss',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Alert icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.warning_rounded,
                    size: 60, color: Colors.white),
              ),
              const SizedBox(height: 24),

              Text(
                _headline(alert.type),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                fmt.format(alert.createdAt),
                style: const TextStyle(
                    color: Colors.white70, fontSize: 14),
              ),

              const SizedBox(height: 32),

              // Location chip
              if (alert.hasLocation)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 16, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        '${alert.latitude!.toStringAsFixed(4)}, '
                        '${alert.longitude!.toStringAsFixed(4)}',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.location_off_outlined,
                          size: 16, color: Colors.white60),
                      SizedBox(width: 6),
                      Text('Location unavailable',
                          style: TextStyle(
                              color: Colors.white60, fontSize: 13)),
                    ],
                  ),
                ),

              const Spacer(),

              // Actions
              _ActionButton(
                icon: Icons.phone,
                label: 'Call Senior',
                background: Colors.white,
                foreground: AppTheme.danger,
                onPressed: () => _callSenior(context),
              ),
              const SizedBox(height: 12),
              _ActionButton(
                icon: Icons.directions_run,
                label: "I'm on my way",
                background: Colors.white.withValues(alpha: 0.15),
                foreground: Colors.white,
                onPressed: () => _acknowledge(context, ref),
              ),
              const SizedBox(height: 12),
              _ActionButton(
                icon: Icons.check_circle_outline,
                label: 'Senior is safe — dismiss',
                background: Colors.transparent,
                foreground: Colors.white70,
                onPressed: () => _acknowledge(context, ref),
                outlined: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _headline(AlertType t) => switch (t) {
        AlertType.sosButton    => 'SOS Button\nPressed',
        AlertType.fallDetected => 'Fall\nDetected',
        AlertType.voiceTrigger => 'Voice SOS\nTriggered',
        AlertType.inactivity   => 'No Activity\nDetected',
      };

  Future<void> _callSenior(BuildContext context) async {
    // Placeholder — in production, fetch phone from senior's profile
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Phone number not linked yet'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _acknowledge(BuildContext context, WidgetRef ref) async {
    try {
      await ref
          .read(alertRepositoryProvider)
          .cancelAlert(alert.id); // marks acknowledged
    } catch (_) {}
    if (context.mounted) context.go('/guard');
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onPressed,
    this.outlined = false,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: foreground,
                side: BorderSide(color: foreground),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            )
          : ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: background,
                foregroundColor: foreground,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            ),
    );
  }
}
