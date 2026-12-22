import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class FormActions extends StatelessWidget {
  const FormActions({
    super.key,
    required this.saveLabel,
    required this.onSave,
    required this.onCancel,
    required this.submitting,
  });

  final String saveLabel;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ElevatedButton(
          style: AppTheme.secondaryButton,
          onPressed: submitting ? null : onCancel,
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          style: AppTheme.primaryButton,
          onPressed: submitting ? null : onSave,
          child: submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(saveLabel),
        ),
      ],
    );
  }
}
