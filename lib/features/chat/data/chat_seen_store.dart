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

  /// When the chat was last opened (very old date = never).
  DateTime seenAt(String requestId) => DateTime.fromMillisecondsSinceEpoch(value[requestId] ?? 0);

  Future<void> markSeen(String requestId) async {
    value = {...value, requestId: DateTime.now().millisecondsSinceEpoch};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(value));
  }
}
