import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/service_request.dart';

/// Reads and writes service requests (`requests/{id}`).
class RequestRepository {
  RequestRepository({FirebaseFirestore? firestore}) : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requests => _db.collection('requests');

  /// Creates a request and returns its new id.
  ///
  /// `doc()` makes the id on the phone, so we know it immediately even
  /// offline; `set()` then saves locally and syncs when online.
  /// The customer's phone goes into a separate "contact" document that the
  /// provider can read only after accepting (see firestore.rules).
  String create(ServiceRequest request, {required String customerPhone}) {
    final doc = _requests.doc();
    final batch = _db.batch()
      ..set(doc, request.toNewDocument())
      ..set(doc.collection('contact').doc('customer'), {'phone': customerPhone});
    batch.commit().catchError((Object e) {
      // ignore: avoid_print
      print('Request save failed: $e');
    });
    return doc.id;
  }

  Stream<ServiceRequest?> watch(String id) => _requests.doc(id).snapshots().map((s) {
    final data = s.data();
    return data == null ? null : ServiceRequest.fromFirestore(s.id, data);
  });

  /// Requests where the user is the customer ([asProvider] false)
  /// or the provider ([asProvider] true), newest first.
  ///
  /// We sort on the phone instead of using orderBy, so Firestore does not
  /// need an extra index for each query.
  Stream<List<ServiceRequest>> watchMine(String uid, {required bool asProvider}) {
    return _requests
        .where(asProvider ? 'providerId' : 'customerId', isEqualTo: uid)
        .limit(100)
        .snapshots()
        .map((q) {
          final list = [for (final d in q.docs) ServiceRequest.fromFirestore(d.id, d.data())];
          list.sort(
            (a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()),
          );
          return list;
        });
  }

  /// Changes only the status (the rules allow nothing else).
  void setStatus(String id, RequestStatus status) {
    _requests.doc(id).update({'status': status.name, 'updatedAt': FieldValue.serverTimestamp()});
  }

  /// The provider shares their phone when accepting.
  void shareProviderPhone(String id, String phone) {
    _requests.doc(id).collection('contact').doc('provider').set({'phone': phone});
  }

  /// The other party's phone, or null while it is not allowed yet.
  Stream<String?> watchContactPhone(String requestId, {required bool ofProvider}) {
    return _requests
        .doc(requestId)
        .collection('contact')
        .doc(ofProvider ? 'provider' : 'customer')
        .snapshots()
        .map((s) => s.data()?['phone'] as String?)
        .handleError((Object _) {}); // permission denied before acceptance
  }
}
