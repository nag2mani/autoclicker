import 'dart:io' show Platform;
import 'package:flutter/services.dart';
import '../models/click_target.dart';

class AccessibilityService {
  static const MethodChannel _channel = MethodChannel('autoclicker/accessibility');

  // Check if accessibility service is enabled
  Future<bool> isAccessibilityEnabled() async {
    try {
      final result = await _channel.invokeMethod<bool>('isAccessibilityEnabled');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Request accessibility permission
  Future<void> requestAccessibilityPermission() async {
    try {
      await _channel.invokeMethod('requestAccessibilityPermission');
    } catch (e) {
      // Handle error
    }
  }

  // Check if overlay permission is granted
  Future<bool> isOverlayPermissionGranted() async {
    try {
      final result = await _channel.invokeMethod<bool>('isOverlayPermissionGranted');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Request overlay permission
  Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (e) {
      // Handle error
    }
  }

  // Perform a tap at coordinates
  Future<bool> performTap(double x, double y, {int? durationMs}) async {
    // iOS doesn't support programmatic taps for security reasons
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'performTap',
        {
          'x': x,
          'y': y,
          'durationMs': durationMs,
        },
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Perform a swipe gesture
  Future<bool> performSwipe({
    required double startX,
    required double startY,
    required double endX,
    required double endY,
    int? durationMs,
  }) async {
    // iOS doesn't support programmatic swipes for security reasons
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'performSwipe',
        {
          'startX': startX,
          'startY': startY,
          'endX': endX,
          'endY': endY,
          'durationMs': durationMs,
        },
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Start foreground service for background execution
  Future<bool> startForegroundService() async {
    try {
      final result = await _channel.invokeMethod<bool>('startForegroundService');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Stop foreground service
  Future<bool> stopForegroundService() async {
    try {
      final result = await _channel.invokeMethod<bool>('stopForegroundService');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Show floating indicator
  Future<bool> showFloatingIndicator(String mode) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'showFloatingIndicator',
        {'mode': mode},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Hide floating indicator
  Future<bool> hideFloatingIndicator() async {
    try {
      final result = await _channel.invokeMethod<bool>('hideFloatingIndicator');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Update floating indicator
  Future<bool> updateFloatingIndicator(String mode) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'updateFloatingIndicator',
        {'mode': mode},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Show pointer overlay
  Future<bool> showPointerOverlay(int x, int y, String type) async {
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'showPointerOverlay',
        {'x': x, 'y': y, 'type': type},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Hide pointer overlay
  Future<bool> hidePointerOverlay() async {
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>('hidePointerOverlay');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Update pointer position
  Future<bool> updatePointerPosition(int x, int y) async {
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'updatePointerPosition',
        {'x': x, 'y': y},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Update pointer type
  Future<bool> updatePointerType(String type) async {
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'updatePointerType',
        {'type': type},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Show side control overlay
  Future<bool> showSideControlOverlay({int y = 200}) async {
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'showSideControlOverlay',
        {'y': y},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Hide side control overlay
  Future<bool> hideSideControlOverlay() async {
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>('hideSideControlOverlay');
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Update side control running state
  Future<bool> updateSideControlRunning(bool running) async {
    if (Platform.isIOS) {
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>(
        'updateSideControlRunning',
        {'running': running},
      );
      return result ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get current pointer position from overlay
  Future<Map<String, int>?> getPointerPosition() async {
    if (Platform.isIOS) {
      return null;
    }
    try {
      final result = await _channel.invokeMethod<Map<Object?, Object?>>('getPointerPosition');
      if (result != null) {
        return {
          'x': result['x'] as int,
          'y': result['y'] as int,
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Perform action from ClickTarget
  Future<bool> performAction(ClickTarget target) async {
    switch (target.type) {
      case ActionType.tap:
        return await performTap(
          target.x,
          target.y,
          durationMs: target.longPressDurationMs,
        );
      
      case ActionType.swipeUp:
        // Swipe up: swipe upward from the target position
        // Calculate swipe distance based on screen (use 60% of typical screen height)
        final swipeDistance = 600.0; // Fixed distance for reliable swiping
        return await performSwipe(
          startX: target.x,
          startY: target.y + (swipeDistance / 2), // Start below target
          endX: target.x,
          endY: target.y - (swipeDistance / 2), // End above target
          durationMs: target.swipeSpeed ?? 300,
        );
      
      case ActionType.swipeDown:
        // Swipe down: swipe downward from the target position
        final swipeDistance = 600.0; // Fixed distance for reliable swiping
        return await performSwipe(
          startX: target.x,
          startY: target.y - (swipeDistance / 2), // Start above target
          endX: target.x,
          endY: target.y + (swipeDistance / 2), // End below target
          durationMs: target.swipeSpeed ?? 300,
        );
      
      case ActionType.swipeLeft:
        return await performSwipe(
          startX: target.x + 200,
          startY: target.y,
          endX: target.x,
          endY: target.y,
          durationMs: target.swipeSpeed,
        );
      
      case ActionType.swipeRight:
        return await performSwipe(
          startX: target.x,
          startY: target.y,
          endX: target.x + 200,
          endY: target.y,
          durationMs: target.swipeSpeed,
        );
      
      case ActionType.swipeCustom:
        if (target.endX != null && target.endY != null) {
          return await performSwipe(
            startX: target.x,
            startY: target.y,
            endX: target.endX!,
            endY: target.endY!,
            durationMs: target.swipeSpeed,
          );
        }
        return false;
    }
  }
}
