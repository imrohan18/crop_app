import 'package:flutter/material.dart';
import 'hover_scale.dart';

class BigButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isSecondary;

  const BigButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = isSecondary ? theme.colorScheme.secondary : theme.primaryColor;

    return SizedBox(
      width: double.infinity,
      height: 60, // Thick height for easier tapping
      child: HoverScale(
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            elevation: 4,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 28),
                const SizedBox(width: 12),
              ],
              Text(
                text,
                style: theme.textTheme.labelLarge?.copyWith(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
