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

    return Scaffold(
      appBar: const PbAppBar(
        title: 'ParentBridge',
        centerTitle: true,
        showThemeToggle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.primary, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'PB',
                        style: AppTypography.headlineLg(
                          color: colors.onPrimaryContainer,
                          tabular: false,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Parent Portal',
                    textAlign: TextAlign.center,
                    style: AppTypography.headlineMd(color: colors.onSurface),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Track attendance, exam results, and school notices.',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (state.errorMessage != null || state.sessionExpired) ...[
                    PbCard(
                      backgroundColor: colors.errorContainer,
                      borderColor: colors.error,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        state.errorMessage ??
                            'Session timed out after 30 minutes of inactivity. Please sign in again.',
                        style: AppTypography.bodyMd(color: colors.onErrorContainer),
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
                            hintText: 'parent@email.com',
                            leadingIcon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Enter your email' : null,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PbInputField(
                            label: 'Password',
                            controller: _passwordController,
                            hintText: 'Enter your password',
                            leadingIcon: Icons.lock_outline,
                            obscureText: true,
                            onChanged: (_) => setState(() => _touchedPassword = true),
                            validator: validatePasswordFormField,
                          ),
                          if (_touchedPassword) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _PasswordChecklist(
                              checks: validatePassword(_passwordController.text).checks,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          PbButton(
                            label: state.isLoading ? 'Signing in...' : 'Login',
                            onPressed: state.isLoading ? null : _handleLogin,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextButton(
                    onPressed: _handleForgotPassword,
                    child: Text(
                      'Forgot password?',
                      style: AppTypography.labelLg(color: colors.primary),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      if (!state.hasSession) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please login first, then link your child.'),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).pushNamed(AppRoutes.linkChild);
                    },
                    child: RichText(
                      text: TextSpan(
                        style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
                        children: [
                          const TextSpan(text: 'First time? '),
                          TextSpan(
                            text: 'Link your child',
                            style: AppTypography.labelLg(color: colors.secondary).copyWith(
                              decoration: TextDecoration.underline,
                              decorationColor: colors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordChecklist extends StatelessWidget {
  const _PasswordChecklist({required this.checks});

  final List<PasswordCheck> checks;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: checks
          .map(
            (check) => Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  Icon(
                    check.met ? Icons.check_circle_outline : Icons.cancel_outlined,
                    size: 16,
                    color: check.met ? colors.success : colors.error,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      check.label,
                      style: AppTypography.labelSm(
                        color: check.met ? colors.success : colors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
