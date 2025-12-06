import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../services/config_manager.dart';
import '../widgets/troubleshooting_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<AppStateProvider>(
        builder: (context, appState, _) {
          return ListView(
            children: [
              // Theme Settings
              _buildSectionHeader(context, 'Appearance'),
              SwitchListTile(
                title: const Text('Dark Mode'),
                subtitle: const Text('Use system theme'),
                value: appState.themeMode == ThemeMode.dark,
                onChanged: (value) {
                  appState.setThemeMode(
                    value ? ThemeMode.dark : ThemeMode.light,
                  );
                },
              ),
              ListTile(
                title: const Text('Theme Mode'),
                subtitle: Text(_getThemeModeText(appState.themeMode)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showThemeModeDialog(context, appState),
              ),
              
              const Divider(),
              
              // Sound & Vibration
              _buildSectionHeader(context, 'Feedback'),
              SwitchListTile(
                title: const Text('Click Sound'),
                subtitle: const Text('Play sound on actions'),
                value: appState.clickSoundEnabled,
                onChanged: appState.setClickSoundEnabled,
              ),
              SwitchListTile(
                title: const Text('Vibration'),
                subtitle: const Text('Haptic feedback'),
                value: appState.vibrationEnabled,
                onChanged: appState.setVibrationEnabled,
              ),
              
              const Divider(),
              
              // Execution Settings
              _buildSectionHeader(context, 'Execution'),
              ListTile(
                title: const Text('Countdown Delay'),
                subtitle: Text('${appState.countdownDelay} seconds'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showCountdownDialog(context, appState),
              ),
              SwitchListTile(
                title: const Text('Speed Mode'),
                subtitle: const Text('Faster execution with lower gesture durations'),
                value: appState.speedMode,
                onChanged: appState.setSpeedMode,
              ),
              
              const Divider(),
              
              // Configuration
              _buildSectionHeader(context, 'Configuration'),
              ListTile(
                title: const Text('Export Configuration'),
                subtitle: const Text('Save settings to file'),
                leading: const Icon(Icons.upload),
                onTap: () => _exportConfig(context),
              ),
              ListTile(
                title: const Text('Import Configuration'),
                subtitle: const Text('Load settings from file'),
                leading: const Icon(Icons.download),
                onTap: () => _importConfig(context),
              ),
              
              const Divider(),
              
              // Troubleshooting
              _buildSectionHeader(context, 'Help'),
              const TroubleshootingSection(),
              
              const Divider(),
              
              // About
              _buildSectionHeader(context, 'About'),
              const ListTile(
                title: Text('Version'),
                subtitle: Text('1.0.0'),
              ),
              ListTile(
                title: const Text('Privacy Policy'),
                subtitle: const Text('No data collection. All settings stored locally.'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  String _getThemeModeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  Future<void> _showThemeModeDialog(
    BuildContext context,
    AppStateProvider appState,
  ) async {
    final result = await showDialog<ThemeMode>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Theme Mode'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<ThemeMode>(
              title: const Text('Light'),
              value: ThemeMode.light,
              groupValue: appState.themeMode,
              onChanged: (value) => Navigator.pop(context, value),
            ),
            RadioListTile<ThemeMode>(
              title: const Text('Dark'),
              value: ThemeMode.dark,
              groupValue: appState.themeMode,
              onChanged: (value) => Navigator.pop(context, value),
            ),
            RadioListTile<ThemeMode>(
              title: const Text('System'),
              value: ThemeMode.system,
              groupValue: appState.themeMode,
              onChanged: (value) => Navigator.pop(context, value),
            ),
          ],
        ),
      ),
    );
    
    if (result != null) {
      appState.setThemeMode(result);
    }
  }

  Future<void> _showCountdownDialog(
    BuildContext context,
    AppStateProvider appState,
  ) async {
    final controller = TextEditingController(
      text: appState.countdownDelay.toString(),
    );
    
    final result = await showDialog<int>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Countdown Delay'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Seconds',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final seconds = int.tryParse(controller.text);
              if (seconds != null && seconds >= 0) {
                Navigator.pop(context, seconds);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    
    if (result != null) {
      appState.setCountdownDelay(result);
    }
  }

  Future<void> _exportConfig(BuildContext context) async {
    final configManager = Provider.of<ConfigManager>(context, listen: false);
    final config = await configManager.exportConfig();
    
    // In a real app, you would save this to a file
    // For now, show it in a dialog
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Export Configuration'),
          content: SelectableText(config),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _importConfig(BuildContext context) async {
    // In a real app, you would read from a file
    // For now, show a placeholder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Import functionality requires file picker implementation'),
      ),
    );
  }
}
