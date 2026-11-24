import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/app_notification.dart';

class NotificationRepository {
  NotificationRepository({FirebaseFirestore? firestore})
    : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _items(String uid) =>
      _db.collection('notifications').doc(uid).collection('items');

  /// Newest first. Works offline from the local cache.
  Stream<List<AppNotification>> watch(String uid) {
    return _items(uid)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (q) => [
            for (final d in q.docs)
              AppNotification.fromFirestore(d.id, d.data()),
          ],
        );
  }

  /// Number of unread notifications, for the red badge.
  Stream<int> watchUnreadCount(String uid) =>
      watch(uid).map((list) => list.where((n) => !n.read).length);

  /// Sends a notification to [toUid]. Not awaited (offline friendly).
  void send({
    required String toUid,
    required String fromUid,
    required String title,
    required String body,
    required String requestId,
  }) {
    _items(toUid).add({
      'fromUid': fromUid,
      'title': title,
      'body': body,
      'requestId': requestId,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  void markRead(String uid, String id) {
    _items(uid).doc(id).update({'read': true});
  }
}
