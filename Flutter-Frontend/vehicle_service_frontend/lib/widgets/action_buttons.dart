import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Edit + Delete buttons shown in table rows.
class ActionButtons extends StatelessWidget {
  const ActionButtons({super.key, required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  static const _compact = ButtonStyle(
    padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 14, vertical: 8)),
    minimumSize: WidgetStatePropertyAll(Size(0, 34)),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ElevatedButton(
          style: AppTheme.primaryButton.merge(_compact),
          onPressed: onEdit,
          child: const Text('Edit'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: AppTheme.dangerButton.merge(_compact),
          onPressed: onDelete,
          child: const Text('Delete'),
        ),
      ],
    );
  }
}
