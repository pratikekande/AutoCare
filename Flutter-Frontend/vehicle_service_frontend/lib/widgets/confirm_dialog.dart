import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String message,
  String title = 'Confirm',
  String confirmLabel = 'Delete',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      title: Text(title),
      content: Text(message),
      actions: [
        ElevatedButton(
          style: AppTheme.secondaryButton,
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: AppTheme.dangerButton,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
