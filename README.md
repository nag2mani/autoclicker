# Auto Clicker - Flutter App

Auto Clicker is a Flutter-based tool that enables automated screen interactions using Android's Accessibility Service. The app provides a simple interface for automated clicking and swiping with customizable intervals and repeat counts.

<div style="display: flex; gap: 10px; justify-content: space-between;">
  <img src="https://github.com/user-attachments/assets/563a4e49-c3f0-43fa-8f44-30f01f56b784" width="33%" />
  <img src="https://github.com/user-attachments/assets/46dd3272-ce64-4992-8d1d-cdb7988ff80d" width="33%" />
  <img src="https://github.com/user-attachments/assets/252a344b-53c0-4371-bf10-cd76d44c4073" width="33%" />
</div>

## Features

- **Clicker Mode**: Automated clicking at a single position with customizable intervals and repeat counts
- **Swipe Up/Down**: Automated swipe gestures with customizable intervals and repeat counts
- **Simple Interface**: Three main buttons on the home screen for quick access
- **Floating Control Panel**: Draggable sidebar for easy access to controls
- **Accessibility Service**: Native Android integration for reliable gesture execution
- **Settings**: Customize theme, sounds, vibrations, and countdown delays
- **Onboarding**: Step-by-step guide for permissions and usage

## Prerequisites

1. Flutter SDK (3.0.0 or higher)
2. Android Studio or VS Code with Flutter extensions
3. Android device or emulator (Android 8.0+)

## Requirements

### Android
- Android 8.0 (API 26) or higher
- Accessibility Service permission
- Overlay permission
- Battery optimization disabled (recommended)

### iOS
- iOS 12.0 or higher
- **Note**: iOS has security restrictions that prevent programmatic screen interactions. The app UI will work on iOS, but automated tapping/swiping is not available due to iOS security policies.

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd autoclicker
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the App**
   ```bash
   flutter run
   ```

4. **Build for Release (Android)**
   ```bash
   flutter build apk --release
   ```

5. **Grant Permissions**
   - When prompted, grant Accessibility permission
   - Grant Overlay permission
   - Disable battery optimization (recommended)

## Usage

1. **Launch the app** and complete onboarding to grant permissions
2. **Select an action** from the home screen:
   - **Clicker**: For automated clicking
   - **Swipe Up**: For automated upward swipes
   - **Swipe Down**: For automated downward swipes
3. **Configure settings** in the popup dialog:
   - Set time between clicks/swipes (in seconds)
   - Set number of times to perform the action
4. **Place the pointer** by tapping anywhere on the screen
5. **Use the side control panel** to start/stop the automation
6. **Access Settings** via the settings icon in the app bar

## Permissions

### Android
The app requires:
- **Accessibility Service**: To perform taps and gestures
- **Overlay Permission**: To display floating controls
- **Battery Optimization**: Should be disabled for reliable operation

### iOS
- iOS does not require special permissions for the app UI
- Programmatic screen interactions are not supported due to iOS security restrictions

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── click_target.dart
│   └── single_target_config.dart
├── providers/                # State management
│   ├── app_state_provider.dart
│   └── single_target_provider.dart
├── screens/                  # UI screens
│   ├── home_screen.dart
│   ├── onboarding_screen.dart
│   ├── single_target_screen.dart
│   └── settings_screen.dart
├── services/                 # Business logic
│   ├── accessibility_service.dart
│   └── config_manager.dart
├── widgets/                  # Reusable widgets
│   ├── side_control_panel.dart
│   ├── simple_action_dialog.dart
│   ├── countdown_dialog.dart
│   ├── pointer_settings_dialog.dart
│   ├── permission_card.dart
│   └── troubleshooting_section.dart
└── utils/
    └── theme.dart            # Theme configuration

android/
├── app/
│   ├── src/main/
│   │   ├── kotlin/          # Native Android code
│   │   │   ├── MainActivity.kt
│   │   │   ├── AutoClickerAccessibilityService.kt
│   │   │   ├── AutoClickerForegroundService.kt
│   │   │   └── FloatingIndicatorService.kt
│   │   ├── res/             # Android resources
│   │   └── AndroidManifest.xml
│   └── build.gradle
└── build.gradle
```

## Key Features

### Clicker Mode
- Place a single pointer on screen by tapping
- Set click interval (time between clicks in seconds)
- Set number of clicks to perform
- Floating control panel for easy access
- Runs in background with foreground service

### Swipe Up/Down Mode
- Place swipe arrow on screen by tapping
- Set swipe interval (time between swipes in seconds)
- Set number of swipes to perform
- Automatic swipe execution
- Runs in background with foreground service

### Settings
- Theme selection (Light/Dark/System)
- Sound and vibration controls
- Countdown delay configuration
- Export/Import configurations
- Troubleshooting guide

## Troubleshooting

### App doesn't perform clicks/swipes
1. Check if Accessibility Service is enabled in device settings
2. Verify overlay permission is granted
3. Disable battery optimization for the app
4. Check device-specific settings (see Troubleshooting section in app Settings)

### App stops after few minutes
- Disable battery optimization in device settings
- Add app to whitelist in device battery settings
- Check manufacturer-specific battery management (Vivo, Oppo, Realme may have aggressive battery management)

### Permission Issues
- Go to Settings > Accessibility and enable the Auto Clicker service
- Go to Settings > Apps > Auto Clicker > Display over other apps and enable
- Go to Settings > Battery and disable optimization for Auto Clicker

## Technical Details

- The app uses Android's Accessibility Service API (API 24+)
- Gesture dispatch requires Android 7.0 (API 24) or higher
- Foreground service ensures the app continues running in background
- Some manufacturers (Vivo, Oppo, Realme) have aggressive battery management that may interfere

## Development

### Running Tests
```bash
flutter test
```

### Code Analysis
```bash
flutter analyze
```

## License

This project is for personal/educational use. Please ensure compliance with your device manufacturer's terms of service and local regulations when using automation tools.

## Notes

- The app requires Android 8.0+ for optimal performance
- iOS support is limited to UI only due to platform security restrictions
- Always use automation tools responsibly and in compliance with app terms of service
