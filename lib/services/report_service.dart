import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/content_report.dart';
import '../models/question.dart';

class ReportService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('reports');

  /// ID dokumen = soal_pelapor, jadi satu orang hanya bisa melapor sekali per soal.
  Future<void> submit(ContentReport r) =>
      _col.doc('${r.questionId}_${r.reportedBy}').set(r.toMap());

  Stream<List<ContentReport>> reportsStream() {
    return _col.snapshots().map((snap) {
      final list = snap.docs
          .map((d) => ContentReport.fromMap(d.data(), d.id))
          .toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> setStatus(String id, String status) => _col.doc(id).update({
        'status': status,
        'handledAt': FieldValue.serverTimestamp(),
      });

  /// Hapus soal, lalu tandai semua laporan soal itu sebagai selesai.
  Future<void> deleteQuestionAndResolve(String questionId) async {
    final laporan = await _col.where('questionId', isEqualTo: questionId).get();
    final batch = _db.batch();
    batch.delete(_db.collection('questions').doc(questionId));
    for (final d in laporan.docs) {
      batch.update(d.reference, {
        'status': 'selesai',
        'handledAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<Question?> getQuestion(String id) async {
    final snap = await _db.collection('questions').doc(id).get();
    final data = snap.data();
    return data == null ? null : Question.fromMap(data, snap.id);
  }
}