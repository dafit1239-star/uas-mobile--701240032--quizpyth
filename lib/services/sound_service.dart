import 'package:audioplayers/audioplayers.dart';

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();

  /// Disimpan di memori: kembali menyala saat aplikasi dibuka ulang.
  bool enabled = true;

  Future<void> _putar(String berkas) async {
    if (!enabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/$berkas'));
    } catch (_) {
      // suara hanya pemanis, kegagalan tidak boleh mengganggu kuis
    }
  }

  Future<void> benar() => _putar('benar.wav');
  Future<void> salah() => _putar('salah.wav');
}