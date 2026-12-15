import 'dart:async';
import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../models/answer_record.dart';
import '../services/firestore_service.dart';

class RankingProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<UserStat>>? _gSub;
  StreamSubscription<List<AnswerRecord>>? _qSub;
  String? _questionId;

  // ----- leaderboard umum -----
  List<UserStat> global = [];
  bool globalLoading = true;
  String? globalError;

  void listenGlobal() {
    _gSub?.cancel();
    globalLoading = true;
    globalError = null;
    notifyListeners();
    _gSub = _service.topPlayersStream().listen(
      (data) {
        global = data;
        globalLoading = false;
        globalError = null;
        notifyListeners();
      },
      onError: (e) {
        globalError = pesanFirestore(e);
        globalLoading = false;
        notifyListeners();
      },
    );
  }

  // ----- peringkat per soal -----
  List<AnswerRecord> _answers = [];
  bool questionLoading = true;
  String? questionError;

  List<PlayerQuestionStat> get questionRanking =>
      PlayerQuestionStat.dariJawaban(_answers);
  int get totalPercobaan => _answers.length;
  int get totalBenar => _answers.where((a) => a.benar).length;

  void listenQuestion(String questionId) {
    _qSub?.cancel();
    _questionId = questionId;
    _answers = [];
    questionLoading = true;
    questionError = null;
    notifyListeners();
    _qSub = _service.answersStream(questionId).listen(
      (data) {
        _answers = data;
        questionLoading = false;
        questionError = null;
        notifyListeners();
      },
      onError: (e) {
        questionError = pesanFirestore(e);
        questionLoading = false;
        notifyListeners();
      },
    );
  }

  void retryQuestion() {
    if (_questionId != null) listenQuestion(_questionId!);
  }

  /// Mengembalikan null jika sukses, atau pesan error.
  Future<String?> simpanJawaban({
    required String uid,
    required String nama,
    required String categoryId,
    required List<AnswerResult> hasil,
  }) async {
    try {
      await _service
          .saveAnswers(
              uid: uid, nama: nama, categoryId: categoryId, results: hasil)
          .timeout(const Duration(seconds: 10));
      return null;
    } on TimeoutException {
      return 'Koneksi lambat. Statistik jawaban mungkin belum tersimpan.';
    } catch (e) {
      return pesanFirestore(e);
    }
  }

  @override
  void dispose() {
    _gSub?.cancel();
    _qSub?.cancel();
    super.dispose();
  }
}