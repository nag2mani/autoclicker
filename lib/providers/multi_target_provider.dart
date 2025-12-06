import 'package:flutter/material.dart';
import '../models/click_target.dart';
import '../services/accessibility_service.dart';

class MultiTargetProvider extends ChangeNotifier {
  final AccessibilityService _accessibilityService = AccessibilityService();
  
  bool _isEnabled = false;
  bool _isRunning = false;
  final List<ClickTarget> _targets = [];
  int? _totalDurationSeconds;
  int _elapsedSeconds = 0;
  int _currentStepIndex = 0;

  bool get isEnabled => _isEnabled;
  bool get isRunning => _isRunning;
  List<ClickTarget> get targets => List.unmodifiable(_targets);
  int? get totalDurationSeconds => _totalDurationSeconds;
  int get elapsedSeconds => _elapsedSeconds;
  int get currentStepIndex => _currentStepIndex;

  Future<void> enable() async {
    // This method is called after permissions are verified
    // The actual permission checking should be done in the UI layer
    _isEnabled = true;
    notifyListeners();
  }

  void disable() {
    stop();
    _isEnabled = false;
    _targets.clear();
    notifyListeners();
  }

  void addTarget(ClickTarget target) {
    _targets.add(target);
    notifyListeners();
  }

  void removeTarget(int index) {
    if (index >= 0 && index < _targets.length) {
      _targets.removeAt(index);
      notifyListeners();
  }
  }

  void removeLastTarget() {
    if (_targets.isNotEmpty) {
      _targets.removeLast();
      notifyListeners();
    }
  }

  void updateTarget(int index, ClickTarget target) {
    if (index >= 0 && index < _targets.length) {
      _targets[index] = target;
      notifyListeners();
    }
  }

  void clearAll() {
    _targets.clear();
    notifyListeners();
  }

  void setTotalDuration(int? seconds) {
    _totalDurationSeconds = seconds;
    notifyListeners();
  }

  Future<void> start() async {
    if (_targets.isEmpty || _isRunning) return;
    
    _isRunning = true;
    _elapsedSeconds = 0;
    _currentStepIndex = 0;
    notifyListeners();
    
    // Start sequence in background
    _runSequence();
  }

  void stop() {
    _isRunning = false;
    _elapsedSeconds = 0;
    _currentStepIndex = 0;
    notifyListeners();
  }

  Future<void> _runSequence() async {
    if (_targets.isEmpty) return;
    
    final startTime = DateTime.now();
    
    while (_isRunning) {
      // Check duration limit
      if (_totalDurationSeconds != null) {
        final elapsed = DateTime.now().difference(startTime).inSeconds;
        if (elapsed >= _totalDurationSeconds!) {
          stop();
          break;
        }
        _elapsedSeconds = elapsed;
        notifyListeners();
      }
      
      // Execute each target in sequence
      for (int i = 0; i < _targets.length && _isRunning; i++) {
        _currentStepIndex = i;
        notifyListeners();
        
        final target = _targets[i];
        
        // Repeat the action
        for (int repeat = 0; repeat < target.repeatCount && _isRunning; repeat++) {
          await _accessibilityService.performAction(target);
          await Future.delayed(Duration(milliseconds: target.delayAfterMs));
        }
      }
    }
  }
}
