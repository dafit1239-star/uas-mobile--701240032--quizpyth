import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/question.dart';
import '../services/firestore_service.dart';

class QuestionProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<Question>>? _sub;
  String? _categoryId;

  List<Question> items = [];
  bool isLoading = true;
  String? errorMessage;

  void listen(String categoryId) {
    _sub?.cancel();
    _categoryId = categoryId;
    items = [];
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    _sub = _service.questionsStream(categoryId).listen(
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

  void retry() {
    if (_categoryId != null) listen(_categoryId!);
  }

  Future<String?> add(Question q) => _run(() => _service.addQuestion(q));
  Future<String?> update(Question q) => _run(() => _service.updateQuestion(q));
  Future<String?> delete(String id) => _run(() => _service.deleteQuestion(id));
  Future<String?> addMany(List<Question> q) => _run(() => _service.addQuestions(q));
  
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