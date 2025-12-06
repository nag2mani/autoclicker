import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/click_target.dart';

class TargetSettingsDialog extends StatefulWidget {
  final ClickTarget target;

  const TargetSettingsDialog({super.key, required this.target});

  @override
  State<TargetSettingsDialog> createState() => _TargetSettingsDialogState();
}

class _TargetSettingsDialogState extends State<TargetSettingsDialog> {
  late int _delayAfterMs;
  late int _repeatCount;
  late int? _swipeSpeed;

  @override
  void initState() {
    super.initState();
    _delayAfterMs = widget.target.delayAfterMs;
    _repeatCount = widget.target.repeatCount;
    _swipeSpeed = widget.target.swipeSpeed;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.target.type == ActionType.tap
            ? 'Tap Target Settings'
            : 'Swipe Settings',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delay after action
            Text(
              'Delay After Action',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Milliseconds',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    controller: TextEditingController(
                      text: _delayAfterMs.toString(),
                    ),
                    onChanged: (value) {
                      final ms = int.tryParse(value);
                      if (ms != null) {
                        setState(() {
                          _delayAfterMs = ms;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text('ms'),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Repeat count
            Text(
              'Repeat Count',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Number of repeats',
                border: OutlineInputBorder(),
                helperText: 'Number of times to repeat this action',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              controller: TextEditingController(
                text: _repeatCount.toString(),
              ),
              onChanged: (value) {
                final count = int.tryParse(value);
                if (count != null && count > 0) {
                  setState(() {
                    _repeatCount = count;
                  });
                }
              },
            ),
            
            // Swipe speed (only for swipe actions)
            if (widget.target.type != ActionType.tap) ...[
              const SizedBox(height: 16),
              Text(
                'Swipe Speed',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Duration (ms)',
                  border: OutlineInputBorder(),
                  helperText: 'Time to complete swipe gesture',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                controller: TextEditingController(
                  text: _swipeSpeed?.toString() ?? '',
                ),
                onChanged: (value) {
                  final speed = int.tryParse(value);
                  setState(() {
                    _swipeSpeed = speed;
                  });
                },
              ),
            ],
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
            final updated = widget.target.copyWith(
              delayAfterMs: _delayAfterMs,
              repeatCount: _repeatCount,
              swipeSpeed: _swipeSpeed,
            );
            Navigator.pop(context, updated);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
