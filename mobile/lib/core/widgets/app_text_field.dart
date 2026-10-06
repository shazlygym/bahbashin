import 'package:flutter/material.dart';

/// حقل إدخال موحد للتطبيق.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.maxLength,
    this.prefixIcon,
    this.suffix,
    this.enabled = true,
    this.initialValue,
    this.textDirection,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? maxLength;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool enabled;
  final String? initialValue;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final InputDecoration decoration = InputDecoration(
      hintText: hint,
      counterText: '',
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
      suffixIcon: suffix,
    );

    Widget field;
    if (initialValue != null && controller == null) {
      field = TextFormField(
        initialValue: initialValue,
        decoration: decoration,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: maxLength,
        enabled: enabled,
        textDirection: textDirection,
      );
    } else {
      field = TextFormField(
        controller: controller,
        decoration: decoration,
        validator: validator,
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: maxLength,
        enabled: enabled,
        textDirection: textDirection,
      );
    }

    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 6, right: 4),
          child: Text(
            label!,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 13.5),
          ),
        ),
        field,
      ],
    );
  }
}
