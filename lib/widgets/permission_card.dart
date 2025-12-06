import 'package:flutter/material.dart';

class PermissionCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final Future<void> Function() onRequestPermission;
  final Future<bool> Function() checkPermission;

  const PermissionCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onRequestPermission,
    required this.checkPermission,
  });

  @override
  State<PermissionCard> createState() => _PermissionCardState();
}

class _PermissionCardState extends State<PermissionCard> {
  bool _isGranted = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    setState(() {
      _isChecking = true;
    });
    
    final granted = await widget.checkPermission();
    
    setState(() {
      _isGranted = granted;
      _isChecking = false;
    });
  }

  Future<void> _requestPermission() async {
    await widget.onRequestPermission();
    // Wait a bit then check again
    await Future.delayed(const Duration(seconds: 1));
    await _checkPermission();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            widget.icon,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 32),
          Text(
            widget.title,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            widget.description,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          
          if (_isChecking)
            const CircularProgressIndicator()
          else if (_isGranted)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 32,
                ),
                const SizedBox(width: 8),
                Text(
                  'Permission Granted',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
          else
            ElevatedButton.icon(
              onPressed: _requestPermission,
              icon: const Icon(Icons.security),
              label: const Text('Grant Permission'),
            ),
        ],
      ),
    );
  }
}
