import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/single_target_config.dart';
import '../models/click_target.dart';
import '../services/accessibility_service.dart';

enum SingleTargetMode {
  tap,
  swipeUp,
  swipeDown,
}

class SingleTargetProvider extends ChangeNotifier {
  final AccessibilityService _accessibilityService = AccessibilityService();
  static const EventChannel _interruptChannel = EventChannel('autoclicker/interrupt');
  StreamSubscription<dynamic>? _interruptSubscription;
  
  bool _isEnabled = false;
  bool _isRunning = false;
  SingleTargetMode _mode = SingleTargetMode.tap;
  SingleTargetConfig? _config;
  ClickTarget? _swipeTarget;
  int _elapsedSeconds = 0;
  int? _totalDurationSeconds;

  bool get isEnabled => _isEnabled;
  bool get isRunning => _isRunning;
  SingleTargetMode get mode => _mode;
  SingleTargetConfig? get config => _config;
  ClickTarget? get swipeTarget => _swipeTarget;
  int get elapsedSeconds => _elapsedSeconds;
  int? get totalDurationSeconds => _totalDurationSeconds;

  Future<void> enable(SingleTargetMode mode) async {
    // This method is called after permissions are verified
    // The actual permission checking should be done in the UI layer
    _mode = mode;
    _isEnabled = true;
    notifyListeners();
  }

  void disable() {
    stop();
    _isEnabled = false;
    _mode = SingleTargetMode.tap;
    _config = null;
    _swipeTarget = null;
    notifyListeners();
  }

  void setConfig(SingleTargetConfig config) {
    _config = config;
    _totalDurationSeconds = config.durationMs != null
        ? (config.durationMs! / 1000).round()
        : null;
    notifyListeners();
  }

  void setSwipeTarget(ClickTarget target) {
    _swipeTarget = target;
    // Duration will be handled separately if needed
    notifyListeners();
  }
  
  void setSwipeDuration(int? durationSeconds) {
    _totalDurationSeconds = durationSeconds;
    notifyListeners();
  }

  Future<void> start() async {
    if (_isRunning) return;
    
    if (_mode == SingleTargetMode.tap && _config == null) return;
    if ((_mode == SingleTargetMode.swipeUp || _mode == SingleTargetMode.swipeDown) && _swipeTarget == null) return;
    
    _isRunning = true;
    _elapsedSeconds = 0;
    notifyListeners();
    
    // Start listening for interruptions
    _startInterruptListener();
    
    // Start foreground service to keep running in background
    await _accessibilityService.startForegroundService();
    
    // Show floating indicator
    String modeText = _mode == SingleTargetMode.tap 
        ? "Clicking" 
        : _mode == SingleTargetMode.swipeUp 
            ? "Swipe Up" 
            : "Swipe Down";
    await _accessibilityService.showFloatingIndicator(modeText);
    
    // Start clicking/swiping in background
    if (_mode == SingleTargetMode.tap) {
      _runClickSequence();
    } else {
      _runSwipeSequence();
    }
  }
  
  void _startInterruptListener() {
    _interruptSubscription?.cancel();
    _interruptSubscription = _interruptChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (_isRunning) {
          final reason = event is Map ? event['reason']?.toString() ?? 'unknown' : 'unknown';
          print('Interruption detected: $reason - Stopping auto-clicker');
          
          // Stop the sequence
          stop();
          
          // Notify listeners so UI can show a message
          notifyListeners();
        }
      },
      onError: (error) {
        print('Error listening for interruptions: $error');
      },
    );
  }

  void stop() {
    _isRunning = false;
    _elapsedSeconds = 0;
    notifyListeners();
    
    // Stop listening for interruptions
    _interruptSubscription?.cancel();
    _interruptSubscription = null;
    
    // Hide floating indicator
    _accessibilityService.hideFloatingIndicator();
    
    // Stop foreground service
    _accessibilityService.stopForegroundService();
    
    // Update side control overlay running state
    _accessibilityService.updateSideControlRunning(false);
  }
  
  @override
  void dispose() {
    _interruptSubscription?.cancel();
    super.dispose();
  }

  Future<void> _runClickSequence() async {
    if (_config == null) return;
    
    final startTime = DateTime.now();
    int clickCount = 0;
    
    while (_isRunning) {
      // Check duration limit
      if (_config!.durationMs != null && !_config!.runIndefinitely) {
        final elapsed = DateTime.now().difference(startTime).inMilliseconds;
        if (elapsed >= _config!.durationMs!) {
          stop();
          break;
        }
        _elapsedSeconds = (elapsed / 1000).round();
        notifyListeners();
      }
      
      // Check repeat count limit (if set)
      if (_config!.repeatCount != null && _config!.repeatCount! > 0) {
        if (clickCount >= _config!.repeatCount!) {
          stop();
          break;
        }
      }
      
      clickCount++;
      
      // Perform tap
      final tapResult = await _accessibilityService.performTap(_config!.x, _config!.y);
      if (!tapResult) {
        // If tap failed, log but continue
        print("Tap failed at (${_config!.x}, ${_config!.y})");
      }
      
      // Wait for interval
      await Future.delayed(Duration(milliseconds: _config!.intervalMs));
    }
  }

  Future<void> _runSwipeSequence() async {
    if (_swipeTarget == null) return;
    
    final startTime = DateTime.now();
    int swipeCount = 0;
    final totalSwipes = _swipeTarget!.repeatCount;
    final hasRepeatLimit = totalSwipes != null && totalSwipes > 0;
    
    while (_isRunning) {
      // Check repeat count limit
      if (hasRepeatLimit && swipeCount >= totalSwipes!) {
        stop();
        break;
      }
      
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
      
      swipeCount++;
      
      // Perform swipe
      final swipeResult = await _accessibilityService.performAction(_swipeTarget!);
      if (!swipeResult) {
        // If swipe failed, log but continue
        print("Swipe failed at (${_swipeTarget!.x}, ${_swipeTarget!.y})");
      }
      
      // Wait for delay after swipe
      await Future.delayed(Duration(milliseconds: _swipeTarget!.delayAfterMs));
    }
  }
}
