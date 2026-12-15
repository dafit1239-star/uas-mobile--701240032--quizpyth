import 'package:cloud_firestore/cloud_firestore.dart';

/// Hasil satu soal selama kuis berlangsung (belum disimpan ke Firestore).
class AnswerResult {
  final String questionId;
  final bool benar;
  final int waktuMs;

  const AnswerResult({
    required this.questionId,
    required this.benar,
    required this.waktuMs,
  });
}

/// Satu jawaban yang sudah tersimpan di koleksi `answers`.
class AnswerRecord {
  final String id;
  final String questionId;
  final String categoryId;
  final String uid;
  final String namaPemain;
  final bool benar;
  final int waktuMs;
  final DateTime createdAt;

  const AnswerRecord({
    required this.id,
    required this.questionId,
    required this.categoryId,
    required this.uid,
    required this.namaPemain,
    required this.benar,
    required this.waktuMs,
    required this.createdAt,
  });

  factory AnswerRecord.fromMap(Map<String, dynamic> m, String id) {
    final ts = m['createdAt'];
    return AnswerRecord(
      id: id,
      questionId: m['questionId'] ?? '',
      categoryId: m['categoryId'] ?? '',
      uid: m['uid'] ?? '',
      namaPemain: m['namaPemain'] ?? 'Pengguna',
      benar: m['benar'] == true,
      waktuMs: (m['waktuMs'] as num?)?.toInt() ?? 0,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

/// Statistik satu pemain untuk leaderboard umum.
class UserStat {
  final String uid;
  final String nama;
  final int totalDijawab;
  final int totalBenar;

  const UserStat({
    required this.uid,
    required this.nama,
    required this.totalDijawab,
    required this.totalBenar,
  });

  int get akurasi =>
      totalDijawab == 0 ? 0 : ((totalBenar / totalDijawab) * 100).round();

  factory UserStat.fromMap(Map<String, dynamic> m, String uid) {
    return UserStat(
      uid: uid,
      nama: (m['nama'] as String?)?.isNotEmpty == true
          ? m['nama'] as String
          : 'Pengguna',
      totalDijawab: (m['totalDijawab'] as num?)?.toInt() ?? 0,
      totalBenar: (m['totalBenar'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Ringkasan satu pemain pada satu soal.
class PlayerQuestionStat {
  final String uid;
  final String nama;
  final int? bestMs; // waktu benar tercepat, null jika belum pernah benar
  final int attempts;
  final int correct;

  const PlayerQuestionStat({
    required this.uid,
    required this.nama,
    required this.bestMs,
    required this.attempts,
    required this.correct,
  });

  /// Urutan: yang pernah benar (waktu tercepat dulu), lalu yang belum pernah benar.
  static List<PlayerQuestionStat> dariJawaban(List<AnswerRecord> data) {
    final per = <String, List<AnswerRecord>>{};
    for (final a in data) {
      per.putIfAbsent(a.uid, () => []).add(a);
    }
    final hasil = <PlayerQuestionStat>[];
    per.forEach((uid, list) {
      final benar = list.where((a) => a.benar).toList();
      int? terbaik;
      for (final a in benar) {
        if (terbaik == null || a.waktuMs < terbaik) terbaik = a.waktuMs;
      }
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      hasil.add(PlayerQuestionStat(
        uid: uid,
        nama: list.first.namaPemain,
        bestMs: terbaik,
        attempts: list.length,
        correct: benar.length,
      ));
    });
    hasil.sort((a, b) {
      if (a.bestMs != null && b.bestMs != null) {
        return a.bestMs!.compareTo(b.bestMs!);
      }
      if (a.bestMs != null) return -1;
      if (b.bestMs != null) return 1;
      return b.attempts.compareTo(a.attempts);
    });
    return hasil;
  }
}