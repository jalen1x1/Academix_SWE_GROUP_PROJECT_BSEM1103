import 'package:supabase_flutter/supabase_flutter.dart';

class InAppNotification {
  const InAppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.isRead,
    required this.createdAt,
    this.route,
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final bool isRead;
  final DateTime createdAt;
  final String? route;
}

class NotificationRepository {
  NotificationRepository(this._client);

  final SupabaseClient _client;

  Future<List<InAppNotification>> list() async {
    final rows = await _client
        .from('notifications')
        .select('id, title, body, category, is_read, route, created_at')
        .eq('recipient_id', _client.auth.currentUser!.id)
        .order('created_at', ascending: false);

    return rows
        .map((row) => InAppNotification(
              id: row['id'] as String,
              title: row['title'] as String,
              body: row['body'] as String,
              category: row['category'] as String,
              isRead: row['is_read'] as bool,
              route: row['route'] as String?,
              createdAt: DateTime.parse(row['created_at'] as String),
            ))
        .toList();
  }

  Future<void> markRead(String notificationId) async {
    await _client.rpc('mark_notification_read', params: {
      'p_notification_id': notificationId,
    });
  }
}
