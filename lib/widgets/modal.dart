import 'package:flutter/material.dart';

Future<bool> confirmDelete(BuildContext context, String category) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete category?'),
      content: Text('This will remove “$category”. This cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ButtonStyle(
            foregroundColor: WidgetStateProperty.all<Color>(Colors.red),
          ),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}
