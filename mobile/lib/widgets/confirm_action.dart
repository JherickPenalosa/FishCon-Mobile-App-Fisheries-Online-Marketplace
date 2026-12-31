import 'package:flutter/material.dart';

Future<bool?> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  required IconData icon,
  String cancel = 'Cancel',
}) => showDialog<bool>(
  context: context,
  builder: (dialog) {
    final colors = Theme.of(dialog).colorScheme;
    return AlertDialog(
      scrollable: true,
      icon: Icon(icon, color: colors.error, size: 32),
      title: Text(title),
      content: Text(message, textAlign: TextAlign.center),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(action),
        ),
      ],
    );
  },
);

Future<bool?> confirmDiscard(BuildContext context, String message) =>
    confirmAction(
      context,
      title: 'Discard changes?',
      message: message,
      icon: Icons.edit_off_outlined,
      cancel: 'Keep Editing',
      action: 'Discard Changes',
    );
