import 'package:cloud_firestore/cloud_firestore.dart';

/// Who receives the request (Figma "إرسال الطلب إلى").
enum RequestMode {
  /// "هذا الحرفي فقط": sent to one chosen provider.
  direct,

  /// "عدة حرفيين": every matching provider in the area can send an offer.
  broadcast,
}

/// Full life of a request (Figma customer + provider flows):
///
///   open / pending ──offers──▶ customer chooses ──▶ confirmed
///   confirmed ──▶ onTheWay ──▶ inProgress ──▶ done (provider finished)
///   done ──customer confirms──▶ completed ──▶ rating
///
///   pending ──provider declines──▶ declined
///   open / pending ──customer cancels──▶ cancelled
enum RequestStatus {
  open, // broadcast, waiting for offers
  pending, // direct, waiting for the provider's offer
  confirmed, // customer chose an offer: booking confirmed
  onTheWay,
  inProgress,
  done, // provider says finished, customer must confirm
  completed,
  declined,
  cancelled,
}

/// When the customer would like the work done (Figma "الموعد المفضّل").
enum PreferredTime { asap, today, scheduled }

/// A service request: `requests/{id}`.
///
/// Private details (phone numbers, exact street and landmark) are NOT
/// stored here, because many providers can read an open request. They
/// live in `requests/{id}/contact/{uid}` and the rules show them only to
/// the chosen provider after the booking is confirmed.
class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.mode,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    required this.specializationId,
    required this.description,
    required this.governorateId,
    required this.areaId,
    required this.preferredTime,
    this.scheduleNote,
    required this.status,
    this.price,
    this.laborPrice,
    this.materialsPrice,
    this.proposedMaterials,
    this.proposedPrice,
    this.proposedReason,
    this.receivedAmount,
    this.receivedAt,
    this.createdAt,
    this.updatedAt,
    this.lastMessage,
    this.lastMessageAt,
    this.lastSenderId,
  });

  final String id;
  final RequestMode mode;
  final String customerId;
  final String customerName;

  /// Empty for a broadcast request until the customer chooses an offer.
  final String providerId;
  final String providerName;
  final String specializationId;
  final String description;
  final String governorateId;
  final String areaId;
  final PreferredTime preferredTime;
  final String? scheduleNote;
  final RequestStatus status;

  /// Agreed price in shekels (₪), set when an offer is chosen.
  final int? price;

  /// The agreed price split (copied from the chosen offer).
  /// Labor never changes; materials may change with the customer's OK.
  final int? laborPrice;
  final int? materialsPrice;

  /// A price change proposed by the provider after seeing the work,
  /// waiting for the customer's answer (null = none).
  final int? proposedMaterials;
  final int? proposedPrice;
  final String? proposedReason;

  bool get hasPriceProposal => proposedPrice != null;

  /// Cash the provider confirms receiving after completion (null = not yet).
  /// Less than [price] opens a report to the admin.
  final int? receivedAmount;
  final DateTime? receivedAt;

  /// Completed, and the provider has not confirmed the cash yet.
  bool get receiptPending => status == RequestStatus.completed && receivedAmount == null;

  /// Only requests booked with a labor/materials split can be re-priced.
  bool get canProposePrice =>
      laborPrice != null &&
      !hasPriceProposal &&
      (status == RequestStatus.confirmed ||
          status == RequestStatus.onTheWay ||
          status == RequestStatus.inProgress);

  final DateTime? createdAt;

  /// Last change (e.g. when the work was confirmed as completed).
  final DateTime? updatedAt;

  /// Chat summary, for the messages list (Figma «الرسائل»).
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final String? lastSenderId;

  /// Short number shown to people, e.g. «طلب #A1B2».
  String get shortId => id.length < 4 ? id : id.substring(id.length - 4).toUpperCase();

  /// Still waiting for offers / a choice.
  bool get isWaitingForOffers => status == RequestStatus.open || status == RequestStatus.pending;

  /// Booked and not finished yet.
  bool get isOngoing =>
      status == RequestStatus.confirmed ||
      status == RequestStatus.onTheWay ||
      status == RequestStatus.inProgress ||
      status == RequestStatus.done;

  /// Shown in "active" lists.
  bool get isActive => isWaitingForOffers || isOngoing;

  /// Booked: phones and the exact address are shared from here on.
  bool get isBooked => isOngoing || status == RequestStatus.completed;

  factory ServiceRequest.fromFirestore(String id, Map<String, dynamic> d) {
    return ServiceRequest(
      id: id,
      mode: RequestMode.values.asNameMap()[d['mode']] ?? RequestMode.direct,
      customerId: d['customerId'] as String? ?? '',
      customerName: d['customerName'] as String? ?? '',
      providerId: d['providerId'] as String? ?? '',
      providerName: d['providerName'] as String? ?? '',
      specializationId: d['specializationId'] as String? ?? '',
      description: d['description'] as String? ?? '',
      governorateId: d['governorateId'] as String? ?? '',
      areaId: d['areaId'] as String? ?? '',
      preferredTime: PreferredTime.values.asNameMap()[d['preferredTime']] ?? PreferredTime.asap,
      scheduleNote: d['scheduleNote'] as String?,
      status: RequestStatus.values.asNameMap()[d['status']] ?? RequestStatus.pending,
      price: (d['price'] as num?)?.toInt(),
      laborPrice: (d['laborPrice'] as num?)?.toInt(),
      materialsPrice: (d['materialsPrice'] as num?)?.toInt(),
      proposedMaterials: (d['proposedMaterials'] as num?)?.toInt(),
      proposedPrice: (d['proposedPrice'] as num?)?.toInt(),
      proposedReason: d['proposedReason'] as String?,
      receivedAmount: (d['receivedAmount'] as num?)?.toInt(),
      receivedAt: (d['receivedAt'] as Timestamp?)?.toDate(),
      // A just-created request has no server time yet (pending write).
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate(),
      lastMessage: d['lastMessage'] as String?,
      lastMessageAt: (d['lastMessageAt'] as Timestamp?)?.toDate(),
      lastSenderId: d['lastSenderId'] as String?,
    );
  }

  Map<String, dynamic> toNewDocument() => {
    'mode': mode.name,
    'customerId': customerId,
    'customerName': customerName,
    'providerId': providerId,
    'providerName': providerName,
    'specializationId': specializationId,
    'description': description,
    'governorateId': governorateId,
    'areaId': areaId,
    'preferredTime': preferredTime.name,
    if (scheduleNote != null && scheduleNote!.isNotEmpty) 'scheduleNote': scheduleNote,
    'status': (mode == RequestMode.broadcast ? RequestStatus.open : RequestStatus.pending).name,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}

