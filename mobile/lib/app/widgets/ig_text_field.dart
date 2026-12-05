import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/app_text_styles.dart';

/// Instagram input: light grey fill, hairline border, hint inside.
class IgTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? action;
  final int maxLines;
  final int? maxLength;
  final Widget? suffix;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? formatters;
  final Iterable<String>? autofill;

  const IgTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType,
    this.action,
    this.maxLines = 1,
    this.maxLength,
    this.suffix,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.formatters,
    this.autofill,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: action,
      maxLines: obscure ? 1 : maxLines,
      maxLength: maxLength,
      style: AppTextStyles.body,
      inputFormatters: formatters,
      autofillHints: autofill,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(hintText: hint, suffixIcon: suffix, errorText: errorText, counterText: ''),
    );
  }
}
