import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/score_record.dart';
import '../services/firestore_service.dart';

class ScoreProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<ScoreRecord>>? _sub;
  String? _categoryId;

  List<ScoreRecord> all = [];
  bool isLoading = true;
  String? errorMessage;

  void listen(String categoryId) {
    _sub?.cancel();
    _categoryId = categoryId;
    all = [];
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    _sub = _service.scoresStream(categoryId).listen(
      (data) {
        all = data;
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

  void retry() {
    if (_categoryId != null) listen(_categoryId!);
  }

  /// Skor terbaik tiap pemain, urut dari tertinggi.
  List<ScoreRecord> get leaderboard {
    final best = <String, ScoreRecord>{};
    for (final s in all) {
      final cur = best[s.uid];
      if (cur == null || s.skor > cur.skor) best[s.uid] = s;
    }
    final list = best.values.toList();
    list.sort((a, b) {
      final c = b.skor.compareTo(a.skor);
      return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
    });
    return list;
  }

  List<ScoreRecord> historyOf(String uid) {
    final list = all.where((s) => s.uid == uid).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// Mengembalikan null jika sukses, atau pesan error.
  Future<String?> add(ScoreRecord s) async {
    try {
      await _service.addScore(s).timeout(const Duration(seconds: 10));
      return null;
    } on TimeoutException {
      return 'Koneksi lambat. Skor mungkin belum tersimpan.';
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