import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/config_manager.dart';
import 'services/accessibility_service.dart';
import 'providers/app_state_provider.dart';
import 'providers/single_target_provider.dart';
import 'utils/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final configManager = ConfigManager(prefs);
  
  // Check if onboarding is completed
  final onboardingCompleted = await configManager.isOnboardingCompleted();
  
  runApp(MyApp(
    configManager: configManager,
    onboardingCompleted: onboardingCompleted,
  ));
}

class MyApp extends StatelessWidget {
  final ConfigManager configManager;
  final bool onboardingCompleted;

  const MyApp({
    super.key,
    required this.configManager,
    required this.onboardingCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStateProvider(configManager)),
        ChangeNotifierProvider(create: (_) => SingleTargetProvider()),
        Provider.value(value: configManager),
        Provider.value(value: AccessibilityService()),
      ],
      child: Consumer<AppStateProvider>(
        builder: (context, appState, _) {
          return MaterialApp(
            title: 'Auto Clicker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appState.themeMode,
            home: onboardingCompleted
                ? const HomeScreen()
                : const OnboardingScreen(),
          );
        },
      ),
    );
  }
}
