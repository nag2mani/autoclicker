import 'package:flutter/material.dart';
import '../models/click_target.dart';

class FloatingPointer extends StatefulWidget {
  final int index;
  final bool isActive;
  final ActionType? actionType;
  final VoidCallback onTap;
  final void Function(double x, double y) onDragEnd;

  const FloatingPointer({
    super.key,
    required this.index,
    required this.isActive,
    this.actionType,
    required this.onTap,
    required this.onDragEnd,
  });

  @override
  State<FloatingPointer> createState() => _FloatingPointerState();
}

class _FloatingPointerState extends State<FloatingPointer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  Offset _position = Offset.zero;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onPanStart: (details) {
        setState(() {
          _isDragging = true;
        });
      },
      onPanUpdate: (details) {
        setState(() {
          _position += details.delta;
        });
      },
      onPanEnd: (details) {
        setState(() {
          _isDragging = false;
        });
        final renderBox = context.findRenderObject() as RenderBox;
        final position = renderBox.localToGlobal(Offset.zero);
        widget.onDragEnd(position.dx, position.dy);
      },
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.translate(
            offset: _position,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getColor().withOpacity(
                  widget.isActive && !_isDragging
                      ? 0.3 + (_animationController.value * 0.3)
                      : 0.6,
                ),
                border: Border.all(
                  color: _getColor(),
                  width: 3,
                ),
                boxShadow: widget.isActive && !_isDragging
                    ? [
                        BoxShadow(
                          color: _getColor().withOpacity(0.5),
                          blurRadius: 20 * _animationController.value,
                          spreadRadius: 5 * _animationController.value,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: _buildIcon(),
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getColor() {
    if (widget.isActive) return Colors.green;
    if (widget.actionType != null && widget.actionType != ActionType.tap) {
      return Colors.purple;
    }
    return Colors.blue;
  }

  Widget _buildIcon() {
    if (widget.actionType != null) {
      switch (widget.actionType!) {
        case ActionType.swipeUp:
          return const Icon(Icons.arrow_upward, color: Colors.white, size: 24);
        case ActionType.swipeDown:
          return const Icon(Icons.arrow_downward, color: Colors.white, size: 24);
        case ActionType.swipeLeft:
          return const Icon(Icons.arrow_back, color: Colors.white, size: 24);
        case ActionType.swipeRight:
          return const Icon(Icons.arrow_forward, color: Colors.white, size: 24);
        case ActionType.swipeCustom:
          return const Icon(Icons.swipe, color: Colors.white, size: 24);
        default:
          break;
      }
    }
    return Text(
      '${widget.index}',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
        fontSize: 18,
      ),
    );
  }
}
