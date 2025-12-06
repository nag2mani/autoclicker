import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/single_target_provider.dart';
import '../providers/app_state_provider.dart';
import '../models/single_target_config.dart';
import '../services/accessibility_service.dart';
import '../widgets/pointer_settings_dialog.dart';
import '../widgets/single_target_settings_dialog.dart';
import '../widgets/countdown_dialog.dart';
import '../widgets/side_control_panel.dart';
import '../models/click_target.dart';

class SingleTargetScreen extends StatefulWidget {
  final int? preConfiguredInterval;
  final int? preConfiguredRepeatCount;

  const SingleTargetScreen({
    super.key,
    this.preConfiguredInterval,
    this.preConfiguredRepeatCount,
  });

  @override
  State<SingleTargetScreen> createState() => _SingleTargetScreenState();
}

class _SingleTargetScreenState extends State<SingleTargetScreen> with WidgetsBindingObserver {
  bool _pointerPlaced = false;
  double _pointerX = 0;
  double _pointerY = 0;
  double _swipeX = 0;
  double _swipeY = 0;
  bool _usingOverlay = false;
  static const EventChannel _controlChannel = EventChannel('autoclicker/control');
  StreamSubscription<dynamic>? _controlSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Listen for side control overlay actions
    _startControlListener();
    
