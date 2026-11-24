import 'package:cloud_firestore/cloud_firestore.dart';

/// The two roles in Mehnati.
enum UserRole { customer, provider }

/// One user's profile, saved in Firestore at `users/{uid}`.
///
/// "Model" classes like this one turn Firestore's raw maps
/// (`Map<String, dynamic>`) into typed Dart objects, so the rest of the
/// app writes `profile.name` instead of `data['name']` and the compiler
/// catches typos.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.phone,
    required this.name,
    required this.role,
    required this.governorateId,
    required this.areaId,
    this.neighborhood,
    this.landmark,
    required this.termsVersion,
  });

  final String uid;
  final String phone;
  final String name;
  final UserRole role;
  final String governorateId;
  final String areaId;

  /// Typed by the user, e.g. "شارع عمر المختار". Asked when the customer
  /// sends a first request, not at sign-up, so it can be null.
  final String? neighborhood;

  /// Optional help to find the place, e.g. "قرب مسجد الشفاء".
  final String? landmark;

  /// Which version of the Terms the user accepted.
  final String termsVersion;

  /// Reads a profile from a Firestore document.
  factory UserProfile.fromFirestore(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      phone: data['phone'] as String? ?? '',
      name: data['name'] as String? ?? '',
      role: data['role'] == 'provider' ? UserRole.provider : UserRole.customer,
      governorateId: data['governorateId'] as String? ?? '',
      areaId: data['areaId'] as String? ?? '',
      neighborhood: data['neighborhood'] as String?,
      landmark: data['landmark'] as String?,
      termsVersion: data['termsVersion'] as String? ?? '',
    );
  }

  /// The map we write when the profile is first created.
  /// `FieldValue.serverTimestamp()` asks Firestore to fill in the
  /// server's time, which cannot be faked by the phone's clock.
  Map<String, dynamic> toNewDocument() => {
        'phone': phone,
        'name': name,
        'role': role.name, // "customer" or "provider"
        'governorateId': governorateId,
        'areaId': areaId,
        if (neighborhood != null && neighborhood!.isNotEmpty) 'neighborhood': neighborhood,
        if (landmark != null && landmark!.isNotEmpty) 'landmark': landmark,
        'termsVersion': termsVersion,
        'termsAcceptedAt': FieldValue.serverTimestamp(),
        'createdAt': FieldValue.serverTimestamp(),
      };
}
