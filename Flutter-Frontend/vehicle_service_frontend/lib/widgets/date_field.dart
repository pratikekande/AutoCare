import 'package:flutter/material.dart';
import '../core/utils/formatters.dart';
import 'labeled_field.dart';

/// Read-only field that opens a date picker. Value is 'yyyy-MM-dd'.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.controller,
    this.required = true,
    this.validator,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final TextEditingController controller;
  final bool required;
  final String? Function(String?)? validator;

  /// Evaluated each time the picker opens, so they can depend on other fields.
  final DateTime Function()? firstDate;
  final DateTime Function()? lastDate;

  Future<void> _pick(BuildContext context) async {
    final first = firstDate?.call() ?? DateTime(2000);
    final last = lastDate?.call() ?? DateTime(2100);
    var initial = DateTime.tryParse(controller.text) ?? DateTime.now();
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) {
      controller.text = apiDateFormat.format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final canClear = !required && value.text.isNotEmpty;
          return TextFormField(
            controller: controller,
            readOnly: true,
            onTap: () => _pick(context),
            decoration: InputDecoration(
              hintText: 'YYYY-MM-DD',
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (canClear)
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: controller.clear,
                    ),
                  IconButton(
                    icon: const Icon(Icons.calendar_today_outlined, size: 18),
                    onPressed: () => _pick(context),
                  ),
                ],
              ),
            ),
            validator: validator ??
                (required
                    ? (v) => (v == null || v.isEmpty) ? 'Required' : null
                    : null),
          );
        },
      ),
    );
  }
}