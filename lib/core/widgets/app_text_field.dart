import 'package:flutter/material.dart';

import '../localization/app_strings.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      onChanged: onChanged,
      validator: validator,
      decoration: InputDecoration(
        labelText: AppStrings.maybeOf(context)?.text(label) ?? label,
        hintText: hintText == null
            ? null
            : AppStrings.maybeOf(context)?.text(hintText!) ?? hintText,
        helperText: helperText == null
            ? null
            : AppStrings.maybeOf(context)?.text(helperText!) ?? helperText,
        errorText: errorText == null
            ? null
            : AppStrings.maybeOf(context)?.text(errorText!) ?? errorText,
      ),
    );
  }
}
