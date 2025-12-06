import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/config_manager.dart';

class AppStateProvider extends ChangeNotifier {
  final ConfigManager _configManager;
  ThemeMode _themeMode = ThemeMode.system;
  bool _clickSoundEnabled = true;
  bool _vibrationEnabled = true;
  int _countdownDelay = 3;
  bool _speedMode = false;

  AppStateProvider(this._configManager) {
    _loadSettings();
  }

  ThemeMode get themeMode => _themeMode;
  bool get clickSoundEnabled => _clickSoundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  int get countdownDelay => _countdownDelay;
  bool get speedMode => _speedMode;

  Future<void> _loadSettings() async {
    _themeMode = await _configManager.getThemeMode();
    _clickSoundEnabled = await _configManager.getClickSoundEnabled();
    _vibrationEnabled = await _configManager.getVibrationEnabled();
    _countdownDelay = await _configManager.getCountdownDelay();
    _speedMode = await _configManager.getSpeedMode();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _configManager.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setClickSoundEnabled(bool value) async {
    _clickSoundEnabled = value;
    await _configManager.setClickSoundEnabled(value);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    _vibrationEnabled = value;
    await _configManager.setVibrationEnabled(value);
    if (value) {
      HapticFeedback.lightImpact();
    }
    notifyListeners();
  }

  Future<void> setCountdownDelay(int seconds) async {
    _countdownDelay = seconds;
    await _configManager.setCountdownDelay(seconds);
    notifyListeners();
  }

  Future<void> setSpeedMode(bool value) async {
    _speedMode = value;
    await _configManager.setSpeedMode(value);
    notifyListeners();
  }

  void playClickSound() {
    if (_clickSoundEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void playVibration() {
    if (_vibrationEnabled) {
      HapticFeedback.mediumImpact();
    }
  }
}
