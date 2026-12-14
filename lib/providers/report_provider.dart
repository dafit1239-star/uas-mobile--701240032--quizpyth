import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../models/content_report.dart';
import '../models/question.dart';
import '../services/firestore_service.dart' show pesanFirestore;
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  final ReportService _service = ReportService();
  StreamSubscription<List<ContentReport>>? _sub;

  List<ContentReport> items = [];
  bool isLoading = true;
  String? errorMessage;

  int get baru => items.where((r) => r.status == 'baru').length;

  /// Hanya dipanggil untuk admin.
  void listen() {
    _sub?.cancel();
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    _sub = _service.reportsStream().listen(
      (data) {
        items = data;
        isLoading = false;
        errorMessage = null;
        notifyListeners();
      },
      onError: (e) {
        errorMessage = pesanFirestore(e);
        isLoading = false;
        notifyListeners();
      },
    );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    items = [];
    notifyListeners();
  }

  Future<String?> kirim(ContentReport r) async {
    try {
      await _service.submit(r).timeout(const Duration(seconds: 10));
      return null;
    } on TimeoutException {
      return 'Koneksi lambat. Laporan mungkin belum terkirim.';
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'Anda sudah pernah melaporkan soal ini.';
      }
      return pesanFirestore(e);
    } catch (e) {
      return pesanFirestore(e);
    }
  }

  Future<String?> tolak(ContentReport r) =>
      _run(() => _service.setStatus(r.id, 'ditolak'));

  Future<String?> hapusSoal(ContentReport r) =>
      _run(() => _service.deleteQuestionAndResolve(r.questionId));

  Future<Question?> ambilSoal(String id) async {
    try {
      return await _service.getQuestion(id);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (e) {
      return pesanFirestore(e);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}