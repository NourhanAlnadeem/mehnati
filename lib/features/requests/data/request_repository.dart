import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/service_request.dart';

/// Private details of one party on a request: `requests/{id}/contact/{uid}`.
class ContactInfo {
  const ContactInfo({required this.phone, this.neighborhood, this.landmark});

  final String phone;
  final String? neighborhood;
  final String? landmark;
}

/// Reads and writes service requests and their offers.
class RequestRepository {
  RequestRepository({FirebaseFirestore? firestore}) : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requests => _db.collection('requests');

  /// Creates a request and returns its new id.
  ///
  /// `doc()` makes the id on the phone, so we know it immediately even
  /// offline; the batch saves locally and syncs when online.
  /// The customer's phone and exact address go into the private
  /// "contact" document (shown to the chosen provider only after booking).
  String create(
    ServiceRequest request, {
    required String customerPhone,
    String? neighborhood,
    String? landmark,
  }) {
    final doc = _requests.doc();
    final batch = _db.batch()
      ..set(doc, request.toNewDocument())
      ..set(doc.collection('contact').doc(request.customerId), {
        'phone': customerPhone,
        if ((neighborhood ?? '').isNotEmpty) 'neighborhood': neighborhood,
        if ((landmark ?? '').isNotEmpty) 'landmark': landmark,
      });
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

  List<ServiceRequest> _sorted(QuerySnapshot<Map<String, dynamic>> q) {
    final list = [for (final d in q.docs) ServiceRequest.fromFirestore(d.id, d.data())];
    // Sorted on the phone, so Firestore needs no extra index.
    list.sort((a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()));
    return list;
  }

  /// Requests where the user is the customer or the (chosen) provider.
  Stream<List<ServiceRequest>> watchMine(String uid, {required bool asProvider}) {
    return _requests
        .where(asProvider ? 'providerId' : 'customerId', isEqualTo: uid)
        .limit(100)
        .snapshots()
        .map(_sorted);
  }

  /// Open "several providers" requests a provider can make an offer on:
  /// same specialization, in one of the provider's coverage areas.
  /// (`whereIn` accepts up to 30 values, so coverage is limited to 30 areas.)
  Stream<List<ServiceRequest>> watchOpenFor({
    required String specializationId,
    required List<String> areaIds,
  }) {
    if (areaIds.isEmpty) return Stream.value(const []);
    return _requests
        .where('status', isEqualTo: RequestStatus.open.name)
        .where('specializationId', isEqualTo: specializationId)
        .where('areaId', whereIn: areaIds.take(30).toList())
        .limit(50)
        .snapshots()
        .map(_sorted);
  }

  /// Moves the request to a new status (the rules allow only valid moves).
  void setStatus(String id, RequestStatus status) {
    _requests.doc(id).update({'status': status.name, 'updatedAt': FieldValue.serverTimestamp()});
  }

  // ----- Offers -----

  CollectionReference<Map<String, dynamic>> _offers(String requestId) =>
      _requests.doc(requestId).collection('offers');

  /// Offers on a request, cheapest first (Figma "الأقل سعرًا").
  Stream<List<Offer>> watchOffers(String requestId) => _offers(requestId).snapshots().map((q) {
    final list = [for (final d in q.docs) Offer.fromFirestore(d.id, d.data())];
    list.sort((a, b) => a.price.compareTo(b.price));
    return list;
  });

  /// The current provider's own offer on a request (null = none yet).
  Stream<Offer?> watchMyOffer(String requestId, String providerId) =>
      _offers(requestId).doc(providerId).snapshots().map((s) {
        final data = s.data();
        return data == null ? null : Offer.fromFirestore(s.id, data);
      });

  /// Sends (or replaces) the provider's offer, and stores their phone
  /// privately so the customer sees it only after choosing this offer.
  void sendOffer(String requestId, Offer offer, {required String providerPhone}) {
    final batch = _db.batch()
      ..set(_offers(requestId).doc(offer.providerId), offer.toDocument())
      ..set(_requests.doc(requestId).collection('contact').doc(offer.providerId), {
        'phone': providerPhone,
      });
    batch.commit().catchError((Object e) {
      // ignore: avoid_print
      print('Offer save failed: $e');
    });
  }

  /// The customer chooses an offer: the booking is confirmed with this
  /// provider and price (Figma "تم تأكيد الحجز").
  void chooseOffer(String requestId, Offer offer) {
    _requests.doc(requestId).update({
      'status': RequestStatus.confirmed.name,
      'providerId': offer.providerId,
      'providerName': offer.providerName,
      'price': offer.price,
      // Old offers have no split: all of the price counts as labor.
      'laborPrice': offer.laborPrice ?? offer.price,
      'materialsPrice': offer.materialsPrice ?? 0,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // ----- Price change after seeing the work -----

  /// The provider proposes a new materials amount (labor stays the same).
  void proposePrice(ServiceRequest r, int materials, String reason) {
    _requests.doc(r.id).update({
      'proposedMaterials': materials,
      'proposedPrice': r.laborPrice! + materials,
      'proposedReason': reason,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// The provider confirms the cash received after completion (once).
  void confirmReceipt(String requestId, int amount) {
    _requests.doc(requestId).update({
      'receivedAmount': amount,
      'receivedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// The customer accepts: the proposal becomes the agreed price.
  void acceptPrice(ServiceRequest r) {
    _requests.doc(r.id).update({
      'price': r.proposedPrice,
      'materialsPrice': r.proposedMaterials,
      'proposedMaterials': FieldValue.delete(),
      'proposedPrice': FieldValue.delete(),
      'proposedReason': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// The customer rejects: the old price stays.
  void rejectPrice(ServiceRequest r) {
    _requests.doc(r.id).update({
      'proposedMaterials': FieldValue.delete(),
      'proposedPrice': FieldValue.delete(),
      'proposedReason': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// The other party's private details, or null while not allowed yet.
  Stream<ContactInfo?> watchContact(String requestId, String uid) {
    return _requests
        .doc(requestId)
        .collection('contact')
        .doc(uid)
        .snapshots()
        .map((s) {
          final d = s.data();
          if (d == null) return null;
          return ContactInfo(
            phone: d['phone'] as String? ?? '',
            neighborhood: d['neighborhood'] as String?,
            landmark: d['landmark'] as String?,
          );
        })
        .handleError((Object _) {}); // permission denied before booking
  }
}
