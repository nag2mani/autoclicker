import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/config_manager.dart';
import '../services/accessibility_service.dart';
import '../widgets/permission_card.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final AccessibilityService _accessibilityService = AccessibilityService();

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Welcome to Auto Clicker',
      description: 'Automate screen interactions with ease. This app uses Android\'s Accessibility Service to perform taps and gestures.',
      icon: Icons.touch_app,
    ),
    OnboardingPage(
      title: 'Accessibility Permission',
      description: 'We need Accessibility permission to perform taps and gestures on your screen. This is required for the app to function.',
      icon: Icons.accessibility_new,
    ),
    OnboardingPage(
      title: 'Overlay Permission',
      description: 'Overlay permission allows the app to display floating controls on top of other apps. This is essential for using the automation features.',
      icon: Icons.layers,
    ),
    OnboardingPage(
      title: 'Single Target Mode',
      description: 'Place a pointer on screen and set click interval and duration. Perfect for simple repetitive tasks.',
      icon: Icons.my_location,
    ),
    OnboardingPage(
      title: 'Multi Target Mode',
      description: 'Create complex sequences with multiple tap points and swipe actions. Set delays and repeat cycles for each step.',
      icon: Icons.touch_app_outlined,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    final configManager = Provider.of<ConfigManager>(context, listen: false);
    await configManager.setOnboardingCompleted(true);
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: List.generate(
                  _pages.length,
                  (index) => Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      height: 4,
                      decoration: BoxDecoration(
                        color: index <= _currentPage
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Page content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return _buildPageContent(context, page, index);
                },
              ),
            ),
            
            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: _previousPage,
                      child: const Text('Previous'),
                    )
                  else
                    const SizedBox(),
                  
                  ElevatedButton(
                    onPressed: _nextPage,
                    child: Text(_currentPage == _pages.length - 1 ? 'Get Started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(BuildContext context, OnboardingPage page, int index) {
    if (index == 1) {
      // Accessibility permission page
      return PermissionCard(
        title: page.title,
        description: page.description,
        icon: page.icon,
        onRequestPermission: () async {
          await _accessibilityService.requestAccessibilityPermission();
        },
        checkPermission: () async {
          return await _accessibilityService.isAccessibilityEnabled();
        },
      );
    } else if (index == 2) {
      // Overlay permission page
      return PermissionCard(
        title: page.title,
        description: page.description,
        icon: page.icon,
        onRequestPermission: () async {
          await _accessibilityService.requestOverlayPermission();
        },
        checkPermission: () async {
          return await _accessibilityService.isOverlayPermissionGranted();
        },
      );
    } else {
      // Regular info page
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              page.icon,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 32),
            Text(
              page.title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              page.description,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
  }
}

class OnboardingPage {
  final String title;
  final String description;
  final IconData icon;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.icon,
  });
}
