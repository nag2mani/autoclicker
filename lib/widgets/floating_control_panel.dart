import 'package:flutter/material.dart';

enum ControlMode { single, multi }

class FloatingControlPanel extends StatefulWidget {
  final ControlMode mode;
  final bool isRunning;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback? onAddTap;
  final VoidCallback? onAddSwipe;
  final VoidCallback? onRemove;
  final VoidCallback? onClear;
  final VoidCallback? onSettings;

  const FloatingControlPanel({
    super.key,
    required this.mode,
    required this.isRunning,
    required this.onStart,
    required this.onStop,
    this.onAddTap,
    this.onAddSwipe,
    this.onRemove,
    this.onClear,
    this.onSettings,
  });

  @override
  State<FloatingControlPanel> createState() => _FloatingControlPanelState();
}

class _FloatingControlPanelState extends State<FloatingControlPanel> {
  bool _isExpanded = true;
  Offset _position = const Offset(16, 200);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _position += details.delta;
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor.withOpacity(0.9),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: _isExpanded ? _buildExpanded() : _buildCollapsed(),
        ),
      ),
    );
  }

  Widget _buildExpanded() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header with collapse button
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              onPressed: () {
                setState(() {
                  _isExpanded = false;
                });
              },
            ),
          ],
        ),
        
        // Start/Stop button
        _buildControlButton(
          icon: widget.isRunning ? Icons.pause : Icons.play_arrow,
          onPressed: widget.isRunning ? widget.onStop : widget.onStart,
          color: widget.isRunning ? Colors.orange : Colors.green,
        ),
        
        if (widget.mode == ControlMode.multi) ...[
          const SizedBox(height: 8),
          // Add tap point
          _buildControlButton(
            icon: Icons.add,
            onPressed: widget.onAddTap,
            color: Colors.blue,
          ),
          const SizedBox(height: 8),
          // Add swipe
          _buildControlButton(
            icon: Icons.swipe,
            onPressed: widget.onAddSwipe,
            color: Colors.purple,
          ),
          const SizedBox(height: 8),
          // Remove last
          _buildControlButton(
            icon: Icons.remove,
            onPressed: widget.onRemove,
            color: Colors.red,
          ),
          const SizedBox(height: 8),
          // Clear all
          _buildControlButton(
            icon: Icons.clear,
            onPressed: widget.onClear,
            color: Colors.red,
          ),
        ],
        
        const SizedBox(height: 8),
        // Settings
        _buildControlButton(
          icon: Icons.settings,
          onPressed: widget.onSettings,
          color: Colors.grey,
        ),
      ],
    );
  }

  Widget _buildCollapsed() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 16),
          onPressed: () {
            setState(() {
              _isExpanded = true;
            });
          },
        ),
        _buildControlButton(
          icon: widget.isRunning ? Icons.pause : Icons.play_arrow,
          onPressed: widget.isRunning ? widget.onStop : widget.onStart,
          color: widget.isRunning ? Colors.orange : Colors.green,
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            child: Icon(icon, color: Colors.white, size: 24),
          ),
        ),
      ),
    );
  }
}
