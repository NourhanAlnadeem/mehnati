import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_strings.dart';

/// One chat message: `requests/{id}/messages/{messageId}`.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.image,
    this.createdAt,
  });

  final String id;
  final String senderId;
  final String text;

  /// An optional photo (compressed JPEG bytes).
  final Uint8List? image;

  /// Null while the message waits on the phone to reach the server.
  final DateTime? createdAt;

  factory ChatMessage.fromFirestore(String id, Map<String, dynamic> d) => ChatMessage(
    id: id,
    senderId: d['senderId'] as String? ?? '',
    text: d['text'] as String? ?? '',
    image: (d['image'] as Blob?)?.bytes,
    createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
  );
}

/// The chat of one booked request (Figma «المحادثة»).
///
/// Each request has its own chat, so every conversation is about one job.
class ChatRepository {
  ChatRepository({FirebaseFirestore? firestore}) : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _request(String requestId) =>
      _db.collection('requests').doc(requestId);

  /// Newest first (the chat list is drawn from the bottom up).
  Stream<List<ChatMessage>> watch(String requestId) =>
      _request(requestId)
          .collection('messages')
          .orderBy('createdAt', descending: true)
          .limit(200)
          .snapshots()
          .map((q) => [for (final d in q.docs) ChatMessage.fromFirestore(d.id, d.data())]);

  /// Number of messages from the other person after [since].
  Stream<int> watchUnread(String requestId, String myUid, DateTime since) =>
      _request(requestId)
          .collection('messages')
          .where('createdAt', isGreaterThan: Timestamp.fromDate(since))
          .limit(99)
          .snapshots()
          .map((q) => q.docs.where((d) => d.data()['senderId'] != myUid).length);

  /// Sends a message. Not awaited: works offline and syncs later.
  /// The request also keeps the last message, for the messages list.
  void send(String requestId, String senderId, String text, {Uint8List? image}) {
    final summary = text.isEmpty ? AppStrings.photoMessage : text;
    final request = _request(requestId);
    _db.batch()
      ..set(request.collection('messages').doc(), {
        'senderId': senderId,
        'text': text,
        if (image != null) 'image': Blob(image),
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(request, {
        'lastMessage': summary.length > 200 ? '${summary.substring(0, 200)}…' : summary,
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastSenderId': senderId,
      })
      ..commit().catchError((Object e) {
        // ignore: avoid_print
        print('Message send failed: $e');
      });
  }
}
