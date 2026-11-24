import 'package:cloud_firestore/cloud_firestore.dart';

/// A customer's rating of a finished request: `reviews/{requestId}`.
/// Using the request id as the document id means one review per request.
class Review {
  const Review({
    required this.requestId,
    required this.customerName,
    required this.stars,
    required this.comment,
    this.createdAt,
  });

  final String requestId;
  final String customerName;
  final int stars;
  final String comment;
  final DateTime? createdAt;

  factory Review.fromFirestore(String id, Map<String, dynamic> d) => Review(
    requestId: id,
    customerName: d['customerName'] as String? ?? '',
    stars: (d['stars'] as num?)?.toInt() ?? 0,
    comment: d['comment'] as String? ?? '',
    createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
  );
}

class ReviewRepository {
  ReviewRepository({FirebaseFirestore? firestore}) : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  /// Saves the review AND updates the provider's average in one batch
  /// (both succeed or both fail). The rules check that the new average is
  /// computed correctly, so nobody can fake a rating.
  Future<void> submit({
    required String requestId,
    required String providerId,
    required String customerId,
    required String customerName,
    required int stars,
    required String comment,
  }) async {
    final providerRef = _db.collection('providers').doc(providerId);
    final current = (await providerRef.get()).data() ?? const {};
    final oldCount = (current['ratingCount'] as num?)?.toInt() ?? 0;
    final oldAverage = (current['ratingAverage'] as num?)?.toDouble() ?? 0;
    final newCount = oldCount + 1;
    // New average = (sum of old stars + new stars) / new count.
    final newAverage = (oldAverage * oldCount + stars) / newCount;

    final batch = _db.batch()
      ..set(_db.collection('reviews').doc(requestId), {
        'providerId': providerId,
        'customerId': customerId,
        'customerName': customerName,
        'stars': stars,
        'comment': comment,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(providerRef, {
        'ratingAverage': newAverage,
        'ratingCount': newCount,
        'lastReviewId': requestId,
      });
    await batch.commit();
  }

  /// Has this request already been rated?
  Stream<bool> watchExists(String requestId) =>
      _db.collection('reviews').doc(requestId).snapshots().map((s) => s.exists);

  /// Latest reviews of a provider (sorted on the phone, no extra index).
  Stream<List<Review>> watchForProvider(String providerId) {
    return _db
        .collection('reviews')
        .where('providerId', isEqualTo: providerId)
        .limit(30)
        .snapshots()
        .map((q) {
          final list = [
            for (final d in q.docs) Review.fromFirestore(d.id, d.data()),
          ];
          list.sort(
            (a, b) => (b.createdAt ?? DateTime.now()).compareTo(
              a.createdAt ?? DateTime.now(),
            ),
          );
          return list;
        });
  }
}
