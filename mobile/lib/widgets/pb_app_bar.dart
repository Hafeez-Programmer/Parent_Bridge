import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Standardized 56px sticky top app bar matching DESIGN.md.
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
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final appState = showThemeToggle ? AppStateScope.of(context) : null;

    final actions = <Widget>[
      if (showThemeToggle && appState != null)
        IconButton(
          icon: Icon(
            appState.isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          tooltip: appState.isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
          onPressed: appState.toggleTheme,
        ),
      if (onSettingsPressed != null)
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          tooltip: 'Settings',
          onPressed: onSettingsPressed,
        ),
      if (showThemeToggle || onSettingsPressed != null) const SizedBox(width: 4),
    ];

    return AppBar(
      backgroundColor: colors.appBarBackground,
      foregroundColor: colors.appBarForeground,
      elevation: 0,
      toolbarHeight: 56,
      centerTitle: centerTitle,
      automaticallyImplyLeading: false,
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      title: Text(
        title,
        style: AppTypography.titleLg(color: colors.appBarForeground),
      ),
      actions: actions.isEmpty ? null : actions,
    );
  }
}
