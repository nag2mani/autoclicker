import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/multi_target_provider.dart';
import '../providers/app_state_provider.dart';
import '../services/accessibility_service.dart';
import '../models/click_target.dart';
import '../widgets/floating_pointer.dart';
import '../widgets/side_control_panel.dart';
import '../widgets/target_settings_dialog.dart';
import '../widgets/swipe_selector_dialog.dart';
import '../widgets/countdown_dialog.dart';

class MultiTargetScreen extends StatefulWidget {
  const MultiTargetScreen({super.key});

  @override
  State<MultiTargetScreen> createState() => _MultiTargetScreenState();
}

class _MultiTargetScreenState extends State<MultiTargetScreen> with WidgetsBindingObserver {
  final List<PointerPosition> _pointers = [];
  bool _isAddingSwipe = false;
  PointerPosition? _swipeStart;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      // Re-check permissions when app resumes
      final provider = Provider.of<MultiTargetProvider>(context, listen: false);
      if (!provider.isEnabled) {
        _checkAndEnable(provider);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MultiTargetProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          body: Stack(
            children: [
              // Background
              Container(
                color: Colors.grey[100],
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.touch_app_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        provider.isEnabled
                            ? 'Add tap points or swipe actions'
                            : 'Enable Multi Target Mode',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Floating pointers
              ...provider.targets.asMap().entries.map((entry) {
                final index = entry.key;
                final target = entry.value;
                return Positioned(
                  left: target.x - 25,
                  top: target.y - 25,
                  child: FloatingPointer(
                    index: index + 1,
                    isActive: provider.isRunning && provider.currentStepIndex == index,
                    actionType: target.type,
                    onTap: () => _showTargetSettings(context, provider, index),
                    onDragEnd: (x, y) {
                      provider.updateTarget(
                        index,
                        target.copyWith(x: x + 25, y: y + 25),
                      );
                    },
                  ),
                );
              }),
              
              // Swipe path indicator
              if (_isAddingSwipe && _swipeStart != null)
                CustomPaint(
                  painter: SwipePathPainter(
                    start: _swipeStart!,
                    end: _swipeStart!, // Will update on drag
                  ),
                ),
              
              // Side control panel
              if (provider.isEnabled)
                SideControlPanel(
                  mode: ControlMode.multi,
                  isRunning: provider.isRunning,
                  onStart: () => _startSequence(context, provider),
                  onStop: () => provider.stop(),
                  onAddTap: () => _addTapPoint(context, provider),
                  onAddSwipe: () => _showSwipeSelector(context, provider),
                  onRemove: () => provider.removeLastTarget(),
                  onClear: () => _clearAll(context, provider),
                  onSettings: () => _showSettings(context, provider),
                ),
              
              // Top bar
              SafeArea(
                child: AppBar(
                  title: const Text('Multi Target Mode'),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      provider.disable();
                      Navigator.pop(context);
                    },
                  ),
                  actions: [
                    if (!provider.isEnabled)
                      TextButton(
                        onPressed: () => _enableMode(provider),
                        child: const Text('Enable'),
                      ),
                  ],
                ),
              ),
              
              // Status overlay
              if (provider.isRunning)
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
                            const Icon(Icons.play_circle_filled, color: Colors.green),
                            const SizedBox(height: 8),
                            Text(
                              'Running Sequence',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Step ${provider.currentStepIndex + 1} / ${provider.targets.length}',
                              style: Theme.of(context).textTheme.bodySmall,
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

  Future<void> _enableMode(MultiTargetProvider provider) async {
    await _checkAndEnable(provider);
  }

  Future<void> _checkAndEnable(MultiTargetProvider provider) async {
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
    await provider.enable();
    
    if (provider.isEnabled && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Multi Target Mode enabled! Add tap points or swipe actions'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _addTapPoint(BuildContext context, MultiTargetProvider provider) {
    final size = MediaQuery.of(context).size;
    final x = size.width / 2;
    final y = size.height / 2;
    
    final target = ClickTarget(
      type: ActionType.tap,
      x: x,
      y: y,
      delayAfterMs: 1000,
    );
    
    provider.addTarget(target);
  }

  Future<void> _showSwipeSelector(
    BuildContext context,
    MultiTargetProvider provider,
  ) async {
    final result = await showDialog<ActionType>(
      context: context,
      builder: (_) => const SwipeSelectorDialog(),
    );
    
    if (result != null) {
      final size = MediaQuery.of(context).size;
      final target = ClickTarget(
        type: result,
        x: size.width / 2,
        y: size.height / 2,
        delayAfterMs: 1000,
      );
      
      provider.addTarget(target);
    }
  }

  Future<void> _showTargetSettings(
    BuildContext context,
    MultiTargetProvider provider,
    int index,
  ) async {
    final target = provider.targets[index];
    final result = await showDialog<ClickTarget>(
      context: context,
      builder: (_) => TargetSettingsDialog(target: target),
    );
    
    if (result != null) {
      provider.updateTarget(index, result);
    }
  }

  Future<void> _showSettings(
    BuildContext context,
    MultiTargetProvider provider,
  ) async {
    // Show settings dialog for sequence duration
    // Implementation similar to single target settings
  }

  Future<void> _clearAll(
    BuildContext context,
    MultiTargetProvider provider,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear All'),
        content: const Text('Are you sure you want to remove all targets?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      provider.clearAll();
    }
  }

  Future<void> _startSequence(
    BuildContext context,
    MultiTargetProvider provider,
  ) async {
    if (provider.targets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one target')),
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
    
    provider.start();
  }
}

// Helper classes
class PointerPosition {
  final double x;
  final double y;
  PointerPosition(this.x, this.y);
}

class SwipePathPainter extends CustomPainter {
  final PointerPosition start;
  final PointerPosition end;

  SwipePathPainter({required this.start, required this.end});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    
    canvas.drawLine(
      Offset(start.x, start.y),
      Offset(end.x, end.y),
      paint,
    );
    
    // Draw arrow
    final angle = math.atan2(end.y - start.y, end.x - start.x);
    final arrowLength = 20.0;
    final arrowAngle = 0.5;
    
    final path = Path()
      ..moveTo(end.x, end.y)
      ..lineTo(
        end.x - arrowLength * math.cos(angle - arrowAngle),
        end.y - arrowLength * math.sin(angle - arrowAngle),
      )
      ..moveTo(end.x, end.y)
      ..lineTo(
        end.x - arrowLength * math.cos(angle + arrowAngle),
        end.y - arrowLength * math.sin(angle + arrowAngle),
      );
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
