import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({required this.label, required this.validator, super.key});

  final String label;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: InputDecoration(labelText: label),
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      validator: validator,
    );
  }
}
