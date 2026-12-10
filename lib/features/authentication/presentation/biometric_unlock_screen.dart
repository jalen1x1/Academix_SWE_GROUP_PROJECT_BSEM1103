import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/security/biometric_unlock.dart';

class BiometricUnlockScreen extends StatefulWidget {
  const BiometricUnlockScreen({super.key});

  @override
  State<BiometricUnlockScreen> createState() => _BiometricUnlockScreenState();
}

class _BiometricUnlockScreenState extends State<BiometricUnlockScreen> {
  final _biometric = BiometricUnlockService();
  bool _checking = false;

  Future<void> _unlock() async {
    setState(() => _checking = true);
    final unlocked = await _biometric.unlock();

    if (!mounted) return;
    setState(() => _checking = false);

    if (unlocked && Supabase.instance.client.auth.currentSession != null) {
      context.go('/dashboard');
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Biometric unlock was not completed. Sign-in fallback remains available.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.fingerprint, size: 64),
            const SizedBox(height: 16),
            const Text('Unlock Academix'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _checking ? null : _unlock,
              child: _checking
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Use biometrics'),
            ),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Use password instead'),
            ),
          ],
        ),
      ),
    );
  }
}
