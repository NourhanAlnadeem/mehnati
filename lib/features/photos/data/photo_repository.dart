import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

/// One stored photo (id + the compressed JPEG bytes).
class StoredPhoto {
  const StoredPhoto(this.id, this.bytes);

  final String id;
  final Uint8List bytes;
}

/// Photos saved inside Firestore as bytes (`Blob`).
///
/// Why not Firebase Storage? It needs the paid Blaze plan. Firestore
/// documents can hold up to 1 MB, and the app compresses every photo to
/// about 100 KB, so each photo fits in its own small document. Each photo
/// is a separate document, so lists stay light and load quickly.
class PhotoRepository {
  PhotoRepository({FirebaseFirestore? firestore}) : _override = firestore;

  final FirebaseFirestore? _override;
  FirebaseFirestore get _db => _override ?? FirebaseFirestore.instance;

  /// The largest photo the rules accept (bytes).
  static const maxBytes = 300000;

  Map<String, dynamic> _doc(Uint8List bytes) => {
    'data': Blob(bytes),
    'createdAt': FieldValue.serverTimestamp(),
  };

  Uint8List? _bytes(Map<String, dynamic>? d) => (d?['data'] as Blob?)?.bytes;

  List<StoredPhoto> _list(QuerySnapshot<Map<String, dynamic>> q) => [
    for (final d in q.docs)
      if (_bytes(d.data()) != null) StoredPhoto(d.id, _bytes(d.data())!),
  ];

  // ----- Profile photo -----

  Stream<Uint8List?> watchAvatar(String uid) => _db
      .collection('avatars')
      .doc(uid)
      .snapshots()
      .map((s) => _bytes(s.data()))
      .handleError((Object _) {});

  void setAvatar(String uid, Uint8List bytes) =>
      _db.collection('avatars').doc(uid).set(_doc(bytes));

  // ----- ID photo (provider review) -----

  Stream<Uint8List?> watchIdPhoto(String uid) => _db
      .collection('idDocs')
      .doc(uid)
      .snapshots()
      .map((s) => _bytes(s.data()))
      .handleError((Object _) {});

  void setIdPhoto(String uid, Uint8List bytes) =>
      _db.collection('idDocs').doc(uid).set(_doc(bytes));

  // ----- Portfolio «أعمالي» -----

  CollectionReference<Map<String, dynamic>> _portfolio(String uid) =>
      _db.collection('providers').doc(uid).collection('portfolio');

  Stream<List<StoredPhoto>> watchPortfolio(String uid) =>
      _portfolio(uid).limit(12).snapshots().map(_list);

  void addPortfolio(String uid, Uint8List bytes) => _portfolio(uid).add(_doc(bytes));

  void deletePortfolio(String uid, String photoId) => _portfolio(uid).doc(photoId).delete();

  // ----- Photos of a request -----

  CollectionReference<Map<String, dynamic>> _requestPhotos(String requestId) =>
      _db.collection('requests').doc(requestId).collection('photos');

  Stream<List<StoredPhoto>> watchRequestPhotos(String requestId) =>
      _requestPhotos(requestId).limit(5).snapshots().map(_list).handleError((Object _) {});

  /// Called right after the request is created (works offline too).
  void addRequestPhotos(String requestId, List<Uint8List> photos) {
    for (final p in photos) {
      _requestPhotos(requestId).add(_doc(p));
    }
  }
}
