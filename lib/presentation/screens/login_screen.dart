import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/failures.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/big_text_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  String? _verificationId;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  String _errorMessage(Object e) => e is Failure ? e.message : e.toString();

  Future<void> _run(Future<void> Function() action) async {
    if (!mounted) return;
    setState(() { _busy = true; _error = null; });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = _errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() => _run(() async {
    final id = await ref
        .read(authActionsProvider)
        .startPhoneVerification(_phoneController.text.trim());
    if (mounted) setState(() => _verificationId = id);
  });

  Future<void> _confirm() => _run(() => ref.read(authActionsProvider).confirmCode(
        phone: _phoneController.text.trim(),
        verificationId: _verificationId!,
        code: _codeController.text.trim(),
      ));

  @override
  Widget build(BuildContext context) {
    final codeSent = _verificationId != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              codeSent ? 'Enter the code we sent you' : 'Enter your phone number',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _phoneController,
              enabled: !codeSent && !_busy,
              keyboardType: TextInputType.phone,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                labelText: 'Phone number',
                prefixIcon: Icon(Icons.phone),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (codeSent)
              TextField(
                controller: _codeController,
                enabled: !_busy,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 22),
                decoration: const InputDecoration(
                  labelText: '6-digit code',
                  prefixIcon: Icon(Icons.sms),
                  border: OutlineInputBorder(),
                ),
              ),
            const SizedBox(height: 24),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 18),
                ),
              ),
            BigTextButton(
              icon: codeSent ? Icons.check_circle : Icons.send,
              label: _busy ? 'Please wait…' : codeSent ? 'Confirm and continue' : 'Send code',
              onPressed: _busy ? null : (codeSent ? _confirm : _sendCode),
            ),
          ],
        ),
      ),
    );
  }
}
