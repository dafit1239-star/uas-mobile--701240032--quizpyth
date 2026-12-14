import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_pyth/models/user_profile.dart';

void main() {
  group('UserProfile', () {
    test('foto base64 valid didekode', () {
      final p = UserProfile(
        uid: 'u1',
        nama: 'Budi',
        fotoBase64: base64Encode([1, 2, 3]),
      );
      expect(p.foto, isNotNull);
      expect(p.foto!.length, 3);
    });

    test('base64 rusak menghasilkan foto null tanpa error', () {
      final p = UserProfile(uid: 'u1', nama: 'Budi', fotoBase64: '%%%');
      expect(p.foto, isNull);
    });

    test('nama kosong diganti Pengguna', () {
      final p = UserProfile.fromMap({'nama': ''}, 'u1');
      expect(p.nama, 'Pengguna');
    });
  });
}