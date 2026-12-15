import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint;

class SoundProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  bool muted = false;

  void toggleMute() {
    muted = !muted;
    if (muted) _player.stop();
    notifyListeners();
  }

  Future<void> _play(String file) async {
    if (muted) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/$file'));
    } catch (e) {
      debugPrint('Gagal memutar suara: $e');
    }
  }

  Future<void> correct() => _play('correct.wav');
  Future<void> wrong() => _play('wrong.wav');
  Future<void> timeout() => _play('timeout.wav');
  Future<void> finish() => _play('finish.wav');

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}