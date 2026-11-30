import 'package:flutter/material.dart';

class HeaderButtonItem extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final bool primary;
  final bool compact;

  const HeaderButtonItem({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (compact && !primary) {
      return IconButton(
        tooltip: label,
        onPressed: onPressed,
        icon: Icon(icon, size: 17),
        style: IconButton.styleFrom(backgroundColor: colors.surface),
      );
    }
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: primary ? colors.primary : colors.surface,
        foregroundColor: primary ? colors.onPrimary : colors.onSurface,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}
