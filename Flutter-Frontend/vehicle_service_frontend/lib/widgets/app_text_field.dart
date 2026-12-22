import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'labeled_field.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.required = true,
    this.validator,
    this.prefixText,
    this.keyboardType,
    this.inputFormatters,
    this.minLines,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool required;
  final String? Function(String?)? validator;
  final String? prefixText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final int? minLines;
  final int? maxLines;

  static String? _requiredValidator(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        minLines: minLines,
        maxLines: maxLines,
        decoration: InputDecoration(hintText: hint, prefixText: prefixText),
        validator: validator ?? (required ? _requiredValidator : null),
      ),
    );
  }
}