    // Show pointer overlay immediately after screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showOverlays();
    });
  }
  
  void _startControlListener() {
    _controlSubscription?.cancel();
    _controlSubscription = _controlChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (mounted) {
          final provider = Provider.of<SingleTargetProvider>(context, listen: false);
          final action = event is Map ? event['action']?.toString() : null;
          
          if (action == 'toggle') {
            final value = event is Map ? event['value']?.toString() : null;
            if (value == 'start' && !provider.isRunning) {
              _startSequence(context, provider);
            } else if (value == 'stop' && provider.isRunning) {
              provider.stop();
            }
          } else if (action == 'settings') {
            _showSettingsDialog(context, provider);
          }
        }
      },
      onError: (error) {
        print('Error listening for control events: $error');
      },
    );
  }
  
  Future<void> _showOverlays() async {
    final provider = Provider.of<SingleTargetProvider>(context, listen: false);
    if (!provider.isEnabled) return;
    
    final accessibilityService = Provider.of<AccessibilityService>(context, listen: false);
    final screenSize = MediaQuery.of(context).size;
    
    // Show pointer at center of screen initially
    final centerX = (screenSize.width / 2).round();
    final centerY = (screenSize.height / 2).round();
    
    final pointerType = provider.mode == SingleTargetMode.tap
        ? "tap"
        : provider.mode == SingleTargetMode.swipeUp
            ? "swipeUp"
            : "swipeDown";
    
    await accessibilityService.showPointerOverlay(centerX, centerY, pointerType);
    await accessibilityService.showSideControlOverlay(y: 200);
    
    setState(() {
      _pointerX = centerX.toDouble() - 25;
      _pointerY = centerY.toDouble() - 25;
      _pointerPlaced = true;
      _usingOverlay = true;
    });
    
    // Update config with initial position
    await _updateConfig(provider);
  }

  @override
  void dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    
    // Cancel control listener
    _controlSubscription?.cancel();
    _controlSubscription = null;
    
    // Hide overlays when screen is disposed
    if (_usingOverlay) {
      final accessibilityService = Provider.of<AccessibilityService>(context, listen: false);
      await accessibilityService.hidePointerOverlay();
      await accessibilityService.hideSideControlOverlay();
    }
    
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Re-check permissions when app resumes (user might have granted them)
      final provider = Provider.of<SingleTargetProvider>(context, listen: false);
      if (!provider.isEnabled) {
        // Use tap mode as default when re-checking after app resume
        _checkAndEnable(provider, SingleTargetMode.tap);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SingleTargetProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              provider.mode == SingleTargetMode.tap
                  ? 'Clicker'
                  : provider.mode == SingleTargetMode.swipeUp
                      ? 'Swipe Up'
                      : 'Swipe Down',
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () async {
                // Hide overlays before going back
                if (_usingOverlay) {
                  final accessibilityService = Provider.of<AccessibilityService>(context, listen: false);
                  await accessibilityService.hidePointerOverlay();
                  await accessibilityService.hideSideControlOverlay();
                }
                provider.disable();
                Navigator.pop(context);
              },
            ),
          ),
          body: Stack(
            children: [
              // Tappable background to place pointer/arrow (only if not using overlay)
              if (!_usingOverlay)
                GestureDetector(
                  onTapDown: provider.isEnabled ? (details) {
                    final RenderBox box = context.findRenderObject() as RenderBox;
                    final localPosition = box.globalToLocal(details.globalPosition);
                    setState(() {
                      if (provider.mode == SingleTargetMode.tap) {
                        _pointerX = localPosition.dx - 25;
                        _pointerY = localPosition.dy - 25;
                      } else {
                        _swipeX = localPosition.dx - 25;
                        _swipeY = localPosition.dy - 25;
                      }
                      _pointerPlaced = true;
                  });
                  _updateConfig(provider).then((_) {});
                } : null,
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.grey[100],
                  child: provider.isEnabled && !_pointerPlaced && !_usingOverlay
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                provider.mode == SingleTargetMode.tap
                                    ? Icons.touch_app
                                    : provider.mode == SingleTargetMode.swipeUp
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                provider.mode == SingleTargetMode.tap
                                    ? 'Tap anywhere to place pointer'
                                    : provider.mode == SingleTargetMode.swipeUp
                                        ? 'Tap anywhere to place swipe up arrow'
                                        : 'Tap anywhere to place swipe down arrow',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                        )
                      : _usingOverlay
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    provider.mode == SingleTargetMode.tap
                                        ? Icons.touch_app
                                        : provider.mode == SingleTargetMode.swipeUp
                                            ? Icons.arrow_upward
                                            : Icons.arrow_downward,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Pointer is visible on screen.\nDrag it to adjust position.',
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : null,
                ),
              ),
              
              // Side control panel (only show if not using overlay)
              if (provider.isEnabled && !_usingOverlay)
                SideControlPanel(
                  mode: ControlMode.single,
                  isRunning: provider.isRunning,
                  onStart: () => _startSequence(context, provider),
                  onStop: () => provider.stop(),
                  onSettings: () => _showSettingsDialog(context, provider),
                ),
              
              // Floating pointer (only show if not using overlay)
              if (provider.isEnabled && _pointerPlaced && !_usingOverlay)
                Positioned(
                  left: provider.mode == SingleTargetMode.tap ? _pointerX : _swipeX,
                  top: provider.mode == SingleTargetMode.tap ? _pointerY : _swipeY,
                  child: GestureDetector(
                    onTap: () {
                      if (provider.mode == SingleTargetMode.tap) {
                        _showPointerSettings(context, provider);
                      }
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        if (provider.mode == SingleTargetMode.tap) {
                          _pointerX += details.delta.dx;
                          _pointerY += details.delta.dy;
                        } else {
                          _swipeX += details.delta.dx;
                          _swipeY += details.delta.dy;
                        }
                        // Keep within bounds
                        final size = MediaQuery.of(context).size;
                        if (provider.mode == SingleTargetMode.tap) {
                          _pointerX = _pointerX.clamp(0.0, size.width - 50);
                          _pointerY = _pointerY.clamp(0.0, size.height - 50);
                        } else {
                          _swipeX = _swipeX.clamp(0.0, size.width - 50);
                          _swipeY = _swipeY.clamp(0.0, size.height - 50);
                        }
                      });
                    },
                    onPanEnd: (details) async {
                      await _updateConfig(provider);
                    },
                    child: provider.mode == SingleTargetMode.tap
                        ? Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: provider.isRunning 
                                  ? Colors.green.withOpacity(0.3)
                                  : Colors.blue.withOpacity(0.3),
                              border: Border.all(
                                color: provider.isRunning ? Colors.green : Colors.blue,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (provider.isRunning ? Colors.green : Colors.blue).withOpacity(0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                Icons.my_location,
                                color: provider.isRunning ? Colors.green : Colors.blue,
                                size: 24,
                              ),
                            ),
                          )
                        : Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: provider.isRunning 
                                  ? Colors.green.withOpacity(0.3)
                                  : (provider.mode == SingleTargetMode.swipeUp 
                                      ? Colors.purple.withOpacity(0.3)
                                      : Colors.orange.withOpacity(0.3)),
                              border: Border.all(
                                color: provider.isRunning 
                                    ? Colors.green
                                    : (provider.mode == SingleTargetMode.swipeUp 
                                        ? Colors.purple
                                        : Colors.orange),
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (provider.isRunning 
                                      ? Colors.green
                                      : (provider.mode == SingleTargetMode.swipeUp 
                                          ? Colors.purple
                                          : Colors.orange)).withOpacity(0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                provider.mode == SingleTargetMode.swipeUp
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                color: provider.isRunning 
                                    ? Colors.green
                                    : (provider.mode == SingleTargetMode.swipeUp 
                                        ? Colors.purple
                                        : Colors.orange),
                                size: 28,
                              ),
                            ),
                          ),
                  ),
                ),
              
              // Center buttons - Three enable options
              if (!provider.isEnabled)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _enableMode(provider, SingleTargetMode.tap),
                          icon: const Icon(Icons.touch_app),
                          label: const Text('Enable Single Target Mode'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            minimumSize: const Size(double.infinity, 56),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _enableMode(provider, SingleTargetMode.swipeUp),
                          icon: const Icon(Icons.arrow_upward),
                          label: const Text('Enable Swipe Up'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            minimumSize: const Size(double.infinity, 56),
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _enableMode(provider, SingleTargetMode.swipeDown),
                          icon: const Icon(Icons.arrow_downward),
                          label: const Text('Enable Swipe Down'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            minimumSize: const Size(double.infinity, 56),
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              
              // Settings button after enabling mode (before placing pointer)
              if (provider.isEnabled && !_pointerPlaced)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: ElevatedButton.icon(
                          onPressed: () => _showSettingsDialog(context, provider),
                          icon: const Icon(Icons.settings),
                          label: const Text('Settings'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                            textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 56),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Info message when pointer/arrow is placed
              if (provider.isEnabled && _pointerPlaced && !provider.isRunning)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(32.0),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.blue.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'Use the side control panel to start. It will continue running in background.',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.blue[900],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Status overlay when running
              if (provider.isEnabled && provider.isRunning)
                Positioned(
                  top: 100,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.play_circle_filled, color: Colors.green, size: 32),
                            const SizedBox(height: 8),
                            Text(
                              provider.mode == SingleTargetMode.tap
                                  ? 'Auto Clicking Active'
                                  : provider.mode == SingleTargetMode.swipeUp
                                      ? 'Swipe Up Active'
                                      : 'Swipe Down Active',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (provider.totalDurationSeconds != null)
                              Text(
                                '${provider.elapsedSeconds}s / ${provider.totalDurationSeconds}s',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _enableMode(SingleTargetProvider provider, SingleTargetMode mode) async {
    await _checkAndEnable(provider, mode);
  }

  Future<void> _checkAndEnable(SingleTargetProvider provider, SingleTargetMode mode) async {
    final accessibilityService = Provider.of<AccessibilityService>(context, listen: false);
    
    final hasAccessibility = await accessibilityService.isAccessibilityEnabled();
    if (!hasAccessibility) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enable Accessibility permission in Settings, then return to the app'),
          duration: Duration(seconds: 4),
        ),
      );
      await accessibilityService.requestAccessibilityPermission();
      return;
    }
    
    final hasOverlay = await accessibilityService.isOverlayPermissionGranted();
    if (!hasOverlay) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enable Overlay permission in Settings, then return to the app'),
          duration: Duration(seconds: 4),
        ),
      );
      await accessibilityService.requestOverlayPermission();
      return;
    }
    
    // All permissions granted, enable the mode
    await provider.enable(mode);
    
    if (provider.isEnabled && mounted) {
      // Reset pointer placement when switching modes
      setState(() {
        _pointerPlaced = false;
        _pointerX = 0;
        _pointerY = 0;
        _swipeX = 0;
        _swipeY = 0;
      });
      
      String message = '';
      if (mode == SingleTargetMode.tap) {
        message = 'Single Target Mode enabled! Tap anywhere on screen to place pointer';
      } else if (mode == SingleTargetMode.swipeUp) {
        message = 'Swipe Up Mode enabled! Tap anywhere on screen to place arrow';
      } else {
        message = 'Swipe Down Mode enabled! Tap anywhere on screen to place arrow';
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _updateConfig(SingleTargetProvider provider) async {
    if (provider.mode == SingleTargetMode.tap) {
      // Use pre-configured values if available
      final intervalMs = widget.preConfiguredInterval ?? 1000;
      final repeatCount = widget.preConfiguredRepeatCount;
      
      // Get position from overlay if using overlay, otherwise use local state
      double x, y;
      if (_usingOverlay) {
        final accessibilityService = Provider.of<AccessibilityService>(context, listen: false);
        final position = await accessibilityService.getPointerPosition();
        if (position != null) {
          x = position['x']!.toDouble();
          y = position['y']!.toDouble();
        } else {
          x = _pointerX + 25;
          y = _pointerY + 25;
        }
      } else {
        x = _pointerX + 25;
        y = _pointerY + 25;
      }
      
      if (provider.config != null) {
        provider.setConfig(
          provider.config!.copyWith(
            x: x,
            y: y,
            intervalMs: intervalMs,
            repeatCount: repeatCount,
          ),
        );
      } else {
        provider.setConfig(
          SingleTargetConfig(
            x: x,
            y: y,
            intervalMs: intervalMs,
            repeatCount: repeatCount,
          ),
        );
      }
    } else {
      // For swipe modes, create a ClickTarget with proper swipe coordinates
      final actionType = provider.mode == SingleTargetMode.swipeUp
          ? ActionType.swipeUp
          : ActionType.swipeDown;
      
      final screenSize = MediaQuery.of(context).size;
      // Use center of screen for swipe - this ensures the swipe works regardless of where arrow is placed
      final centerX = screenSize.width / 2;
      final centerY = screenSize.height / 2;
      
      // Use pre-configured values if available
      final delayAfterMs = widget.preConfiguredInterval ?? 2000;
      final repeatCount = widget.preConfiguredRepeatCount ?? 1;
      
      final swipeTarget = ClickTarget(
        type: actionType,
        x: centerX,
        y: centerY,
        delayAfterMs: delayAfterMs,
        swipeSpeed: 300, // 300ms for swipe duration
        repeatCount: repeatCount,
      );
      
      provider.setSwipeTarget(swipeTarget);
      
      // Calculate duration based on repeat count and interval
      // This provides a safety limit, but repeat count will stop it first
      if (repeatCount > 0) {
        final totalDurationMs = repeatCount * delayAfterMs;
        provider.setSwipeDuration((totalDurationMs / 1000).round());
      } else {
        // If no repeat count, don't set duration (run indefinitely until stopped)
        provider.setSwipeDuration(null);
      }
    }
  }

  Future<void> _showSettingsDialog(
    BuildContext context,
    SingleTargetProvider provider,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => SingleTargetSettingsDialog(provider: provider),
    );
  }

  Future<void> _showPointerSettings(
    BuildContext context,
    SingleTargetProvider provider,
  ) async {
    final config = provider.config ?? SingleTargetConfig(
      x: _pointerX + 25,
      y: _pointerY + 25,
      intervalMs: 1000,
    );
    
    final result = await showDialog<SingleTargetConfig>(
      context: context,
      builder: (_) => PointerSettingsDialog(config: config),
    );
    
    if (result != null) {
      provider.setConfig(result);
      await _updateConfig(provider);
    }
  }

  Future<void> _startSequence(
    BuildContext context,
    SingleTargetProvider provider,
  ) async {
    if (provider.mode == SingleTargetMode.tap && provider.config == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please place pointer first')),
      );
      return;
    }
    
    if ((provider.mode == SingleTargetMode.swipeUp || provider.mode == SingleTargetMode.swipeDown) 
        && provider.swipeTarget == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please place arrow first')),
      );
      return;
    }
    
    final appState = Provider.of<AppStateProvider>(context, listen: false);
    final countdown = appState.countdownDelay;
    
    if (countdown > 0) {
      final proceed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => CountdownDialog(seconds: countdown),
      );
      
      if (proceed != true) return;
    }
    
    await provider.start();
    
    // Update side control overlay running state
    if (_usingOverlay) {
      final accessibilityService = Provider.of<AccessibilityService>(context, listen: false);
      await accessibilityService.updateSideControlRunning(true);
    }
    
    if (mounted) {
      String modeText = provider.mode == SingleTargetMode.tap 
          ? "Clicking" 
          : provider.mode == SingleTargetMode.swipeUp 
              ? "Swipe Up" 
              : "Swipe Down";
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$modeText started! You can now switch to other apps. The pointer and controls will remain visible.'),
          duration: const Duration(seconds: 4),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
