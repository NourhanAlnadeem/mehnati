import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Remembers, on this phone, when each chat was last opened, so the app
/// can show which chats have new messages (Figma: the count on each chat
/// and the red badge on «الرسائل»).
///
/// It is a [ValueNotifier]: screens that listen to it redraw by
/// themselves when a chat is opened.
class ChatSeenStore extends ValueNotifier<Map<String, int>> {
  ChatSeenStore() : super(const {});

  static const _prefsKey = 'chat_seen';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return;
    value = (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as int));
  }

  /// Saved per user AND per chat: two accounts on the same phone (a family
  /// phone, or switching accounts while testing) must not share "read".
  String _key(String uid, String requestId) => '$uid/$requestId';

  /// When [uid] last opened this chat (very old date = never).
  DateTime seenAt(String uid, String requestId) =>
      DateTime.fromMillisecondsSinceEpoch(value[_key(uid, requestId)] ?? 0);

  Future<void> markSeen(String uid, String requestId) async {
    value = {...value, _key(uid, requestId): DateTime.now().millisecondsSinceEpoch};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(value));
  }
}
