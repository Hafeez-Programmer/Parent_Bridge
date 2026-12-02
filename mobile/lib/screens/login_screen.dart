import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../utils/password_validator.dart';
import '../widgets/pb_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'nadia@mail.com');
  final _passwordController = TextEditingController();
  bool _touchedPassword = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() => _touchedPassword = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final state = AppStateScope.of(context);
    final ok = await state.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted || !ok) return;

    if (state.children.isEmpty) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.linkChild);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.main);
    }
  }

  Future<void> _handleForgotPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email address first.')),
      );
      return;
    }

    try {
      await AppStateScope.of(context).sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password reset link sent to $email.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not send reset email: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final colors = AppColors.of(context);
    final headerBg =
        colors.isDark ? colors.surfaceContainerLow : colors.primary;
    final headerFg = colors.isDark ? colors.onSurface : colors.onPrimary;
    final headerSubtle = headerFg.withValues(alpha: 0.85);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Rounded-bottom Hero Header matching Stitch 1. Login
            Container(
              decoration: BoxDecoration(
                color: headerBg,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppRadii.lg),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.md),
                                ),
                                child: Icon(
                                  Icons.school,
                                  size: 20,
                                  color: colors.isDark
                                      ? colors.primary
                                      : AppColors.lightPrimary,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Flexible(
                                child: Text(
                                  'ParentBridge',
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleLg(color: headerFg),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm + 2,
                                vertical: AppSpacing.xs,
                              ),
                              decoration: BoxDecoration(
                                color: headerFg.withValues(alpha: 0.16),
                                borderRadius:
                                    BorderRadius.circular(AppRadii.full),
                              ),
                              child: Text(
                                'Parent App',
                                style: AppTypography.labelSm(color: headerFg),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            IconButton(
                              onPressed: state.toggleTheme,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              visualDensity: VisualDensity.compact,
                              tooltip: state.isDarkMode
                                  ? 'Switch to light mode'
                                  : 'Switch to dark mode',
                              icon: Icon(
                                state.isDarkMode
                                    ? Icons.light_mode_outlined
                                    : Icons.dark_mode_outlined,
                                color: headerFg,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Welcome back',
                      style: AppTypography.displayMdMobile(color: headerFg),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Sign in to follow attendance, exam results, and school updates.',
                      style: AppTypography.bodyMd(color: headerSubtle),
                    ),
                  ],
                ),
              ),
            ),

            // Form & Bottom Card
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.sessionExpired) ...[
                        PbCard(
                          backgroundColor: colors.warningContainer,
                          borderColor: colors.warning,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            'Session timed out after 30 minutes of inactivity. Please sign in again.',
                            style: AppTypography.bodyMd(
                              color: colors.onWarningContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ] else if (state.errorMessage != null) ...[
                        PbCard(
                          backgroundColor: colors.errorContainer,
                          borderColor: colors.error,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            state.errorMessage!,
                            style: AppTypography.bodyMd(
                              color: colors.onErrorContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      PbCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              PbInputField(
                                label: 'Email',
                                controller: _emailController,
                                hintText: 'parent@school.edu',
                                leadingIcon: Icons.mail_outline,
                                keyboardType: TextInputType.emailAddress,
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Enter your email address';
                                  }
                                  if (!v.contains('@')) {
                                    return 'Enter a valid email address';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: AppSpacing.md),
                              PbInputField(
                                label: 'Password',
                                controller: _passwordController,
                                hintText: 'Enter your password',
                                leadingIcon: Icons.lock_outline,
                                obscureText: true,
                                trailingLabel: GestureDetector(
                                  onTap: _handleForgotPassword,
                                  child: Text(
                                    'Forgot password?',
                                    style: AppTypography.labelMd(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                                onChanged: (_) {
                                  if (!_touchedPassword) {
                                    setState(() => _touchedPassword = true);
                                  } else {
                                    setState(() {});
                                  }
                                },
                                validator: (v) =>
                                    validatePassword(v ?? '').firstError,
                              ),
                              if (_touchedPassword) ...[
                                const SizedBox(height: AppSpacing.sm),
                                _PasswordChecklist(
                                  password: _passwordController.text,
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              SizedBox(
                                height: 48,
                                child: ElevatedButton(
                                  onPressed:
                                      state.isLoading ? null : _handleLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colors.isDark
                                        ? colors.primaryContainer
                                        : colors.primary,
                                    foregroundColor: colors.isDark
                                        ? colors.onPrimaryContainer
                                        : colors.onPrimary,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.md,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(AppRadii.lg),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          state.isLoading
                                              ? 'Signing in...'
                                              : 'Sign in to ParentBridge',
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.labelLg(
                                            color: colors.isDark
                                                ? colors.onPrimaryContainer
                                                : colors.onPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Icon(
                                        Icons.arrow_forward,
                                        size: 18,
                                        color: colors.isDark
                                            ? colors.onPrimaryContainer
                                            : colors.onPrimary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      // Bottom First Time Here Card
                      PbCard(
                        backgroundColor: colors.surfaceContainerLow,
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'First time here?',
                                    style: AppTypography.labelLg(
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Connect with your school code',
                                    style: AppTypography.labelSm(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            TextButton.icon(
                              onPressed: () {
                                if (!state.hasSession) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Sign in first, then enter your school link code.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.linkChild);
                              },
                              style: TextButton.styleFrom(
                                backgroundColor: colors.secondaryContainer,
                                foregroundColor: colors.onSecondaryContainer,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.full),
                                ),
                              ),
                              icon: const Icon(Icons.person_add, size: 16),
                              label: Text(
                                'Link child',
                                style: AppTypography.labelMd(
                                  color: colors.onSecondaryContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordChecklist extends StatelessWidget {
  const _PasswordChecklist({required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final checks = validatePassword(password).checks;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: checks.map((entry) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              entry.met ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 14,
              color: entry.met ? colors.success : colors.outline,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                entry.label,
                style: AppTypography.labelSm(
                  color: entry.met ? colors.success : colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
