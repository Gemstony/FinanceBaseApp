import 'package:flutter/material.dart';
import 'package:financebaseapp/core/localization/app_strings.dart';

Future<bool?> showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool isDestructive = false,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: LocalizedText(title),
      content: LocalizedText(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: LocalizedText(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: LocalizedText(
            confirmLabel,
            style: isDestructive
                ? TextStyle(color: Theme.of(context).colorScheme.error)
                : null,
          ),
        ),
      ],
    ),
  );
}
