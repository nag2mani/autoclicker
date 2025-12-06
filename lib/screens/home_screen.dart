import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/single_target_provider.dart';
import 'single_target_screen.dart';
import 'settings_screen.dart';
import '../widgets/simple_action_dialog.dart';
import '../services/accessibility_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Auto Clicker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              
              // Clicker Button
              ElevatedButton.icon(
                onPressed: () => _handleAction(context, 'clicker'),
                icon: const Icon(Icons.touch_app, size: 32),
                label: const Text(
                  'Clicker',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  minimumSize: const Size(double.infinity, 70),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Swipe Up Button
              ElevatedButton.icon(
                onPressed: () => _handleAction(context, 'swipeUp'),
                icon: const Icon(Icons.arrow_upward, size: 32),
                label: const Text(
                  'Swipe Up',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  minimumSize: const Size(double.infinity, 70),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Swipe Down Button
              ElevatedButton.icon(
                onPressed: () => _handleAction(context, 'swipeDown'),
                icon: const Icon(Icons.arrow_downward, size: 32),
                label: const Text(
                  'Swipe Down',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                  minimumSize: const Size(double.infinity, 70),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
              
              const Spacer(),
              
              // Made with love footer
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Made with ',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                    const Icon(
                      Icons.favorite,
                      size: 16,
                      color: Colors.red,
                    ),
                    Text(
                      ' by nagmani',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleAction(BuildContext context, String actionType) async {
    // Show dialog to get interval and repeat count
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) {
        String title;
        String actionLabel;
        
        switch (actionType) {
          case 'clicker':
            title = 'Clicker Settings';
            actionLabel = 'click';
            break;
          case 'swipeUp':
            title = 'Swipe Up Settings';
            actionLabel = 'swipe';
            break;
          case 'swipeDown':
            title = 'Swipe Down Settings';
            actionLabel = 'swipe';
            break;
          default:
            title = 'Settings';
            actionLabel = 'action';
        }
        
        return SimpleActionDialog(
          title: title,
          actionLabel: actionLabel,
        );
      },
    );

    if (result == null) return;

    final intervalMs = result['intervalMs'] as int;
    final repeatCount = result['repeatCount'] as int;

    // Check permissions first
    final accessibilityService = Provider.of<AccessibilityService>(context, listen: false);
    
    final hasAccessibility = await accessibilityService.isAccessibilityEnabled();
    if (!hasAccessibility) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable Accessibility permission in Settings, then return to the app'),
            duration: Duration(seconds: 4),
          ),
        );
      }
      await accessibilityService.requestAccessibilityPermission();
      return;
    }
    
    final hasOverlay = await accessibilityService.isOverlayPermissionGranted();
    if (!hasOverlay) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable Overlay permission in Settings, then return to the app'),
            duration: Duration(seconds: 4),
          ),
        );
      }
      await accessibilityService.requestOverlayPermission();
      return;
    }

    // Determine mode
    SingleTargetMode mode;
    switch (actionType) {
      case 'clicker':
        mode = SingleTargetMode.tap;
        break;
      case 'swipeUp':
        mode = SingleTargetMode.swipeUp;
        break;
      case 'swipeDown':
        mode = SingleTargetMode.swipeDown;
        break;
      default:
        return;
    }

    // Navigate to single target screen with pre-configured settings
    if (context.mounted) {
      final provider = Provider.of<SingleTargetProvider>(context, listen: false);
      await provider.enable(mode);
      
      // Pre-configure with the settings from dialog
      if (mode == SingleTargetMode.tap) {
        // For tap mode, we'll set config after pointer is placed
        // But we can store the interval and repeat count in a temporary way
        // Actually, we need to wait for pointer placement, so we'll handle this in the screen
      } else {
        // For swipe modes, create a temporary target
        // The screen will handle the actual configuration
      }
      
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SingleTargetScreen(
            preConfiguredInterval: intervalMs,
            preConfiguredRepeatCount: repeatCount,
          ),
        ),
      );
    }
  }
}
