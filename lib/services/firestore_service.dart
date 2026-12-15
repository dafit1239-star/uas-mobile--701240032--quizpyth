import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/category.dart';
import '../models/question.dart';
import '../models/score_record.dart';
import '../models/answer_record.dart';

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
    // ---------- Statistik ----------
  /// Jumlah soal per kategori: {categoryId: jumlah}
  Stream<Map<String, int>> questionCountsStream() {
    return _qs.snapshots().map((snap) {
      final m = <String, int>{};
      for (final d in snap.docs) {
        final id = (d.data()['categoryId'] as String?) ?? '';
        m[id] = (m[id] ?? 0) + 1;
      }
      return m;
    });
  }

  /// Skor terbaik milik satu pengguna per kategori: {categoryId: skor}
  Stream<Map<String, int>> bestScoresStream(String uid) {
    return _scores.where('uid', isEqualTo: uid).snapshots().map((snap) {
      final m = <String, int>{};
      for (final d in snap.docs) {
        final data = d.data();
        final id = (data['categoryId'] as String?) ?? '';
        final skor = (data['skor'] as num?)?.toInt() ?? 0;
        if (skor > (m[id] ?? -1)) m[id] = skor;
      }
      return m;
    });
  }

    // ---------- Jawaban dan statistik pemain ----------
  Future<void> saveAnswers({
    required String uid,
    required String nama,
    required String categoryId,
    required List<AnswerResult> results,
  }) async {
    if (results.isEmpty) return;
    final batch = _db.batch();
    final now = Timestamp.now();
    var benar = 0;
    for (final r in results) {
      if (r.benar) benar++;
      batch.set(_db.collection('answers').doc(), {
        'questionId': r.questionId,
        'categoryId': categoryId,
        'uid': uid,
        'namaPemain': nama,
        'benar': r.benar,
        'waktuMs': r.waktuMs,
        'createdAt': now,
      });
    }
    batch.set(
      _db.collection('userStats').doc(uid),
      {
        'nama': nama,
        'totalDijawab': FieldValue.increment(results.length),
        'totalBenar': FieldValue.increment(benar),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
    await batch.commit();
  }

  Stream<List<AnswerRecord>> answersStream(String questionId) {
    return _db
        .collection('answers')
        .where('questionId', isEqualTo: questionId)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => AnswerRecord.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<UserStat>> topPlayersStream() {
    return _db
        .collection('userStats')
        .orderBy('totalDijawab', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => UserStat.fromMap(d.data(), d.id)).toList());
  }
}