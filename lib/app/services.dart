import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../features/admin/data/admin_repository.dart';
import '../features/auth/data/auth_service.dart';
import '../features/chat/data/chat_repository.dart';
import '../features/chat/data/chat_seen_store.dart';
import '../features/notifications/data/notification_repository.dart';
import '../features/photos/data/photo_repository.dart';
import '../features/profile/data/profile_repository.dart';
import '../features/providers/data/provider_repository.dart';
import '../features/reports/data/report_repository.dart';
import '../features/requests/data/request_repository.dart';
import '../features/reviews/data/review_repository.dart';

/// One shared instance of each service for the whole app.
///
/// Instead of passing every repository through many screens, screens read
/// them from here: `AppServices.requests.create(...)`. This simple pattern
/// is called a "service locator". Bigger apps often use a package
/// (Riverpod, get_it) for the same idea.
abstract final class AppServices {
  static final auth = AuthService();
  static ProfileRepository profiles = ProfileRepository();
  static ProviderRepository providers = ProviderRepository();
  static RequestRepository requests = RequestRepository();
  static NotificationRepository notifications = NotificationRepository();
  static ReviewRepository reviews = ReviewRepository();
  static ChatRepository chat = ChatRepository();
  static final chatSeen = ChatSeenStore();
  static ReportRepository reports = ReportRepository();
  static AdminRepository admin = AdminRepository();
  static PhotoRepository photos = PhotoRepository();

  /// Swaps every repository to [db]. Used by tests and by the screenshot
  /// generator (test_screens/), which render screens with demo data.
  @visibleForTesting
  static void useFirestore(FirebaseFirestore db) {
    profiles = ProfileRepository(firestore: db);
    providers = ProviderRepository(firestore: db);
    requests = RequestRepository(firestore: db);
    notifications = NotificationRepository(firestore: db);
    reviews = ReviewRepository(firestore: db);
    chat = ChatRepository(firestore: db);
    reports = ReportRepository(firestore: db);
    admin = AdminRepository(firestore: db);
    photos = PhotoRepository(firestore: db);
  }
}
