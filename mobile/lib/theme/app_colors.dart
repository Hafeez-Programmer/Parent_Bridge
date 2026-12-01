import 'package:flutter/material.dart';

/// Color tokens extracted from DESIGN.md for ParentBridge Mobile.
abstract final class AppColors {
  // Semantic & Status Colors
  static const Color success = Color(0xFF15803D);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF14532D);

  static const Color warning = Color(0xFFB45309);
  static const Color onWarning = Color(0xFFFFFFFF);
  static const Color warningContainer = Color(0xFFFEF3C7);
  static const Color onWarningContainer = Color(0xFF78350F);

  static const Color lavenderContainer = Color(0xFFF3E8FF);
  static const Color onLavenderContainer = Color(0xFF4C1D95);

  // Light Theme Tokens
  static const Color lightPrimary = Color(0xFF1D4ED8);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFDBEAFE);
  static const Color lightOnPrimaryContainer = Color(0xFF1E3A8A);

  static const Color lightSecondary = Color(0xFF006A61);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFCCFBF1);
  static const Color lightOnSecondaryContainer = Color(0xFF115E59);

  static const Color lightTertiary = Color(0xFF904D00);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = Color(0xFFFFEDE3);
  static const Color lightOnTertiaryContainer = Color(0xFF4D2600);

  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF93000A);

  static const Color lightBackground = Color(0xFFF8FAFF);
  static const Color lightOnBackground = Color(0xFF0B1C30);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceDim = Color(0xFFE2E8F0);
  static const Color lightSurfaceContainerLow = Color(0xFFEFF4FF);
  static const Color lightSurfaceContainer = Color(0xFFE5EEFF);
  static const Color lightSurfaceContainerHigh = Color(0xFFDCE9FF);
  static const Color lightSurfaceContainerHighest = Color(0xFFD3E4FE);
  static const Color lightOnSurface = Color(0xFF0B1C30);
  static const Color lightSurfaceVariant = Color(0xFFE0E1F4);
  static const Color lightOnSurfaceVariant = Color(0xFF434655);

  static const Color lightOutline = Color(0xFF747686);
  static const Color lightOutlineVariant = Color(0xFFCBD5E1);
  static const Color lightInverseSurface = Color(0xFF213145);
  static const Color lightInverseOnSurface = Color(0xFFEAF1FF);
  static const Color lightInversePrimary = Color(0xFFB7C4FF);

  // Dark Theme Tokens
  static const Color darkPrimary = Color(0xFFB7C4FF);
  static const Color darkOnPrimary = Color(0xFF002682);
  static const Color darkPrimaryContainer = Color(0xFF1D4ED8);
  static const Color darkOnPrimaryContainer = Color(0xFFFFFFFF);

  static const Color darkSecondary = Color(0xFF6BD8CB);
  static const Color darkOnSecondary = Color(0xFF003732);
  static const Color darkSecondaryContainer = Color(0xFF006A61);
  static const Color darkOnSecondaryContainer = Color(0xFFFFFFFF);

  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  static const Color darkTertiary = Color(0xFFFFB77D);
  static const Color darkOnTertiary = Color(0xFF4D2600);
  static const Color darkTertiaryContainer = Color(0xFF8D4B00);
  static const Color darkOnTertiaryContainer = Color(0xFFFFEDE3);

  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkSuccessContainer = Color(0xFF14532D);
  static const Color darkOnSuccessContainer = Color(0xFFDCFCE7);

  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkWarningContainer = Color(0xFF78350F);
  static const Color darkOnWarningContainer = Color(0xFFFEF3C7);

  static const Color darkLavenderContainer = Color(0xFF4C1D95);
  static const Color darkOnLavenderContainer = Color(0xFFF3E8FF);

  static const Color darkBackground = Color(0xFF031427);
  static const Color darkOnBackground = Color(0xFFD3E4FE);
  static const Color darkSurface = Color(0xFF0B1C30);
  static const Color darkSurfaceContainerLow = Color(0xFF102034);
  static const Color darkSurfaceContainer = Color(0xFF1B2B3F);
  static const Color darkSurfaceContainerHigh = Color(0xFF26364A);
  static const Color darkOnSurface = Color(0xFFD3E4FE);
  static const Color darkOnSurfaceVariant = Color(0xFFC4C5D7);
  static const Color darkOutline = Color(0xFF8E90A0);
  static const Color darkOutlineVariant = Color(0xFF334155);

  static PbColors of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? PbColors.dark : PbColors.light;
  }
}

