import 'dart:async';
import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../models/category.dart';
import '../services/firestore_service.dart';

class CategoryProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();
  StreamSubscription<List<Category>>? _sub;

  List<Category> items = [];
  bool isLoading = true;
  String? errorMessage;

  void listen() {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    _subscribe();
  }

  /// Dipakai pull-to-refresh: tanpa menampilkan layar loading.
  Future<void> refresh() {
    final selesai = Completer<void>();
    _subscribe(selesai);
    return selesai.future.timeout(const Duration(seconds: 8), onTimeout: () {});
  }

  void _subscribe([Completer<void>? selesai]) {
    _sub?.cancel();
    _sub = _service.categoriesStream().listen(
      (data) {
        items = data;
        isLoading = false;
        errorMessage = null;
        notifyListeners();
        if (selesai != null && !selesai.isCompleted) selesai.complete();
      },
      onError: (e) {
        errorMessage = pesanFirestore(e);
        isLoading = false;
        notifyListeners();
        if (selesai != null && !selesai.isCompleted) selesai.complete();
      },
    );
  }

  /// Mengembalikan null jika sukses, atau pesan error.
  Future<String?> add(Category c) => _run(() => _service.addCategory(c));
  Future<String?> update(Category c) => _run(() => _service.updateCategory(c));
  Future<String?> delete(String id) => _run(() => _service.deleteCategory(id));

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