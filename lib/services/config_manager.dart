import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/click_target.dart';
import '../models/single_target_config.dart';

class ConfigManager {
  final SharedPreferences _prefs;

  ConfigManager(this._prefs);

  // Onboarding
  Future<bool> isOnboardingCompleted() async {
    return _prefs.getBool('onboarding_completed') ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    await _prefs.setBool('onboarding_completed', value);
  }

  // Theme
  Future<ThemeMode> getThemeMode() async {
    final mode = _prefs.getString('theme_mode');
    if (mode == null) return ThemeMode.system;
    return ThemeMode.values.firstWhere(
      (e) => e.name == mode,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString('theme_mode', mode.name);
  }

  // Settings
  Future<bool> getClickSoundEnabled() async {
    return _prefs.getBool('click_sound_enabled') ?? true;
  }

  Future<void> setClickSoundEnabled(bool value) async {
    await _prefs.setBool('click_sound_enabled', value);
  }

  Future<bool> getVibrationEnabled() async {
    return _prefs.getBool('vibration_enabled') ?? true;
  }

  Future<void> setVibrationEnabled(bool value) async {
    await _prefs.setBool('vibration_enabled', value);
  }

  Future<int> getCountdownDelay() async {
    return _prefs.getInt('countdown_delay') ?? 3;
  }

  Future<void> setCountdownDelay(int seconds) async {
    await _prefs.setInt('countdown_delay', seconds);
  }

  Future<bool> getSpeedMode() async {
    return _prefs.getBool('speed_mode') ?? false;
  }

  Future<void> setSpeedMode(bool value) async {
    await _prefs.setBool('speed_mode', value);
  }

  // Single Target Config
  Future<SingleTargetConfig?> getSingleTargetConfig() async {
    final json = _prefs.getString('single_target_config');
    if (json == null) return null;
    return SingleTargetConfig.fromJson(jsonDecode(json));
  }

  Future<void> saveSingleTargetConfig(SingleTargetConfig config) async {
    await _prefs.setString('single_target_config', jsonEncode(config.toJson()));
  }

  // Multi Target Config
  Future<List<ClickTarget>> getMultiTargetSequence() async {
    final json = _prefs.getString('multi_target_sequence');
    if (json == null) return [];
    final List<dynamic> list = jsonDecode(json);
    return list.map((e) => ClickTarget.fromJson(e)).toList();
  }

  Future<void> saveMultiTargetSequence(List<ClickTarget> sequence) async {
    final json = jsonEncode(sequence.map((e) => e.toJson()).toList());
    await _prefs.setString('multi_target_sequence', json);
  }

  // Export/Import
  Future<String> exportConfig() async {
    final singleTarget = await getSingleTargetConfig();
    final config = {
      'single_target': singleTarget?.toJson(),
      'multi_target_sequence': (await getMultiTargetSequence())
          .map((e) => e.toJson())
          .toList(),
      'settings': {
        'click_sound': await getClickSoundEnabled(),
        'vibration': await getVibrationEnabled(),
        'countdown_delay': await getCountdownDelay(),
        'speed_mode': await getSpeedMode(),
      },
    };
    return jsonEncode(config);
  }

  Future<void> importConfig(String jsonString) async {
    final config = jsonDecode(jsonString) as Map<String, dynamic>;
    
    if (config['single_target'] != null) {
      await saveSingleTargetConfig(
        SingleTargetConfig.fromJson(config['single_target']),
      );
    }
    
    if (config['multi_target_sequence'] != null) {
      final sequence = (config['multi_target_sequence'] as List)
          .map((e) => ClickTarget.fromJson(e))
          .toList();
      await saveMultiTargetSequence(sequence);
    }
    
    if (config['settings'] != null) {
      final settings = config['settings'] as Map<String, dynamic>;
      await setClickSoundEnabled(settings['click_sound'] ?? true);
      await setVibrationEnabled(settings['vibration'] ?? true);
      await setCountdownDelay(settings['countdown_delay'] ?? 3);
      await setSpeedMode(settings['speed_mode'] ?? false);
    }
  }
}
