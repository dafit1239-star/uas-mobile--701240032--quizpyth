import 'package:flutter/foundation.dart' show ChangeNotifier;
import '../models/user_profile.dart';
import '../services/firestore_service.dart' show pesanFirestore;
import '../services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _service = ProfileService();
  final Map<String, UserProfile> _cache = {};
  final Set<String> _pending = {};
  bool isAdmin = false;

  UserProfile? of(String uid) => _cache[uid];

  /// Memuat profil sekali lalu menyimpannya di cache.
  Future<void> ensure(String uid) async {
    if (uid.isEmpty || _cache.containsKey(uid) || _pending.contains(uid)) {
      return;
    }
    _pending.add(uid);
    try {
      final p = await _service.fetch(uid);
      _cache[uid] = p ?? UserProfile(uid: uid, nama: 'Pengguna');
      notifyListeners();
    } catch (_) {
      // tidak di-cache supaya bisa dicoba lagi nanti
    } finally {
      _pending.remove(uid);
    }
  }

  /// Dipanggil setelah login: muat profil sendiri dan cek status admin.
  Future<void> loadSession(String uid, {required String nama}) async {
    isAdmin = false;
    _cache.remove(uid);
    notifyListeners();
    try {
      final p = await _service.fetch(uid);
      if (p == null) {
        // akun lama yang belum punya profil publik
        await _service.saveName(uid, nama);
        _cache[uid] = UserProfile(uid: uid, nama: nama);
      } else {
        _cache[uid] = p;
      }
    } catch (_) {}
    try {
      isAdmin = await _service.isAdmin(uid);
    } catch (_) {
      isAdmin = false;
    }
    notifyListeners();
  }

  Future<String?> setName(String uid, String nama) async {
    try {
      await _service.saveName(uid, nama).timeout(const Duration(seconds: 10));
      _cache[uid] = UserProfile(
          uid: uid, nama: nama, fotoBase64: _cache[uid]?.fotoBase64);
      notifyListeners();
      return null;
    } catch (e) {
      return pesanFirestore(e);
    }
  }

  /// [base64] null berarti hapus foto.
  Future<String?> setPhoto(String uid, String? base64) async {
    try {
      await _service.savePhoto(uid, base64).timeout(const Duration(seconds: 10));
      _cache[uid] = UserProfile(
          uid: uid, nama: _cache[uid]?.nama ?? 'Pengguna', fotoBase64: base64);
      notifyListeners();
      return null;
    } catch (e) {
      return pesanFirestore(e);
    }
  }

  Future<int?> countQuestions(String uid) async {
    try {
      return await _service.countQuestions(uid);
    } catch (_) {
      return null;
    }
  }
}