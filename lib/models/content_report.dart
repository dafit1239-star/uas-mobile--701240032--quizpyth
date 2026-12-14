import 'package:cloud_firestore/cloud_firestore.dart';

class ContentReport {
  final String id;
  final String questionId;
  final String categoryId;
  final String categoryName;
  final String pertanyaan; // cuplikan soal saat dilaporkan
  final String uploaderUid;
  final String reportedBy;
  final String reporterName;
  final String alasan;
  final String detail;
  final String status; // baru | selesai | ditolak
  final DateTime createdAt;

  const ContentReport({
    required this.id,
    required this.questionId,
    required this.categoryId,
    required this.categoryName,
    required this.pertanyaan,
    required this.uploaderUid,
    required this.reportedBy,
    required this.reporterName,
    required this.alasan,
    required this.detail,
    required this.status,
    required this.createdAt,
  });

  factory ContentReport.fromMap(Map<String, dynamic> m, String id) {
    final ts = m['createdAt'];
    return ContentReport(
      id: id,
      questionId: m['questionId'] ?? '',
      categoryId: m['categoryId'] ?? '',
      categoryName: m['categoryName'] ?? '',
      pertanyaan: m['pertanyaan'] ?? '',
      uploaderUid: m['uploaderUid'] ?? '',
      reportedBy: m['reportedBy'] ?? '',
      reporterName: m['reporterName'] ?? '',
      alasan: m['alasan'] ?? '',
      detail: m['detail'] ?? '',
      status: m['status'] ?? 'baru',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'questionId': questionId,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'pertanyaan': pertanyaan,
        'uploaderUid': uploaderUid,
        'reportedBy': reportedBy,
        'reporterName': reporterName,
        'alasan': alasan,
        'detail': detail,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}