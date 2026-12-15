import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer();

  /// Diatur dari SettingsProvider. false = bisu.
  bool enabled = true;

  Future<void> play(String file) async {
    if (!enabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource('sound/$file'));
    } catch (e) {
      debugPrint('Galat suara ($file): $e');
    }
  }

  Future<void> playBenar() => play('benar.wav');
  Future<void> playSalah() => play('salah.wav');
  Future<void> playTimeout() => play('timeout.wav');
  Future<void> playFinish() => play('finish.wav');
}