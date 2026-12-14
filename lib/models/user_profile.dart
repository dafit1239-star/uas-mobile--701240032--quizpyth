import 'dart:convert';
import 'dart:typed_data';

class UserProfile {
  final String uid;
  final String nama;
  final String? fotoBase64;
  final Uint8List? foto; // didekode sekali saat objek dibuat

  UserProfile({required this.uid, required this.nama, this.fotoBase64})
      : foto = _decode(fotoBase64);

  static Uint8List? _decode(String? b) {
    if (b == null || b.isEmpty) return null;
    try {
      return base64Decode(b);
    } catch (_) {
      return null;
    }
  }

  factory UserProfile.fromMap(Map<String, dynamic> map, String uid) {
    final nama = (map['nama'] as String?) ?? '';
    return UserProfile(
      uid: uid,
      nama: nama.isEmpty ? 'Pengguna' : nama,
      fotoBase64: map['fotoBase64'] as String?,
    );
  }
}