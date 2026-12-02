import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

/// Standardized 64px sticky top app bar matching the redesigned Stitch screens.
class PbAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PbAppBar({
    super.key,
    required this.title,
    this.centerTitle = false,
    this.showBackButton = false,
    this.showThemeToggle = false,
    this.onSettingsPressed,
  });

  final String title;
  final bool centerTitle;
  final bool showBackButton;
  final bool showThemeToggle;
  final VoidCallback? onSettingsPressed;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final appState = showThemeToggle ? AppStateScope.of(context) : null;
    final brandBg = colors.isDark ? colors.primaryContainer : colors.primary;
    final brandFg = colors.isDark ? colors.onPrimaryContainer : colors.onPrimary;

    final actions = <Widget>[
      if (showThemeToggle && appState != null)
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.xs),
          child: _HeaderCircleAction(
            icon: appState.isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
            tooltip: appState.isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            onPressed: appState.toggleTheme,
          ),
        ),
      if (onSettingsPressed != null)
        Padding(
          padding: const EdgeInsets.only(right: AppSpacing.sm),
          child: _HeaderCircleAction(
            icon: Icons.settings_outlined,
            tooltip: 'Settings',
            onPressed: onSettingsPressed!,
          ),
        ),
    ];

    return AppBar(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: 64,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      shape: Border(
        bottom: BorderSide(color: colors.outlineVariant),
      ),
      leading: showBackButton
          ? IconButton(
              icon: Icon(Icons.arrow_back, color: colors.onSurface),
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      title: showBackButton
          ? Text(
              title,
              style: AppTypography.titleLg(color: colors.onSurface),
            )
          : Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: brandBg,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Icon(Icons.school, size: 20, color: brandFg),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  title,
                  style: AppTypography.titleLg(color: colors.onSurface),
                ),
              ],
            ),
      actions: actions.isEmpty ? null : actions,
    );
  }
}

class _HeaderCircleAction extends StatelessWidget {
  const _HeaderCircleAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bg = colors.isDark
        ? colors.surfaceContainer
        : colors.surfaceContainerLow;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
