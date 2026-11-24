import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/domain/provider_profile.dart';

/// Admin work: approving providers and seeing area coverage.
///
/// Who is an admin is decided on the server: `admins/{uid}` exists.
/// The app only reads that to decide whether to show «لوحة الإدارة»;
/// the security rules check it again for every admin action.
class AdminRepository {
  AdminRepository({FirebaseFirestore? firestore}) : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _providers => _db.collection('providers');

  Stream<bool> watchIsAdmin(String uid) => _db
      .collection('admins')
      .doc(uid)
      .snapshots()
      .map((s) => s.exists)
      .handleError((Object _) {}); // not signed in / offline: treat as no

  List<ProviderProfile> _list(QuerySnapshot<Map<String, dynamic>> q) => [
    for (final d in q.docs) ProviderProfile.fromFirestore(d.id, d.data()),
  ];

  /// Profiles waiting for review. Old profiles without the field are
  /// included too, so they can be reviewed once.
  Stream<List<ProviderProfile>> watchAwaitingReview() => _providers
      .limit(300)
      .snapshots()
      .map(
        (q) => _list(q).where((p) => p.verificationStatus == VerificationStatus.pending).toList(),
      );

  /// Every provider (for the areas coverage screen).
  Stream<List<ProviderProfile>> watchAllProviders() => _providers.limit(500).snapshots().map(_list);

  void approve(String uid) {
    _providers.doc(uid).update({
      'verificationStatus': VerificationStatus.approved.name,
      'rejectReason': FieldValue.delete(),
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }

  void reject(String uid, String reason) {
    _providers.doc(uid).update({
      'verificationStatus': VerificationStatus.rejected.name,
      'rejectReason': reason,
      'reviewedAt': FieldValue.serverTimestamp(),
    });
  }
}
