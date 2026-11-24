import 'package:cloud_firestore/cloud_firestore.dart';

/// Admin review of a provider (Figma «حالة الاعتماد»).
enum VerificationStatus { pending, approved, rejected }

/// The public "work profile" of a service provider: `providers/{uid}`.
///
/// It is separate from `users/{uid}` on purpose: users/{uid} is private
/// (only its owner can read it), while providers/{uid} is public so
/// customers can find providers. Private data stays private.
class ProviderProfile {
  const ProviderProfile({
    required this.uid,
    required this.name,
    required this.specializationId,
    required this.governorateId,
    required this.areaId,
    required this.coverageAreaIds,
    this.bio,
    this.yearsExperience,
    this.isAvailable = true,
    this.ratingAverage = 0,
    this.ratingCount = 0,
    this.verificationStatus = VerificationStatus.pending,
    this.rejectReason,
  });

  final String uid;
  final String name;

  /// Exactly one specialization per provider.
  final String specializationId;

  /// Where the provider lives.
  final String governorateId;
  final String areaId;

  /// Areas the provider is willing to work in (one or more).
  final List<String> coverageAreaIds;

  /// Short description, e.g. "خبرة 10 سنوات في تمديدات المياه".
  final String? bio;

  /// Years of experience (optional, shown to customers).
  final int? yearsExperience;

  /// «متاح لاستقبال الطلبات» (Figma provider home). Customers can filter by it.
  final bool isAvailable;

  final double ratingAverage;
  final int ratingCount;

  /// Only approved providers appear to customers and receive requests.
  final VerificationStatus verificationStatus;

  /// Why the admin rejected the profile (shown to the provider).
  final String? rejectReason;

  bool get isApproved => verificationStatus == VerificationStatus.approved;

  factory ProviderProfile.fromFirestore(String uid, Map<String, dynamic> data) {
    return ProviderProfile(
      uid: uid,
      name: data['name'] as String? ?? '',
      specializationId: data['specializationId'] as String? ?? '',
      governorateId: data['governorateId'] as String? ?? '',
      areaId: data['areaId'] as String? ?? '',
      coverageAreaIds: List<String>.from(data['coverageAreaIds'] as List? ?? const []),
      bio: data['bio'] as String?,
      yearsExperience: (data['yearsExperience'] as num?)?.toInt(),
      isAvailable: data['isAvailable'] as bool? ?? true,
      ratingAverage: (data['ratingAverage'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.toInt() ?? 0,
      verificationStatus:
          VerificationStatus.values.asNameMap()[data['verificationStatus']] ??
          VerificationStatus.pending,
      rejectReason: data['rejectReason'] as String?,
    );
  }

  Map<String, dynamic> toDocument() => {
    'name': name,
    'specializationId': specializationId,
    'governorateId': governorateId,
    'areaId': areaId,
    'coverageAreaIds': coverageAreaIds,
    if (bio != null && bio!.isNotEmpty) 'bio': bio,
    if (yearsExperience != null) 'yearsExperience': yearsExperience,
    'isAvailable': isAvailable,
    'ratingAverage': ratingAverage,
    'ratingCount': ratingCount,
    'verificationStatus': verificationStatus.name,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
