import 'package:flutter/material.dart';
import 'labeled_field.dart';

class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.items,
    required this.onChanged,
    this.initialValue,
  });

  final String label;
  final String hint;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final T? initialValue;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: DropdownButtonFormField<T>(
        initialValue: initialValue,
        isExpanded: true,
        hint: Text(hint),
        items: items,
        onChanged: onChanged,
        validator: (v) => v == null ? 'Required' : null,
      ),
    );
  }
}
