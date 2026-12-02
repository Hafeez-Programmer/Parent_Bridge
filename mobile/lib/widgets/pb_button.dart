import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

enum PbButtonVariant { primary, secondary, destructive }

class PbButton extends StatelessWidget {
  const PbButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PbButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final PbButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (bg, fg, borderSide) = switch (variant) {
      PbButtonVariant.primary => (
          colors.secondary,
          colors.onSecondary,
          BorderSide.none,
        ),
      PbButtonVariant.secondary => (
          colors.primaryContainer,
          colors.onPrimaryContainer,
          BorderSide(color: colors.outlineVariant),
        ),
      PbButtonVariant.destructive => (
          colors.errorContainer,
          colors.onErrorContainer,
          BorderSide.none,
        ),
    };

    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: AppSpacing.sm),
        ],
        Text(label, style: AppTypography.labelLg(color: fg)),
        if (trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.xs),
          Icon(trailingIcon, size: 18, color: fg),
        ],
      ],
    );

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            side: borderSide,
          ),
        ),
        child: child,
      ),
    );
  }
}
