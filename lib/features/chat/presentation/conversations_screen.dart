import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../profile/domain/user_profile.dart';
import '../../requests/domain/service_request.dart';
import 'chat_screen.dart';

/// Chats with unread messages (for the red badge on «الرسائل»).
int unreadChats(List<ServiceRequest> requests, String myUid) => requests
    .where(
      (r) =>
          r.isBooked &&
          r.lastMessageAt != null &&
          r.lastSenderId != myUid &&
          r.lastMessageAt!.isAfter(AppServices.chatSeen.seenAt(r.id)),
    )
    .length;

/// «الرسائل» (Figma Common): one row per booked request with a chat,
/// newest first, with the number of new messages.
class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key, required this.viewer, required this.myRequests});

  final UserProfile viewer;

  /// The user's requests (shared with the home screen, read once).
  final Stream<List<ServiceRequest>> myRequests;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabMessages)),
      body: StreamBuilder<List<ServiceRequest>>(
        stream: myRequests,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final chats = snap.data!.where((r) => r.isBooked).toList()
            ..sort((a, b) {
              final at = a.lastMessageAt ?? a.createdAt ?? DateTime(2000);
              final bt = b.lastMessageAt ?? b.createdAt ?? DateTime(2000);
              return bt.compareTo(at);
            });
          if (chats.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  AppStrings.noChats,
                  style: AppTextStyles.secondary,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // Redraw when a chat is opened (its count goes back to zero).
          return ValueListenableBuilder(
            valueListenable: AppServices.chatSeen,
            builder: (context, _, _) => ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              itemCount: chats.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.betweenCards),
              itemBuilder: (context, i) => _ChatRow(request: chats[i], myUid: viewer.uid),
            ),
          );
        },
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({required this.request, required this.myUid});

  final ServiceRequest request;
  final String myUid;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final name = myUid == r.customerId ? r.providerName : r.customerName;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ChatScreen(request: r, myUid: myUid),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.cardPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.surfaceMuted,
                child: Text(
                  name.isEmpty ? '؟' : name.characters.first,
                  style: AppTextStyles.title.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppTextStyles.title),
                    Text(
                      r.lastMessage ?? '${AppStrings.requestNo}${r.shortId}',
                      style: AppTextStyles.secondary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Count only when something new arrived since the chat was opened.
              if (r.lastMessageAt != null &&
                  r.lastSenderId != myUid &&
                  r.lastMessageAt!.isAfter(AppServices.chatSeen.seenAt(r.id)))
                StreamBuilder<int>(
                  stream: AppServices.chat.watchUnread(
                    r.id,
                    myUid,
                    AppServices.chatSeen.seenAt(r.id),
                  ),
                  builder: (context, snap) {
                    final n = snap.data ?? 0;
                    if (n == 0) return const SizedBox.shrink();
                    return CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        '$n',
                        style: AppTextStyles.caption.copyWith(color: AppColors.onPrimary),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
