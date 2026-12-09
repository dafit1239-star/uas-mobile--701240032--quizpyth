import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../models/score_record.dart';

String pesanFirestore(Object e) {
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Anda tidak punya izin untuk aksi ini.';
      case 'unavailable':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Terjadi kesalahan (${e.code}).';
    }
  }
  return 'Terjadi kesalahan. Coba lagi.';
}

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _cats =>
      _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get _qs =>
      _db.collection('questions');

  /// Simpan banyak soal sekaligus (batch maksimal 500 operasi, dipakai 400).
  Future<void> addQuestions(List<Question> list) async {
    for (var i = 0; i < list.length; i += 400) {
      final batch = _db.batch();
      for (final q in list.skip(i).take(400)) {
        batch.set(_qs.doc(), q.toMap());
      }
      await batch.commit();
    }
  }
  // ---------- Kategori ----------
  Stream<List<Category>> categoriesStream() {
    return _cats.snapshots().map((snap) {
      final list =
          snap.docs.map((d) => Category.fromMap(d.data(), d.id)).toList();
      list.sort(
          (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
      return list;
    });
  }

  Future<void> addCategory(Category c) => _cats.add(c.toMap());

  Future<void> updateCategory(Category c) => _cats.doc(c.id).update({
        'nama': c.nama,
        'deskripsi': c.deskripsi,
      });

  /// Hapus kategori beserta seluruh soal di dalamnya.
  Future<void> deleteCategory(String id) async {
    final snap = await _qs.where('categoryId', isEqualTo: id).get();
    final batch = _db.batch();
    for (final d in snap.docs) {
      batch.delete(d.reference);
    }
    batch.delete(_cats.doc(id));
    await batch.commit();
  }

  // ---------- Soal ----------
  Stream<List<Question>> questionsStream(String categoryId) {
    return _qs
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snap) {
      final list =
          snap.docs.map((d) => Question.fromMap(d.data(), d.id)).toList();
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return list;
    });
  }
  
  Future<void> addQuestion(Question q) => _qs.add(q.toMap());
  
  Future<void> updateQuestion(Question q) =>
      _qs.doc(q.id).update(q.toMap());

  Future<void> deleteQuestion(String id) => _qs.doc(id).delete();

  // ---------- Skor ----------
  CollectionReference<Map<String, dynamic>> get _scores =>
      _db.collection('scores');

  Stream<List<ScoreRecord>> scoresStream(String categoryId) {
    return _scores
        .where('categoryId', isEqualTo: categoryId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ScoreRecord.fromMap(d.data(), d.id)).toList());
  }

  Future<void> addScore(ScoreRecord s) => _scores.add(s.toMap());
}