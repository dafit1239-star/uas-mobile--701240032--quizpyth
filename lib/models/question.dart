import 'package:cloud_firestore/cloud_firestore.dart';

class Question {
  final String id;
  final String categoryId;
  final String pertanyaan;
  final String? gambarBase64;
  final List<String> opsi;
  final int indexJawaban;
  final String pembahasan;
  final String createdBy;
  final DateTime createdAt;

  const Question({
    required this.id,
    required this.categoryId,
    required this.pertanyaan,
    this.gambarBase64,
    required this.opsi,
    required this.indexJawaban,
    required this.pembahasan,
    required this.createdBy,
    required this.createdAt,
  });

  factory Question.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['createdAt'];
    return Question(
      id: id,
      categoryId: map['categoryId'] ?? '',
      pertanyaan: map['pertanyaan'] ?? '',
      gambarBase64: map['gambarBase64'] as String?,
      opsi: List<String>.from(map['opsi'] ?? []),
      indexJawaban: map['indexJawaban'] ?? 0,
      pembahasan: map['pembahasan'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'categoryId': categoryId,
        'pertanyaan': pertanyaan,
        'gambarBase64': gambarBase64,
        'opsi': opsi,
        'indexJawaban': indexJawaban,
        'pembahasan': pembahasan,
        'createdBy': createdBy,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}