import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/saved_address.dart';
import '../domain/user_profile.dart';

/// Reads and writes user profiles in Firestore (`users/{uid}`).
///
/// Offline note: Firestore keeps a copy of data on the phone. Reading
/// works from that copy when there is no internet, and writes are saved
/// on the phone first and sent to the server when the connection returns.
class ProfileRepository {
  ProfileRepository({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;
  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('users').doc(uid);

  /// Emits the profile now and after every change; `null` = no profile yet.
  Stream<UserProfile?> watchProfile(String uid) {
    return _doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : UserProfile.fromFirestore(uid, data);
    });
  }

  /// Saves new name/location. For providers the public card is updated
  /// too, so customers see the same name.
  void updateProfile(UserProfile profile, {required bool isProvider}) {
    final changes = {
      'name': profile.name,
      'governorateId': profile.governorateId,
      'areaId': profile.areaId,
      'neighborhood': profile.neighborhood ?? '',
      'landmark': profile.landmark ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    _doc(profile.uid).update(changes);
    if (isProvider) {
      _db.collection('providers').doc(profile.uid).update({
        'name': profile.name,
        'governorateId': profile.governorateId,
        'areaId': profile.areaId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // ----- Favorites: users/{uid}/favorites/{providerId} -----

  Stream<Set<String>> watchFavoriteIds(String uid) =>
      _doc(uid)
          .collection('favorites')
          .snapshots()
          .map((q) => {for (final d in q.docs) d.id});

  void setFavorite(String uid, String providerId, bool favorite) {
    final ref = _doc(uid).collection('favorites').doc(providerId);
    favorite
        ? ref.set({'createdAt': FieldValue.serverTimestamp()})
        : ref.delete();
  }

  // ----- Saved addresses: users/{uid}/addresses/{id} -----

  Stream<List<SavedAddress>> watchAddresses(String uid) => _doc(uid)
      .collection('addresses')
      .snapshots()
      .map(
        (q) => [
          for (final d in q.docs) SavedAddress.fromFirestore(d.id, d.data()),
        ],
      );

  void addAddress(String uid, SavedAddress address) {
    _doc(uid).collection('addresses').add(address.toDocument());
  }

  void deleteAddress(String uid, String id) {
    _doc(uid).collection('addresses').doc(id).delete();
  }

  /// Switches between customer and provider mode
  /// ("one account, two modes" in Figma Common 5 and Account).
  Future<void> switchRole(String uid, UserRole role) {
    return _doc(uid)
        .update({'role': role.name, 'updatedAt': FieldValue.serverTimestamp()});
  }

  /// Deletes the user's data (private profile and public work profile).
  /// The sign-in account itself is deleted by AuthService afterwards.
  Future<void> deleteUserData(String uid) async {
    await _db.collection('providers').doc(uid).delete();
    await _doc(uid).delete();
  }

  /// Creates the profile.
  ///
  /// We do NOT wait for the server here. With a weak connection that could
  /// take a long time, but the local copy updates instantly, so
  /// [watchProfile] emits the new profile right away and the app moves on.
  /// Firestore sends the data to the server when it can.
  void createProfile(UserProfile profile) {
    _doc(profile.uid).set(profile.toNewDocument()).catchError((Object error) {
      // Rejected by the server (e.g. security rules). Logged for debugging.
      // ignore: avoid_print
      print('Profile save failed: $error');
    });
  }
}
