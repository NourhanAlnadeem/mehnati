import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/app_strings.dart';

/// Kinds of report (Figma «نوع البلاغ»), each with its own reasons.
enum ReportType {
  dispute(AppStrings.typeDispute, [
    AppStrings.reasonNotDone,
    AppStrings.reasonPrice,
    AppStrings.reasonNoShow,
    AppStrings.reasonCustomerAbsent,
    AppStrings.reasonDamage,
  ]),
  behavior(AppStrings.typeBehavior, [AppStrings.reasonRude, AppStrings.reasonOther]),
  fraud(AppStrings.typeFraud, [AppStrings.reasonFakeProfile, AppStrings.reasonPaymentOutside]),
  other(AppStrings.typeOther, [AppStrings.reasonOther]);

  const ReportType(this.label, this.reasons);

  final String label;
  final List<String> reasons;
}

/// received → reviewing → resolved (Figma «الحالات»).
enum ReportStatus { received, reviewing, resolved }

/// A report about a request: `reports/{id}`.
class Report {
  const Report({
    required this.id,
    required this.reporterId,
    required this.reporterName,
    required this.requestId,
    required this.requestTitle,
    required this.againstUid,
    required this.type,
    required this.reason,
    required this.details,
    this.status = ReportStatus.received,
    this.adminNote,
    this.createdAt,
  });

  final String id;
  final String reporterId;
  final String reporterName;
  final String requestId;

  /// e.g. «طلب #A1B2 · سباكة», so lists need no extra reads.
  final String requestTitle;

  /// The other party of the request (the one being reported).
  final String againstUid;
  final ReportType type;
  final String reason;
  final String details;
  final ReportStatus status;
  final String? adminNote;
  final DateTime? createdAt;

  factory Report.fromFirestore(String id, Map<String, dynamic> d) => Report(
    id: id,
    reporterId: d['reporterId'] as String? ?? '',
    reporterName: d['reporterName'] as String? ?? '',
    requestId: d['requestId'] as String? ?? '',
    requestTitle: d['requestTitle'] as String? ?? '',
    againstUid: d['againstUid'] as String? ?? '',
    type: ReportType.values.asNameMap()[d['type']] ?? ReportType.other,
    reason: d['reason'] as String? ?? '',
    details: d['details'] as String? ?? '',
    status: ReportStatus.values.asNameMap()[d['status']] ?? ReportStatus.received,
    adminNote: d['adminNote'] as String?,
    createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
  );
}

class ReportRepository {
  ReportRepository({FirebaseFirestore? firestore}) : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _reports => _db.collection('reports');

  List<Report> _sorted(QuerySnapshot<Map<String, dynamic>> q) {
    final list = [for (final d in q.docs) Report.fromFirestore(d.id, d.data())];
    list.sort((a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()));
    return list;
  }

  /// Sends a report. Not awaited (offline friendly).
  void send(Report r) {
    _reports.add({
      'reporterId': r.reporterId,
      'reporterName': r.reporterName,
      'requestId': r.requestId,
      'requestTitle': r.requestTitle,
      'againstUid': r.againstUid,
      'type': r.type.name,
      'reason': r.reason,
      'details': r.details,
      'status': ReportStatus.received.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// «بلاغاتي».
  Stream<List<Report>> watchMine(String uid) =>
      _reports.where('reporterId', isEqualTo: uid).limit(100).snapshots().map(_sorted);

  /// Admin: every report, newest first.
  Stream<List<Report>> watchAll() => _reports.limit(200).snapshots().map(_sorted);

  /// Admin: moves the report on, with an optional note for the reporter.
  void setStatus(String id, ReportStatus status, {String? adminNote}) {
    _reports.doc(id).update({
      'status': status.name,
      if ((adminNote ?? '').isNotEmpty) 'adminNote': adminNote,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
