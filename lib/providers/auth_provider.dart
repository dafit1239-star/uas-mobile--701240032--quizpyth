import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service = AuthService();
  StreamSubscription<User?>? _sub;

  User? user;
  bool initialized = false;
  bool isLoading = false;
  String? errorMessage;

  AuthProvider() {
    _sub = _service.authChanges.listen((u) {
      user = u;
      initialized = true;
      notifyListeners();
    });
  }

  String get displayName => user?.displayName ?? user?.email ?? 'Pemain';

  Future<bool> login(String email, String password) {
    return _run(() => _service.login(email, password));
  }

  Future<bool> register(String nama, String email, String password) {
    return _run(() => _service.register(
          nama: nama,
          email: email,
          password: password,
        ));
  }

  Future<void> logout() => _service.logout();

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
      isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      errorMessage = _pesan(e.code);
    } catch (_) {
      errorMessage = 'Terjadi kesalahan. Coba lagi.';
    }
    isLoading = false;
    notifyListeners();
    return false;
  }

  /// Mengembalikan null jika sukses, atau pesan error.
  Future<String?> updateName(String nama) async {
    try {
      final u = FirebaseAuth.instance.currentUser;
      if (u == null) return 'Anda belum masuk.';
      await u.updateDisplayName(nama);
      await u.reload();
      user = FirebaseAuth.instance.currentUser;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Gagal memperbarui nama.';
    }
  }
  String _pesan(String code) {
    switch (code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Email atau kata sandi salah.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar.';
      case 'weak-password':
        return 'Kata sandi terlalu lemah (minimal 6 karakter).';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return 'Gagal masuk ($code).';
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}