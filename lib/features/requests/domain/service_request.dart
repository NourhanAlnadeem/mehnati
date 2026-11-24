import 'package:cloud_firestore/cloud_firestore.dart';

/// Life of a request in version 1:
///
///   pending ──accept──▶ accepted ──complete──▶ completed
///      │ └──decline──▶ declined
///      └──cancel (customer)──▶ cancelled
enum RequestStatus { pending, accepted, declined, completed, cancelled }

/// When the customer would like the work done (Figma "الموعد المفضّل").
enum PreferredTime { asap, today, scheduled }

/// A service request: `requests/{id}`.
///
/// Phone numbers are NOT stored here (everyone in the request could read
/// them). They live in `requests/{id}/contact/...` and the rules let the
/// other party read them only after the provider accepts.
class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.providerId,
    required this.providerName,
    required this.specializationId,
    required this.description,
    required this.governorateId,
    required this.areaId,
    this.neighborhood,
    this.landmark,
    required this.preferredTime,
    this.scheduleNote,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String customerId;
  final String customerName;
  final String providerId;
  final String providerName;
  final String specializationId;
  final String description;
  final String governorateId;
  final String areaId;
  final String? neighborhood;
  final String? landmark;
  final PreferredTime preferredTime;
  final String? scheduleNote;
  final RequestStatus status;
  final DateTime? createdAt;

  /// Still needs action (shown in "active" lists).
  bool get isActive => status == RequestStatus.pending || status == RequestStatus.accepted;

  factory ServiceRequest.fromFirestore(String id, Map<String, dynamic> d) {
    return ServiceRequest(
      id: id,
      customerId: d['customerId'] as String? ?? '',
      customerName: d['customerName'] as String? ?? '',
      providerId: d['providerId'] as String? ?? '',
      providerName: d['providerName'] as String? ?? '',
      specializationId: d['specializationId'] as String? ?? '',
      description: d['description'] as String? ?? '',
      governorateId: d['governorateId'] as String? ?? '',
      areaId: d['areaId'] as String? ?? '',
      neighborhood: d['neighborhood'] as String?,
      landmark: d['landmark'] as String?,
      preferredTime: PreferredTime.values.asNameMap()[d['preferredTime']] ?? PreferredTime.asap,
      scheduleNote: d['scheduleNote'] as String?,
      status: RequestStatus.values.asNameMap()[d['status']] ?? RequestStatus.pending,
      // A just-created request has no server time yet (pending write).
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toNewDocument() => {
    'customerId': customerId,
    'customerName': customerName,
    'providerId': providerId,
    'providerName': providerName,
    'specializationId': specializationId,
    'description': description,
    'governorateId': governorateId,
    'areaId': areaId,
    if (neighborhood != null && neighborhood!.isNotEmpty) 'neighborhood': neighborhood,
    if (landmark != null && landmark!.isNotEmpty) 'landmark': landmark,
    'preferredTime': preferredTime.name,
    if (scheduleNote != null && scheduleNote!.isNotEmpty) 'scheduleNote': scheduleNote,
    'status': RequestStatus.pending.name,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
