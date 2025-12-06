import 'package:flutter/material.dart';

class TroubleshootingSection extends StatelessWidget {
  const TroubleshootingSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: const Text('Troubleshooting'),
      leading: const Icon(Icons.help_outline),
      children: [
        _buildTroubleshootingItem(
          context,
          'Accessibility Permission Not Working',
          'Go to Settings > Accessibility > Auto Clicker and enable the service. Make sure to grant all required permissions.',
        ),
        _buildTroubleshootingItem(
          context,
          'Overlay Not Showing',
          'Go to Settings > Apps > Auto Clicker > Display over other apps and enable it. Some manufacturers require additional settings.',
        ),
        _buildTroubleshootingItem(
          context,
          'Battery Optimization Issues',
          'Disable battery optimization for Auto Clicker. Go to Settings > Battery > Battery Optimization > Auto Clicker > Don\'t optimize.',
        ),
        _buildTroubleshootingItem(
          context,
          'App Stops Clicking After Few Minutes',
          'This is usually due to battery optimization. Disable it and ensure the app is not being killed by the system. Some manufacturers (Vivo, Oppo, Realme) have aggressive battery management.',
        ),
        _buildTroubleshootingItem(
          context,
          'Device-Specific Settings',
          'For Vivo: Settings > Battery > Background app management > Auto Clicker > Allow\n'
          'For Oppo/OnePlus: Settings > Battery > App battery management > Auto Clicker > Don\'t optimize\n'
          'For Samsung: Settings > Apps > Auto Clicker > Battery > Unrestricted',
        ),
      ],
    );
  }

  Widget _buildTroubleshootingItem(
    BuildContext context,
    String title,
    String description,
  ) {
    return ListTile(
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      subtitle: Text(description),
      isThreeLine: true,
    );
  }
}
