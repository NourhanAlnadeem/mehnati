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
  static final profiles = ProfileRepository();
  static final providers = ProviderRepository();
  static final requests = RequestRepository();
  static final notifications = NotificationRepository();
  static final reviews = ReviewRepository();
  static final chat = ChatRepository();
  static final chatSeen = ChatSeenStore();
  static final reports = ReportRepository();
  static final admin = AdminRepository();
  static final photos = PhotoRepository();
}
