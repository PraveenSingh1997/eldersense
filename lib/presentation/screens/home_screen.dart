import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:eldersense/domain/entities/family_contact.dart';
import 'package:eldersense/presentation/viewmodels/family_viewmodel.dart';
import 'package:eldersense/presentation/viewmodels/guard_viewmodel.dart';
import 'package:eldersense/providers/service_providers.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/emergency_alert.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/home_viewmodel.dart';
import '../widgets/sos_button.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    ref.watch(coordinatorBootstrapProvider);
    final user = ref.watch(authViewModelProvider).valueOrNull;
    final alerts = ref.watch(recentAlertsProvider);

    final alertList = alerts.valueOrNull ?? [];

    final tabs = [
      _HomeTab(alertList: alertList),
      _AlertsTab(alerts: alertList),
      const _FamilyTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${user?.name.split(' ').first ?? 'Friend'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, size: 20),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: tabs[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: alertList.isNotEmpty,
              label: Text('${alertList.length}'),
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: const Icon(Icons.notifications),
            label: 'Alerts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Family',
          ),
        ],
      ),
    );
  }
}

// ── Home tab ──────────────────────────────────────────────────────────────────

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.alertList});
  final List<EmergencyAlert> alertList;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(
        children: [
          // SOS button — fixed size, not expanded
          SizedBox(
            width: 180,
            height: 180,
            child: SosButton(
              onPressed: () => context.push('/emergency'),
            ),
          ),
          const SizedBox(height: 24),
          // Status rows
          _StatusSection(alertList: alertList),
        ],
      ),
    );
  }
}

class _StatusSection extends StatelessWidget {
  const _StatusSection({required this.alertList});
  final List<EmergencyAlert> alertList;

  @override
  Widget build(BuildContext context) {
    final lastAlert = alertList.isEmpty ? null : alertList.first;
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          const _StatusRow(
            icon: Icons.sensors,
            label: 'Fall Detection',
            status: 'Active',
            statusColor: AppTheme.success,
          ),
          const Divider(height: 1, indent: 52),
          const _StatusRow(
            icon: Icons.mic_outlined,
            label: 'Voice Trigger',
            status: 'Listening',
            statusColor: AppTheme.success,
          ),
          const Divider(height: 1, indent: 52),
          const _StatusRow(
            icon: Icons.directions_walk_outlined,
            label: 'Activity',
            status: 'Monitoring',
            statusColor: AppTheme.warning,
          ),
          const Divider(height: 1, indent: 52),
          _StatusRow(
            icon: Icons.history_outlined,
            label: 'Last Alert',
            status: lastAlert == null ? 'None' : _label(lastAlert.type),
            statusColor: lastAlert == null
                ? AppTheme.textSecondary
                : AppTheme.warning,
          ),
        ],
      ),
    );
  }

  String _label(AlertType t) => switch (t) {
        AlertType.sosButton    => 'SOS',
        AlertType.voiceTrigger => 'Voice',
        AlertType.fallDetected => 'Fall',
        AlertType.inactivity   => 'Inactivity',
      };
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.status,
    required this.statusColor,
  });

  final IconData icon;
  final String label;
  final String status;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 12,
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Alerts tab ────────────────────────────────────────────────────────────────

