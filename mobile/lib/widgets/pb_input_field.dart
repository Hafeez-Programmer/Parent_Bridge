import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

class PbInputField extends StatefulWidget {
  const PbInputField({
    super.key,
    required this.label,
    required this.controller,
    this.trailingLabel,
    this.hintText,
    this.helperText,
    this.leadingIcon,
    this.obscureText = false,
    this.showPasswordToggle = true,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.mono = false,
    this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final Widget? trailingLabel;
  final String? hintText;
  final String? helperText;
  final IconData? leadingIcon;
  final bool obscureText;
  final bool showPasswordToggle;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool mono;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;

  @override
  State<PbInputField> createState() => _PbInputFieldState();
}

class _PbInputFieldState extends State<PbInputField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(covariant PbInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _isObscured = widget.obscureText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasToggle = widget.obscureText && widget.showPasswordToggle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              widget.label,
              style: AppTypography.labelMd(color: colors.onSurfaceVariant),
            ),
            if (widget.trailingLabel != null) widget.trailingLabel!,
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.obscureText ? _isObscured : false,
          keyboardType: widget.keyboardType,
          textCapitalization: widget.textCapitalization,
          onChanged: widget.onChanged,
          validator: widget.validator,
          style: widget.mono
              ? AppTypography.monoMd(color: colors.onSurface)
              : AppTypography.bodyMd(color: colors.onSurface),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: AppTypography.bodyMd(color: colors.outline),
            helperText: widget.helperText,
            helperStyle: AppTypography.labelSm(color: colors.onSurfaceVariant),
            errorMaxLines: 3,
            filled: true,
            fillColor: colors.isDark
                ? colors.surfaceContainer
                : colors.surfaceContainerLow,
            prefixIcon: widget.leadingIcon != null
                ? Icon(widget.leadingIcon, size: 20, color: colors.outline)
                : null,
            suffixIcon: hasToggle
                ? IconButton(
                    icon: Icon(
                      _isObscured
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: colors.outline,
                    ),
                    tooltip: _isObscured ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => _isObscured = !_isObscured),
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              borderSide: BorderSide(color: colors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
              borderSide: BorderSide(color: colors.error, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
