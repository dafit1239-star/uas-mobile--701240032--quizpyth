import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection('profiles').doc(uid);

  Future<UserProfile?> fetch(String uid) async {
    final snap = await _doc(uid).get();
    final data = snap.data();
    return data == null ? null : UserProfile.fromMap(data, uid);
  }

  Future<void> saveName(String uid, String nama) => _doc(uid).set({
        'nama': nama,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  /// [base64] null berarti hapus foto.
  Future<void> savePhoto(String uid, String? base64) => _doc(uid).set({
        'fotoBase64': base64 ?? FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<bool> isAdmin(String uid) async {
    final snap = await _db.collection('admins').doc(uid).get();
    return snap.exists;
  }

  Future<int> countQuestions(String uid) async {
    final r = await _db
        .collection('questions')
        .where('createdBy', isEqualTo: uid)
        .count()
        .get();
    return r.count ?? 0;
  }
}