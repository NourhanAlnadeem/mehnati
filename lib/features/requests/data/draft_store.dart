import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// An unsent request saved on the phone (Figma "مسودة" / "ما ينتظر الإرسال").
class RequestDraft {
  const RequestDraft({
    required this.key,
    this.providerId,
    this.providerName,
    this.specializationId,
    this.description = '',
    this.preferredTime = 'asap',
    this.scheduleNote = '',
    this.toSeveral = false,
    required this.savedAt,
  });

  /// One draft per target: the provider id, or "broadcast".
  final String key;
  final String? providerId;
  final String? providerName;
  final String? specializationId;
  final String description;
  final String preferredTime;
  final String scheduleNote;
  final bool toSeveral;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => {
    'key': key,
    'providerId': providerId,
    'providerName': providerName,
    'specializationId': specializationId,
    'description': description,
    'preferredTime': preferredTime,
    'scheduleNote': scheduleNote,
    'toSeveral': toSeveral,
    'savedAt': savedAt.toIso8601String(),
  };

  factory RequestDraft.fromJson(Map<String, dynamic> j) => RequestDraft(
    key: j['key'] as String,
    providerId: j['providerId'] as String?,
    providerName: j['providerName'] as String?,
    specializationId: j['specializationId'] as String?,
    description: j['description'] as String? ?? '',
    preferredTime: j['preferredTime'] as String? ?? 'asap',
    scheduleNote: j['scheduleNote'] as String? ?? '',
    toSeveral: j['toSeveral'] as bool? ?? false,
    savedAt: DateTime.tryParse(j['savedAt'] as String? ?? '') ?? DateTime.now(),
  );
}

/// Keeps drafts on the phone only (never sent to the server), so writing
/// a request works without internet and nothing is lost if the app closes.
///
/// Data is stored as JSON text: `jsonEncode` turns maps/lists into text
/// and `jsonDecode` turns the text back into maps/lists.
class DraftStore {
  static const _prefsKey = 'request_drafts';

  Future<List<RequestDraft>> all() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    final drafts = [
      for (final j in list) RequestDraft.fromJson(j as Map<String, dynamic>),
    ];
    // Drafts older than 7 days expire (Figma: "مسودة تنتهي خلال 7 أيام").
    return drafts
        .where((d) => DateTime.now().difference(d.savedAt).inDays < 7)
        .toList();
  }

  Future<RequestDraft?> find(String key) async {
    for (final d in await all()) {
      if (d.key == key) return d;
    }
    return null;
  }

  Future<void> save(RequestDraft draft) async {
    final drafts = (await all()).where((d) => d.key != draft.key).toList()
      ..add(draft);
    await _write(drafts);
  }

  Future<void> remove(String key) async {
    await _write((await all()).where((d) => d.key != key).toList());
  }

  Future<void> _write(List<RequestDraft> drafts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode([for (final d in drafts) d.toJson()]),
    );
  }
}
