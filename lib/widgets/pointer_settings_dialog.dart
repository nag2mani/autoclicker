import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/single_target_config.dart';

class PointerSettingsDialog extends StatefulWidget {
  final SingleTargetConfig config;

  const PointerSettingsDialog({super.key, required this.config});

  @override
  State<PointerSettingsDialog> createState() => _PointerSettingsDialogState();
}

class _PointerSettingsDialogState extends State<PointerSettingsDialog> {
  late int _intervalMs;
  late bool _runIndefinitely;
  int? _hours;
  int? _minutes;
  int? _seconds;

  @override
  void initState() {
    super.initState();
    _intervalMs = widget.config.intervalMs;
    _runIndefinitely = widget.config.runIndefinitely;
    
    if (widget.config.durationMs != null) {
      final totalSeconds = widget.config.durationMs! ~/ 1000;
      _hours = totalSeconds ~/ 3600;
      _minutes = (totalSeconds % 3600) ~/ 60;
      _seconds = totalSeconds % 60;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pointer Settings'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Click interval
            Text(
              'Click Interval',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Seconds',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    controller: TextEditingController(
                      text: (_intervalMs / 1000).toStringAsFixed(1),
                    ),
                    onChanged: (value) {
                      final seconds = double.tryParse(value);
                      if (seconds != null) {
                        setState(() {
                          _intervalMs = (seconds * 1000).round();
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text('sec'),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Run mode
            Text(
              'Run Mode',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            RadioListTile<bool>(
              title: const Text('Run Indefinitely'),
              value: true,
              groupValue: _runIndefinitely,
              onChanged: (value) {
                setState(() {
                  _runIndefinitely = value!;
                });
              },
            ),
            RadioListTile<bool>(
              title: const Text('Run for Fixed Duration'),
              value: false,
              groupValue: _runIndefinitely,
              onChanged: (value) {
                setState(() {
                  _runIndefinitely = value!;
                });
              },
            ),
            
            if (!_runIndefinitely) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Hours',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      controller: TextEditingController(
                        text: _hours?.toString() ?? '',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _hours = int.tryParse(value);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Minutes',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      controller: TextEditingController(
                        text: _minutes?.toString() ?? '',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _minutes = int.tryParse(value);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Seconds',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      controller: TextEditingController(
                        text: _seconds?.toString() ?? '',
                      ),
                      onChanged: (value) {
                        setState(() {
                          _seconds = int.tryParse(value);
                        });
                      },
                    ),
                  ),
                ],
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
            final durationMs = _runIndefinitely
                ? null
                : ((_hours ?? 0) * 3600 + (_minutes ?? 0) * 60 + (_seconds ?? 0)) * 1000;
            
            final config = widget.config.copyWith(
              intervalMs: _intervalMs,
              durationMs: durationMs,
              runIndefinitely: _runIndefinitely,
            );
            
            Navigator.pop(context, config);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
