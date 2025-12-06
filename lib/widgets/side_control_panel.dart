import 'package:flutter/material.dart';

enum ControlMode { single, multi }

class SideControlPanel extends StatefulWidget {
  final ControlMode mode;
  final bool isRunning;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback? onAddTap;
  final VoidCallback? onAddSwipe;
  final VoidCallback? onRemove;
  final VoidCallback? onClear;
  final VoidCallback? onSettings;

  const SideControlPanel({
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
  State<SideControlPanel> createState() => _SideControlPanelState();
}

class _SideControlPanelState extends State<SideControlPanel> {
  Offset _position = const Offset(0, 200);
  bool _isDragging = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: _position.dx,
      top: _position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _position += details.delta;
            // Keep within screen bounds
            final screenHeight = MediaQuery.of(context).size.height;
            if (_position.dy < 0) _position = Offset(_position.dx, 0);
            if (_position.dy > screenHeight - 300) {
              _position = Offset(_position.dx, screenHeight - 300);
            }
          });
        },
        onPanEnd: (details) {
          setState(() {
            _isDragging = false;
          });
        },
        onPanStart: (details) {
          setState(() {
            _isDragging = true;
          });
        },
        child: Container(
          width: 60,
          decoration: BoxDecoration(
            color: const Color(0xFF2C2C2C).withOpacity(0.85),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 10,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              
              // Play/Pause button
              _buildControlButton(
                icon: widget.isRunning ? Icons.pause : Icons.play_arrow,
                color: widget.isRunning ? Colors.orange : const Color(0xFF2196F3), // Blue
                onPressed: widget.isRunning ? widget.onStop : widget.onStart,
                isActive: widget.isRunning,
              ),
              
              if (widget.mode == ControlMode.multi) ...[
                const SizedBox(height: 10),
                // Add tap point
                _buildControlButton(
                  icon: Icons.add,
                  color: const Color(0xFF4CAF50), // Green
                  onPressed: widget.onAddTap,
                ),
                const SizedBox(height: 10),
                // Add swipe / Repeat
                _buildControlButton(
                  icon: Icons.repeat,
                  color: Colors.orange,
                  onPressed: widget.onAddSwipe,
                ),
                const SizedBox(height: 10),
                // Remove last
                _buildControlButton(
                  icon: Icons.remove,
                  color: Colors.red,
                  onPressed: widget.onRemove,
                ),
                const SizedBox(height: 10),
                // Clear all
                _buildControlButton(
                  icon: Icons.clear,
                  color: Colors.red,
                  onPressed: widget.onClear,
                ),
              ],
              
              const SizedBox(height: 10),
              // Settings
              _buildControlButton(
                icon: Icons.settings,
                color: Colors.grey[400]!,
                onPressed: widget.onSettings,
              ),
              
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    bool isActive = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isActive ? color.withOpacity(0.2) : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: color,
                width: 2.5,
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