/// A provider's offer on a request: `requests/{id}/offers/{providerUid}`
/// (Figma "العروض المستلمة": price, arrival time, rating).
class Offer {
  const Offer({
    required this.providerId,
    required this.providerName,
    required this.price,
    this.laborPrice,
    this.materialsPrice,
    required this.arrival,
    this.validHours = 24,
    this.note,
    this.ratingAverage = 0,
    this.ratingCount = 0,
    this.createdAt,
  });

  final String providerId;
  final String providerName;

  /// Total for the customer = labor + materials (Figma «سعر العرض للعميل»).
  final int price;
  final int? laborPrice;
  final int? materialsPrice;

  /// How long the offer stays valid (Figma «صلاحية العرض»): 24, 48 or 72.
  final int validHours;

  /// An old offer is hidden, so the customer never books a stale price.
  bool get isExpired =>
      createdAt != null && DateTime.now().isAfter(createdAt!.add(Duration(hours: validHours)));

  /// e.g. "اليوم خلال ساعتين" or "غدًا صباحًا".
  final String arrival;
  final String? note;
  final double ratingAverage;
  final int ratingCount;
  final DateTime? createdAt;

  factory Offer.fromFirestore(String id, Map<String, dynamic> d) => Offer(
    providerId: id,
    providerName: d['providerName'] as String? ?? '',
    price: (d['price'] as num?)?.toInt() ?? 0,
    laborPrice: (d['laborPrice'] as num?)?.toInt(),
    materialsPrice: (d['materialsPrice'] as num?)?.toInt(),
    validHours: (d['validHours'] as num?)?.toInt() ?? 24,
    arrival: d['arrival'] as String? ?? '',
    note: d['note'] as String?,
    ratingAverage: (d['ratingAverage'] as num?)?.toDouble() ?? 0,
    ratingCount: (d['ratingCount'] as num?)?.toInt() ?? 0,
    createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
  );

  Map<String, dynamic> toDocument() => {
    'providerName': providerName,
    'price': price,
    if (laborPrice != null) 'laborPrice': laborPrice,
    if (materialsPrice != null) 'materialsPrice': materialsPrice,
    'arrival': arrival,
    'validHours': validHours,
    if ((note ?? '').isNotEmpty) 'note': note,
    'ratingAverage': ratingAverage,
    'ratingCount': ratingCount,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
