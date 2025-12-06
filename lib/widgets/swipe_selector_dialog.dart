import 'package:flutter/material.dart';
import '../models/click_target.dart';

class SwipeSelectorDialog extends StatelessWidget {
  const SwipeSelectorDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select Swipe Action'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSwipeOption(
            context,
            ActionType.swipeUp,
            'Swipe Up',
            Icons.arrow_upward,
          ),
          const SizedBox(height: 12),
          _buildSwipeOption(
            context,
            ActionType.swipeDown,
            'Swipe Down',
            Icons.arrow_downward,
          ),
          const SizedBox(height: 12),
          _buildSwipeOption(
            context,
            ActionType.swipeLeft,
            'Swipe Left',
            Icons.arrow_back,
          ),
          const SizedBox(height: 12),
          _buildSwipeOption(
            context,
            ActionType.swipeRight,
            'Swipe Right',
            Icons.arrow_forward,
          ),
          const SizedBox(height: 12),
          _buildSwipeOption(
            context,
            ActionType.swipeCustom,
            'Custom Swipe',
            Icons.swipe,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Widget _buildSwipeOption(
    BuildContext context,
    ActionType type,
    String label,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, size: 32),
      title: Text(label),
      onTap: () => Navigator.pop(context, type),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey[300]!),
      ),
    );
  }
}
