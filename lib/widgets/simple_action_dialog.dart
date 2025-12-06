import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class SimpleActionDialog extends StatefulWidget {
  final String title;
  final String actionLabel;

  const SimpleActionDialog({
    super.key,
    required this.title,
    required this.actionLabel,
  });

  @override
  State<SimpleActionDialog> createState() => _SimpleActionDialogState();
}

class _SimpleActionDialogState extends State<SimpleActionDialog> {
  final _intervalController = TextEditingController(text: '1');
  final _repeatController = TextEditingController(text: '10');

  @override
  void dispose() {
    _intervalController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _intervalController,
              decoration: InputDecoration(
                labelText: 'Time between ${widget.actionLabel}s (seconds)',
                border: const OutlineInputBorder(),
                helperText: 'How long to wait between each ${widget.actionLabel}',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*')),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _repeatController,
              decoration: InputDecoration(
                labelText: 'Number of ${widget.actionLabel}s',
                border: const OutlineInputBorder(),
                helperText: 'How many times to ${widget.actionLabel}',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final intervalSeconds = double.tryParse(_intervalController.text);
            final repeatCount = int.tryParse(_repeatController.text);
            
            if (intervalSeconds != null && intervalSeconds > 0 && 
                repeatCount != null && repeatCount > 0) {
              Navigator.pop(context, {
                'intervalMs': (intervalSeconds * 1000).round(),
                'repeatCount': repeatCount,
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please enter valid numbers (greater than 0)'),
                ),
              );
            }
          },
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
