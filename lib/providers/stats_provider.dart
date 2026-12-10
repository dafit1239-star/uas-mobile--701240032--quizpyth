import 'dart:async';
import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../services/firestore_service.dart';

class StatsProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  StreamSubscription<Map<String, int>>? _qSub;
  StreamSubscription<Map<String, int>>? _sSub;
  Map<String, int> _counts = {};
  Map<String, int> _best = {};

  int countOf(String categoryId) => _counts[categoryId] ?? 0;
  int? bestOf(String categoryId) => _best[categoryId];

  void listen(String uid) {
    _qSub?.cancel();
    _sSub?.cancel();
    _counts = {};
    _best = {};
    _qSub = _service.questionCountsStream().listen(
      (m) {
        _counts = m;
        notifyListeners();
      },
      onError: (_) {},
    );
    _sSub = _service.bestScoresStream(uid).listen(
      (m) {
        _best = m;
        notifyListeners();
      },
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    _qSub?.cancel();
    _sSub?.cancel();
    super.dispose();
  }
}