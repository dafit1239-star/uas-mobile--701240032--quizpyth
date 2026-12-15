import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../models/answer_record.dart';
import '../models/category.dart';
import '../models/question.dart';

class QuizProvider extends ChangeNotifier {
  static const int minSoal = 3;

  Category? category;
  List<Question> _source = [];
  int? _limit;
  List<Question> questions = [];
  int currentIndex = 0;
  int? selected;
  bool answered = false;
  bool timedOut = false;
  int correct = 0;
  int streak = 0;
  int bestStreak = 0;
  int timeouts = 0;
  List<AnswerResult> results = [];

  Question get current => questions[currentIndex];
  int get total => questions.length;
  bool get isLast => currentIndex == questions.length - 1;
  int get score => total == 0 ? 0 : ((correct / total) * 100).round();

  /// [jumlah] = banyak soal acak yang dimainkan. Null berarti semua soal.
  void start(Category c, List<Question> source, {int? jumlah}) {
    category = c;
    _source = List.of(source);
    _limit = jumlah;
    restart();
  }

  void restart() {
    final acak = List.of(_source)..shuffle();
    final batas = _limit;
    questions = (batas != null && batas < acak.length)
        ? acak.sublist(0, batas)
        : acak;
    currentIndex = 0;
    selected = null;
    answered = false;
    timedOut = false;
    correct = 0;
    streak = 0;
    bestStreak = 0;
    timeouts = 0;
    results = [];
    notifyListeners();
  }

  void answer(int index, {int waktuMs = 0}) {
    if (answered) return;
    selected = index;
    answered = true;
    timedOut = false;
    final benar = index == current.indexJawaban;
    results.add(AnswerResult(
      questionId: current.id,
      benar: benar,
      waktuMs: waktuMs,
    ));
    if (benar) {
      correct++;
      streak++;
      if (streak > bestStreak) bestStreak = streak;
    } else {
      streak = 0;
    }
    notifyListeners();
  }

  /// Waktu habis: dihitung salah dan memutus rentetan benar.
  void timeUp({int waktuMs = 0}) {
    if (answered) return;
    selected = null;
    answered = true;
    timedOut = true;
    timeouts++;
    streak = 0;
    results.add(AnswerResult(
      questionId: current.id,
      benar: false,
      waktuMs: waktuMs,
    ));
    notifyListeners();
  }

  void next() {
    if (isLast) return;
    currentIndex++;
    selected = null;
    answered = false;
    timedOut = false;
    notifyListeners();
  }
}