import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../widgets/big_text_button.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authViewModelProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (user != null) ...[
              ListTile(
                leading: const Icon(Icons.person, size: 32),
                title: const Text('Your name'),
                subtitle: Text(user.name),
              ),
              ListTile(
                leading: const Icon(Icons.phone, size: 32),
                title: const Text('Phone'),
                subtitle: Text(user.phone ?? '—'),
              ),
              ListTile(
                leading: const Icon(Icons.family_restroom, size: 32),
                title: const Text('Family contacts'),
                subtitle: Text('${user.familyContactIds.length} linked'),
              ),
              const Divider(height: 32),
            ],
            BigTextButton(
              icon: Icons.logout,
              label: 'Sign out',
              color: Colors.redAccent,
              onPressed: () async {
                await ref.read(authActionsProvider).signOut();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),
    );
  }
}
