import 'package:eldersense/core/theme/app_theme.dart';
import 'package:eldersense/domain/entities/emergency_alert.dart';
import 'package:eldersense/presentation/screens/guard_sos_screen.dart';
import 'package:eldersense/presentation/viewmodels/guard_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class GuardHomeScreen extends ConsumerStatefulWidget {
  const GuardHomeScreen({super.key});

  @override
  ConsumerState<GuardHomeScreen> createState() => _GuardHomeScreenState();
}

class _GuardHomeScreenState extends ConsumerState<GuardHomeScreen> {
  String? _lastSeenAlertId;

  @override
  Widget build(BuildContext context) {
    final seniorId = ref.watch(watchedSeniorIdProvider) ?? '';

    // ── Real-time SOS trigger ─────────────────────────────────────────────────
    ref.listen<AsyncValue<List<EmergencyAlert>>>(guardAlertsProvider,
        (prev, next) {
      final alerts = next.valueOrNull;
      if (alerts == null || alerts.isEmpty) return;
      final latest = alerts.first;
      // Only fire if this is a new, unacknowledged alert we haven't seen yet
      if (latest.id != _lastSeenAlertId &&
          latest.status == AlertStatus.sent) {
        _lastSeenAlertId = latest.id;
        fireGuardNotification(latest); // system tray notification
        // Navigate to full-screen SOS overlay
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          Navigator.of(context).push(
            PageRouteBuilder(
              pageBuilder: (_, __, ___) => GuardSosScreen(alert: latest),
              transitionsBuilder: (_, animation, __, child) =>
                  FadeTransition(opacity: animation, child: child),
              transitionDuration: const Duration(milliseconds: 300),
            ),
          );
        });
      }
    });

    final alertsAsync = ref.watch(guardAlertsProvider);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () {
            ref.read(watchedSeniorIdProvider.notifier).state = null;
            context.go('/home');
          },
        ),
        title: const Text('Guard Mode'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppTheme.success,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                const Text('Watching',
                    style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.success,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Senior card ───────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        AppTheme.primary.withValues(alpha: 0.15),
                    child: const Icon(Icons.elderly_outlined,
                        size: 24, color: AppTheme.primary),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Senior',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary)),
                        const SizedBox(height: 2),
                        Text('ID: $seniorId',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                  // Live status indicator
                  alertsAsync.when(
                    loading: () => const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppTheme.primary),
                    ),
                    error: (_, __) => const Icon(Icons.wifi_off_outlined,
                        size: 18, color: AppTheme.textSecondary),
                    data: (_) => const Icon(Icons.wifi,
                        size: 18, color: AppTheme.success),
                  ),
                ],
              ),
            ),
          ),

          // ── Active protections ────────────────────────────────────────────
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text('Active Protections',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Column(
                children: [
                  _ProtectionRow(
                      icon: Icons.sensors,
                      label: 'Fall Detection',
                      active: true),
                  Divider(height: 1, indent: 52),
                  _ProtectionRow(
                      icon: Icons.mic_outlined,
                      label: 'Voice Trigger',
                      active: true),
                  Divider(height: 1, indent: 52),
                  _ProtectionRow(
                      icon: Icons.directions_walk_outlined,
                      label: 'Activity Monitor',
                      active: true),
                ],
              ),
            ),
          ),

          // ── Alert history ─────────────────────────────────────────────────
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text('Alert History',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary)),
          ),
          Expanded(
            child: alertsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Text('Could not load alerts: $e',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
              ),
              data: (alerts) => alerts.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 36, color: AppTheme.success),
                          SizedBox(height: 10),
                          Text('No alerts — all clear',
                              style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: alerts.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) =>
                          _AlertRow(alert: alerts[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _ProtectionRow extends StatelessWidget {
  const _ProtectionRow({
    required this.icon,
    required this.label,
    required this.active,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: const TextStyle(
                    fontSize: 14, color: AppTheme.textPrimary)),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text('Active',
                style: TextStyle(
                    fontSize: 11,
                    color: AppTheme.success,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});

  final EmergencyAlert alert;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d · h:mm a');
    final isSOS = alert.type == AlertType.sosButton ||
        alert.type == AlertType.fallDetected ||
        alert.type == AlertType.voiceTrigger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isSOS
            ? AppTheme.danger.withValues(alpha: 0.08)
            : AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSOS
              ? AppTheme.danger.withValues(alpha: 0.3)
              : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          Icon(_icon(alert.type),
              size: 20,
              color: isSOS ? AppTheme.danger : AppTheme.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_label(alert.type),
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSOS
                            ? AppTheme.danger
                            : AppTheme.textPrimary)),
                const SizedBox(height: 2),
                Text(fmt.format(alert.createdAt),
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textSecondary)),
              ],
            ),
          ),
          _StatusChip(status: alert.status),
        ],
      ),
    );
  }

  IconData _icon(AlertType t) => switch (t) {
        AlertType.sosButton    => Icons.emergency_outlined,
        AlertType.fallDetected => Icons.personal_injury_outlined,
        AlertType.voiceTrigger => Icons.mic_outlined,
        AlertType.inactivity   => Icons.bedtime_outlined,
      };

  String _label(AlertType t) => switch (t) {
        AlertType.sosButton    => 'SOS Pressed',
        AlertType.fallDetected => 'Fall Detected',
        AlertType.voiceTrigger => 'Voice SOS',
        AlertType.inactivity   => 'Inactivity',
      };
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AlertStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      AlertStatus.sent         => ('Sent', AppTheme.warning),
      AlertStatus.acknowledged => ('Seen', AppTheme.success),
      AlertStatus.cancelled    => ('Dismissed', AppTheme.textSecondary),
      AlertStatus.pending      => ('Pending', AppTheme.primary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, color: color, fontWeight: FontWeight.w600)),
    );
  }
}
