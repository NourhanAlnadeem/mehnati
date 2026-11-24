import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../profile/domain/user_profile.dart';
import '../../requests/data/request_repository.dart';
import '../../requests/presentation/request_details_screen.dart';
import '../data/notification_repository.dart';
import '../domain/app_notification.dart';

/// "الإشعارات" (Figma Common 8): unread items have a light teal
/// background and a dot; tapping opens the request and marks it read.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.viewer,
    required this.notifications,
    required this.requests,
  });

  final UserProfile viewer;
  final NotificationRepository notifications;
  final RequestRepository requests;

  /// "منذ 5 دقائق", "منذ ساعة", "أمس"...
  static String timeAgo(DateTime? time) {
    if (time == null) return 'الآن';
    final d = DateTime.now().difference(time);
    if (d.inMinutes < 1) return 'الآن';
    if (d.inMinutes < 60) return 'منذ ${d.inMinutes} دقيقة';
    if (d.inHours < 24) return 'منذ ${d.inHours} ساعة';
    if (d.inDays == 1) return 'أمس';
    return 'منذ ${d.inDays} أيام';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabNotifications)),
      body: StreamBuilder<List<AppNotification>>(
        stream: notifications.watch(viewer.uid),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final list = snapshot.data!;
          if (list.isEmpty) {
            return Center(
              child: Text(
                AppStrings.noNotifications,
                style: AppTextStyles.secondary,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            itemCount: list.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSpacing.betweenCards),
            itemBuilder: (context, i) {
              final n = list[i];
              return Material(
                color: n.read ? AppColors.surface : AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  onTap: () {
                    if (!n.read) notifications.markRead(viewer.uid, n.id);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => RequestDetailsScreen(
                          requestId: n.requestId,
                          viewer: viewer,
                          requests: requests,
                          notifications: notifications,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.cardPadding),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(n.title, style: AppTextStyles.title),
                              if (n.body.isNotEmpty)
                                Text(
                                  n.body,
                                  style: AppTextStyles.secondary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              Text(
                                timeAgo(n.createdAt),
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        if (!n.read)
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
