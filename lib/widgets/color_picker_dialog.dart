import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Shows the 10 palette colours. Returns the chosen colour (or null).
Future<Color?> showColorPickerDialog(
  BuildContext context, {
  required Color current,
}) {
  return showDialog<Color>(
    context: context,
    builder: (_) => _ColorPickerDialog(current: current),
  );
}

class _ColorPickerDialog extends StatelessWidget {
  const _ColorPickerDialog({required this.current});

  final Color current;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Card color'),
      content: SizedBox(
        width: 300,
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final color in AppColors.cardPalette)
              _ColorDot(
                color: color,
                selected: color.toARGB32() == current.toARGB32(),
                onTap: () => Navigator.pop(context, color),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.accent : Colors.grey.shade400,
            width: selected ? 3 : 1,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, size: 18, color: Colors.black87)
            : null,
      ),
    );
  }
}