class _AlertsTab extends StatelessWidget {
  const _AlertsTab({required this.alerts});
  final List<EmergencyAlert> alerts;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none_outlined,
                size: 48, color: AppTheme.textSecondary),
            SizedBox(height: 12),
            Text(
              'No alerts yet',
              style: TextStyle(
                fontSize: 15,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    final fmt = DateFormat('MMM d · h:mm a');
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final a = alerts[i];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Icon(_alertIcon(a.type), size: 20, color: AppTheme.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _alertLabel(a.type),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      fmt.format(a.createdAt),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _alertIcon(AlertType t) => switch (t) {
        AlertType.sosButton    => Icons.emergency_outlined,
        AlertType.voiceTrigger => Icons.mic_outlined,
        AlertType.fallDetected => Icons.personal_injury_outlined,
        AlertType.inactivity   => Icons.bedtime_outlined,
      };

  String _alertLabel(AlertType t) => switch (t) {
        AlertType.sosButton    => 'SOS Button Pressed',
        AlertType.voiceTrigger => 'Voice Trigger Activated',
        AlertType.fallDetected => 'Fall Detected',
        AlertType.inactivity   => 'Inactivity Alert',
      };
}

// ── Family tab ────────────────────────────────────────────────────────────────

class _FamilyTab extends ConsumerStatefulWidget {
  const _FamilyTab();

  @override
  ConsumerState<_FamilyTab> createState() => _FamilyTabState();
}

class _FamilyTabState extends ConsumerState<_FamilyTab> {
  String? _generatedCode;
  bool _generatingCode = false;
  bool _enteringCode = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authViewModelProvider).valueOrNull;
    final myId = user?.id ?? '…';
    final contacts = ref.watch(familyProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── SENIOR SECTION: Your Device Code ──────────────────────────────
        const Text('You are the Senior',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your Device ID',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(myId,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 4,
                            color: AppTheme.textPrimary)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_outlined,
                        size: 18, color: AppTheme.textSecondary),
                    onPressed: () {
                      // Copy to clipboard
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Copied: $myId'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Generate invite code button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primary,
                    side: const BorderSide(color: AppTheme.primary),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _generatingCode ? null : () => _generateCode(myId),
                  icon: _generatingCode
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppTheme.primary),
                        )
                      : const Icon(Icons.qr_code_outlined, size: 16),
                  label: Text(_generatedCode != null
                      ? 'Code: $_generatedCode  (tap to refresh)'
                      : 'Generate Invite Code'),
                ),
              ),
              if (_generatedCode != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Share this code with your family member. Valid 48 h.',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // ── GUARD SECTION: Enter invite code ──────────────────────────────
        const Text('Are you a Family Guard?',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: AppTheme.textSecondary)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showEnterCodeSheet(myId),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppTheme.primary.withValues(alpha: 0.25)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.shield_outlined,
                      size: 20, color: AppTheme.primary),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Enter Invite Code',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary)),
                      SizedBox(height: 2),
                      Text('Link to a senior and monitor their alerts',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    size: 18, color: AppTheme.primary),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        // ── Linked guards list ─────────────────────────────────────────────
        Row(
          children: [
            const Expanded(
              child: Text('Linked Guards',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppTheme.textSecondary)),
            ),
            _AddButton(),
          ],
        ),
        const SizedBox(height: 8),
        if (contacts.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Center(
              child: Text('No guards linked yet',
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary)),
            ),
          )
        else
          ...contacts.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor:
                            AppTheme.primary.withValues(alpha: 0.15),
                        child: Text(
                          c.name.isNotEmpty
                              ? c.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.textPrimary)),
                            if (c.phone.isNotEmpty)
                              Text(c.phone,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close,
                            size: 16, color: AppTheme.textSecondary),
                        onPressed: () =>
                            ref.read(familyProvider.notifier).remove(c.id),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }

  Future<void> _generateCode(String seniorId) async {
    setState(() => _generatingCode = true);
    try {
      final code = await ref
          .read(inviteServiceProvider)
          .createInvite(seniorId);
      if (mounted) setState(() => _generatedCode = code);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not generate code: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingCode = false);
    }
  }

  void _showEnterCodeSheet(String guardId) {
    final ctrl = TextEditingController();
    String? error;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInner) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter Invite Code',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary)),
              const SizedBox(height: 4),
              const Text(
                  'Enter the 6-char invite code, or the senior\'s Device ID.',
                  style: TextStyle(
                      fontSize: 13, color: AppTheme.textSecondary)),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                autofocus: true,
                textCapitalization: TextCapitalization.characters,
                maxLength: 12,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 8,
                    color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'XXXXXX',
                  hintStyle: const TextStyle(
                      fontSize: 24,
                      letterSpacing: 8,
                      color: AppTheme.textSecondary),
                  counterText: '',
                  errorText: error,
                  filled: true,
                  fillColor: AppTheme.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: AppTheme.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: AppTheme.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: AppTheme.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _enteringCode
                      ? null
                      : () async {
                          final code = ctrl.text.trim().toUpperCase();
                          if (code.length < 6) {
                            setInner(() =>
                                error = 'Code too short — min 6 characters');
                            return;
                          }
                          setInner(() {
                            _enteringCode = true;
                            error = null;
                          });
                          try {
                            final seniorId = await ref
                                .read(inviteServiceProvider)
                                .acceptInvite(code, guardId);
                            ref
                                .read(watchedSeniorIdProvider.notifier)
                                .state = seniorId;
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (mounted) context.go('/guard');
                          } catch (e) {
                            setInner(() {
                              error = e.toString();
                              _enteringCode = false;
                            });
                          }
                        },
                  child: _enteringCode
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white),
                        )
                      : const Text('Link & Watch'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => _showAddSheet(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppTheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, size: 15, color: AppTheme.primary),
            SizedBox(width: 4),
            Text('Add',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary)),
          ],
        ),
      ),
    );
  }

  void _showAddSheet(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Family Guard',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            _SheetField(controller: nameCtrl, label: 'Name', hint: 'e.g. Sarah'),
            const SizedBox(height: 12),
            _SheetField(
                controller: phoneCtrl,
                label: 'Phone',
                hint: '+1 555 000 0000',
                keyboard: TextInputType.phone),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final name = nameCtrl.text.trim();
                  final phone = phoneCtrl.text.trim();
                  if (name.isEmpty) return;
                  ref.read(familyProvider.notifier).add(FamilyContact(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: name,
                        phone: phone,
                      ));
                  Navigator.of(ctx).pop();
                },
                child: const Text('Add Guard'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetField extends StatelessWidget {
  const _SheetField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboard = TextInputType.text,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          style: const TextStyle(fontSize: 14, color: AppTheme.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
            filled: true,
            fillColor: AppTheme.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppTheme.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide:
                  const BorderSide(color: AppTheme.primary),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
      ],
    );
  }
}
