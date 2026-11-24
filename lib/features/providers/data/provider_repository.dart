import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/provider_profile.dart';

/// Reads and writes provider work profiles (`providers/{uid}`).
class ProviderRepository {
  ProviderRepository({FirebaseFirestore? firestore}) : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _providers => _db.collection('providers');

  /// The current provider's own work profile (null = not set up yet).
  Stream<ProviderProfile?> watchProvider(String uid) {
    return _providers.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : ProviderProfile.fromFirestore(uid, data);
    });
  }

  /// Saves the work profile. Not awaited for the same offline reason as
  /// ProfileRepository.createProfile: the local copy updates at once.
  void saveProvider(ProviderProfile provider) {
    _providers.doc(provider.uid).set(provider.toDocument()).catchError((Object error) {
      // ignore: avoid_print
      print('Provider save failed: $error');
    });
  }

  /// «متاح لاستقبال الطلبات» on/off.
  void setAvailability(String uid, bool available) {
    _providers.doc(uid).update({
      'isAvailable': available,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Providers near the customer: everyone who covers [areaId], plus
  /// providers who live in the same governorate (neighboring areas).
  ///
  /// Two simple queries are merged by provider id (a Map removes
  /// duplicates). `get()` reads from the server, or from the phone's
  /// cache when there is no internet.
  Future<List<ProviderProfile>> fetchNearby({
    required String areaId,
    required String governorateId,
  }) async {
    final results = await Future.wait([
      _providers.where('coverageAreaIds', arrayContains: areaId).limit(100).get(),
      _providers.where('governorateId', isEqualTo: governorateId).limit(100).get(),
    ]);
    final byId = <String, ProviderProfile>{};
    for (final query in results) {
      for (final doc in query.docs) {
        byId[doc.id] = ProviderProfile.fromFirestore(doc.id, doc.data());
      }
    }
    // Customers see approved providers only.
    return byId.values.where((p) => p.isApproved).toList();
  }

  /// Providers of [specializationId] who cover [areaId].
  ///
  /// `arrayContains` finds documents whose list contains the value.
  /// This query needs a "composite index" (see firestore.indexes.json).
  /// Works offline too, from Firestore's local cache.
  Stream<List<ProviderProfile>> watchProvidersFor({
    required String specializationId,
    required String areaId,
  }) {
    return _providers
        .where('specializationId', isEqualTo: specializationId)
        .where('coverageAreaIds', arrayContains: areaId)
        .limit(50)
        .snapshots()
        .map(
          (query) =>
              [for (final doc in query.docs) ProviderProfile.fromFirestore(doc.id, doc.data())]
                  .where((p) => p.isApproved)
                  .toList(),
        );
  }
}
