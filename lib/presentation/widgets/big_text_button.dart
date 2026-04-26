import 'package:flutter/material.dart';

/// Large, high-contrast button suitable for elderly hands.
class BigTextButton extends StatelessWidget {
  const BigTextButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 28),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: color == null ? null : Colors.white,
        ),
        onPressed: onPressed,
      ),
    );
  }
}
