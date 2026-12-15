import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/sound_service.dart';

class SettingsProvider extends ChangeNotifier {
  bool soundOn = true;

  SettingsProvider() {
    _muat();
  }

  Future<void> _muat() async {
    try {
      final p = await SharedPreferences.getInstance();
      soundOn = p.getBool('soundOn') ?? true;
      SoundService.instance.enabled = soundOn;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleSound() async {
    soundOn = !soundOn;
    SoundService.instance.enabled = soundOn;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool('soundOn', soundOn);
    } catch (_) {}
  }
}