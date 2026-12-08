import 'package:cloud_firestore/cloud_firestore.dart';

class ScoreRecord {
  final String id;
  final String uid;
  final String namaPemain;
  final String categoryId;
  final int skor;
  final int jumlahBenar;
  final int totalSoal;
  final DateTime createdAt;

  const ScoreRecord({
    required this.id,
    required this.uid,
    required this.namaPemain,
    required this.categoryId,
    required this.skor,
    required this.jumlahBenar,
    required this.totalSoal,
    required this.createdAt,
  });

  factory ScoreRecord.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['createdAt'];
    return ScoreRecord(
      id: id,
      uid: map['uid'] ?? '',
      namaPemain: map['namaPemain'] ?? '',
      categoryId: map['categoryId'] ?? '',
      skor: map['skor'] ?? 0,
      jumlahBenar: map['jumlahBenar'] ?? 0,
      totalSoal: map['totalSoal'] ?? 0,
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'namaPemain': namaPemain,
        'categoryId': categoryId,
        'skor': skor,
        'jumlahBenar': jumlahBenar,
        'totalSoal': totalSoal,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}