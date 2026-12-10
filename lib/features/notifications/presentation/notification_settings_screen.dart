import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushEnabled = true;
  bool _emailEnabled = true;
  bool _inAppEnabled = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final row = await Supabase.instance.client
          .from('notification_preferences')
          .select('push_enabled, email_enabled, in_app_enabled')
          .eq('user_id', userId)
          .maybeSingle();

      if (!mounted) return;
      setState(() {
        _pushEnabled = row?['push_enabled'] as bool? ?? true;
        _emailEnabled = row?['email_enabled'] as bool? ?? true;
        _inAppEnabled = row?['in_app_enabled'] as bool? ?? true;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (userId == null) return;

    await Supabase.instance.client.rpc('save_notification_preferences', params: {
      'p_push_enabled': _pushEnabled,
      'p_email_enabled': _emailEnabled,
      'p_in_app_enabled': _inAppEnabled,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notification preferences saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  value: _pushEnabled,
                  onChanged: (value) => setState(() => _pushEnabled = value),
                  title: const Text('Push notifications'),
                ),
                SwitchListTile(
                  value: _emailEnabled,
                  onChanged: (value) => setState(() => _emailEnabled = value),
                  title: const Text('Email notifications'),
                ),
                SwitchListTile(
                  value: _inAppEnabled,
                  onChanged: (value) => setState(() => _inAppEnabled = value),
                  title: const Text('In-app notifications'),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _save, child: const Text('Save preferences')),
              ],
            ),
    );
  }
}
