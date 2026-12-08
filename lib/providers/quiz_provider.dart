import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../models/category.dart';
import '../models/question.dart';

class QuizProvider extends ChangeNotifier {
  static const int minSoal = 3;

  Category? category;
  List<Question> _source = [];
  List<Question> questions = [];
  int currentIndex = 0;
  int? selected;
  bool answered = false;
  int correct = 0;

  Question get current => questions[currentIndex];
  int get total => questions.length;
  bool get isLast => currentIndex == questions.length - 1;
  int get score => total == 0 ? 0 : ((correct / total) * 100).round();

  void start(Category c, List<Question> source) {
    category = c;
    _source = List.of(source);
    restart();
  }

  void restart() {
    questions = List.of(_source)..shuffle();
    currentIndex = 0;
    selected = null;
    answered = false;
    correct = 0;
    notifyListeners();
  }

  void answer(int index) {
    if (answered) return;
    selected = index;
    answered = true;
    if (index == current.indexJawaban) correct++;
    notifyListeners();
  }

  void next() {
    if (isLast) return;
    currentIndex++;
    selected = null;
    answered = false;
    notifyListeners();
  }
}