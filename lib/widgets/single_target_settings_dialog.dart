import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/single_target_config.dart';
import '../models/click_target.dart';
import '../providers/single_target_provider.dart';

class SingleTargetSettingsDialog extends StatefulWidget {
  final SingleTargetProvider provider;

  const SingleTargetSettingsDialog({super.key, required this.provider});

  @override
  State<SingleTargetSettingsDialog> createState() => _SingleTargetSettingsDialogState();
}

class _SingleTargetSettingsDialogState extends State<SingleTargetSettingsDialog> {
  late int _intervalMs;
  late bool _runIndefinitely;
  int? _hours;
  int? _minutes;
  int? _seconds;
  late SingleTargetMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.provider.mode;
    
    if (_mode == SingleTargetMode.tap && widget.provider.config != null) {
      final config = widget.provider.config!;
      _intervalMs = config.intervalMs;
      _runIndefinitely = config.runIndefinitely;
      
      if (config.durationMs != null) {
        final totalSeconds = config.durationMs! ~/ 1000;
        _hours = totalSeconds ~/ 3600;
        _minutes = (totalSeconds % 3600) ~/ 60;
        _seconds = totalSeconds % 60;
      }
    } else if ((_mode == SingleTargetMode.swipeUp || _mode == SingleTargetMode.swipeDown) 
        && widget.provider.swipeTarget != null) {
      final target = widget.provider.swipeTarget!;
      _intervalMs = target.delayAfterMs;
      
      // Check if duration is set
      if (widget.provider.totalDurationSeconds != null) {
        _runIndefinitely = false;
        final totalSeconds = widget.provider.totalDurationSeconds!;
        _hours = totalSeconds ~/ 3600;
        _minutes = (totalSeconds % 3600) ~/ 60;
        _seconds = totalSeconds % 60;
      } else {
        _runIndefinitely = true;
        _hours = null;
        _minutes = null;
        _seconds = null;
      }
    } else {
      // Default values
      _intervalMs = 2000; // 2 seconds default for swipe
      _runIndefinitely = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTapMode = _mode == SingleTargetMode.tap;
    final isSwipeMode = !isTapMode;
    
    return AlertDialog(
      title: Text(
        isTapMode 
            ? 'Click Settings'
            : _mode == SingleTargetMode.swipeUp
                ? 'Swipe Up Settings'
                : 'Swipe Down Settings',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Delay between actions (simplified for swipe)
            Text(
              isTapMode ? 'Delay Between Clicks' : 'Delay Between Swipes',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: isTapMode ? 'Seconds' : 'Seconds',
                      border: const OutlineInputBorder(),
                      helperText: isTapMode 
                          ? 'Time to wait between each click'
                          : 'Time to wait between each swipe',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+')),
                    ],
                    controller: TextEditingController(
                      text: (_intervalMs / 1000).round().toString(),
                    ),
                    onChanged: (value) {
                      final seconds = int.tryParse(value);
                      if (seconds != null && seconds >= 0) {
                        setState(() {
                          _intervalMs = seconds * 1000;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                const Text('sec'),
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
                          _hours = value.isEmpty ? null : int.tryParse(value);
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
                          _minutes = value.isEmpty ? null : int.tryParse(value);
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
                          _seconds = value.isEmpty ? null : int.tryParse(value);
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
            
            if (isTapMode) {
              // For tap mode, update config if it exists
              if (widget.provider.config != null) {
                final config = widget.provider.config!.copyWith(
                  intervalMs: _intervalMs,
                  durationMs: durationMs,
                  runIndefinitely: _runIndefinitely,
                );
                widget.provider.setConfig(config);
              }
            } else {
              // For swipe mode, update swipe target if it exists
              if (widget.provider.swipeTarget != null) {
                final target = widget.provider.swipeTarget!.copyWith(
                  delayAfterMs: _intervalMs,
                  repeatCount: 1, // Always 1 swipe per cycle (simplified)
                );
                widget.provider.setSwipeTarget(target);
                
                // Set duration if specified
                if (durationMs != null) {
                  widget.provider.setSwipeDuration((durationMs / 1000).round());
                } else {
                  widget.provider.setSwipeDuration(null);
                }
              }
            }
            
            Navigator.pop(context, true);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
