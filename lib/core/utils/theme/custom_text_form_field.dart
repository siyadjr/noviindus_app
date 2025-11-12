import 'package:flutter/material.dart';
import 'package:task_noviindus/core/utils/theme/app_text_styles.dart';
import 'package:task_noviindus/core/utils/theme/app_colors.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final void Function(String)? onChanged;
  final String? initialValue;
  final FocusNode? focusNode;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextStyle? style;

  const CustomTextFormField({
    Key? key,
    this.controller,
    this.hintText,
    this.onChanged,
    this.initialValue,
    this.focusNode,
    this.enabled = true,
    this.keyboardType,
    this.style,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      focusNode: focusNode,
      enabled: enabled,
      keyboardType: keyboardType,
      style: style ?? AppTextStyles.phoneInput,
      onChanged: onChanged,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        label: Text('8129466718' ?? ''),
        labelStyle: AppTextStyles.body.copyWith(color: AppColors.white),
        hintText: hintText ?? '',
        hintStyle: AppTextStyles.hint,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF3B3B3B)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.secondary),
        ),
        filled: true,
        fillColor: Colors.transparent,
      ),
    );
  }
}