/// Theme-aware color palette resolved from [Brightness].
class PbColors {
  const PbColors._({
    required this.isDark,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.lavenderContainer,
    required this.onLavenderContainer,
    required this.appBarBackground,
    required this.appBarForeground,
  });

  final bool isDark;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color lavenderContainer;
  final Color onLavenderContainer;
  final Color appBarBackground;
  final Color appBarForeground;

  static const PbColors light = PbColors._(
    isDark: false,
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    primaryContainer: AppColors.lightPrimaryContainer,
    onPrimaryContainer: AppColors.lightOnPrimaryContainer,
    secondary: AppColors.lightSecondary,
    onSecondary: AppColors.lightOnSecondary,
    secondaryContainer: AppColors.lightSecondaryContainer,
    onSecondaryContainer: AppColors.lightOnSecondaryContainer,
    tertiary: AppColors.lightTertiary,
    onTertiary: AppColors.lightOnTertiary,
    tertiaryContainer: AppColors.lightTertiaryContainer,
    onTertiaryContainer: AppColors.lightOnTertiaryContainer,
    error: AppColors.lightError,
    onError: AppColors.lightOnError,
    errorContainer: AppColors.lightErrorContainer,
    onErrorContainer: AppColors.lightOnErrorContainer,
    background: AppColors.lightBackground,
    onBackground: AppColors.lightOnBackground,
    surface: AppColors.lightSurface,
    surfaceContainerLow: AppColors.lightSurfaceContainerLow,
    surfaceContainer: AppColors.lightSurfaceContainer,
    surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
    onSurface: AppColors.lightOnSurface,
    onSurfaceVariant: AppColors.lightOnSurfaceVariant,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightOutlineVariant,
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    onSuccessContainer: AppColors.onSuccessContainer,
    warning: AppColors.warning,
    warningContainer: AppColors.warningContainer,
    onWarningContainer: AppColors.onWarningContainer,
    lavenderContainer: AppColors.lavenderContainer,
    onLavenderContainer: AppColors.onLavenderContainer,
    appBarBackground: AppColors.lightPrimary,
    appBarForeground: AppColors.lightOnPrimary,
  );

  static const PbColors dark = PbColors._(
    isDark: true,
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.darkOnSecondary,
    secondaryContainer: AppColors.darkSecondaryContainer,
    onSecondaryContainer: AppColors.darkOnSecondaryContainer,
    tertiary: AppColors.darkTertiary,
    onTertiary: AppColors.darkOnTertiary,
    tertiaryContainer: AppColors.darkTertiaryContainer,
    onTertiaryContainer: AppColors.darkOnTertiaryContainer,
    error: AppColors.darkError,
    onError: AppColors.darkOnError,
    errorContainer: AppColors.darkErrorContainer,
    onErrorContainer: AppColors.darkOnErrorContainer,
    background: AppColors.darkBackground,
    onBackground: AppColors.darkOnBackground,
    surface: AppColors.darkSurface,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    onSurface: AppColors.darkOnSurface,
    onSurfaceVariant: AppColors.darkOnSurfaceVariant,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,
    success: AppColors.darkSuccess,
    successContainer: AppColors.darkSuccessContainer,
    onSuccessContainer: AppColors.darkOnSuccessContainer,
    warning: AppColors.darkWarning,
    warningContainer: AppColors.darkWarningContainer,
    onWarningContainer: AppColors.darkOnWarningContainer,
    lavenderContainer: AppColors.darkLavenderContainer,
    onLavenderContainer: AppColors.darkOnLavenderContainer,
    appBarBackground: AppColors.darkPrimaryContainer,
    appBarForeground: AppColors.darkOnPrimaryContainer,
  );
}
