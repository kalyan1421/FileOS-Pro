import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_text_styles.dart';

class FTextField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int? maxLines;
  final String? prefix;
  final IconData? prefixIcon;
  final String? Function(String?)? validator;
  final bool compact;
  final ValueChanged<String>? onChanged;

  const FTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.prefix,
    this.prefixIcon,
    this.validator,
    this.compact = false,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.labelSm),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          onChanged: onChanged,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.t3),
            prefixText: prefix,
            prefixStyle: AppTextStyles.body.copyWith(color: AppColors.t3),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, size: 16, color: AppColors.t3)
                : null,
            contentPadding: compact
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 8)
                : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: AppColors.bg3,
            border: OutlineInputBorder(
                borderRadius: AppRadius.md_,
                borderSide: const BorderSide(color: AppColors.b1)),
            enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.md_,
                borderSide: const BorderSide(color: AppColors.b2)),
            focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.md_,
                borderSide:
                    const BorderSide(color: AppColors.accent, width: 1.5)),
            errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.md_,
                borderSide: const BorderSide(color: AppColors.red)),
          ),
        ),
      ],
    );
  }
}
