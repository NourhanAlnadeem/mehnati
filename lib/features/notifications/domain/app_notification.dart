import 'package:cloud_firestore/cloud_firestore.dart';

/// An in-app notification: `notifications/{uid}/items/{id}`.
///
/// Version 1 has no push notifications (FCM). The other party writes a
/// notification document, and the receiver sees it in the Notifications
/// tab (with a red badge) the next time the app is open.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.requestId,
    required this.read,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String requestId;
  final bool read;
  final DateTime? createdAt;

  factory AppNotification.fromFirestore(String id, Map<String, dynamic> d) {
    return AppNotification(
      id: id,
      title: d['title'] as String? ?? '',
      body: d['body'] as String? ?? '',
      requestId: d['requestId'] as String? ?? '',
      read: d['read'] as bool? ?? false,
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
