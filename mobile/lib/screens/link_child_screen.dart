import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class LinkChildScreen extends StatefulWidget {
  const LinkChildScreen({super.key});

  @override
  State<LinkChildScreen> createState() => _LinkChildScreenState();
}

class _LinkChildScreenState extends State<LinkChildScreen> {
  final _formKey = GlobalKey<FormState>();
  final _linkCodeController = TextEditingController();
  final _rollController = TextEditingController();

  @override
  void dispose() {
    _linkCodeController.dispose();
    _rollController.dispose();
    super.dispose();
  }

  Future<void> _handleLinkChild() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final state = AppStateScope.of(context);
    final ok = await state.linkChild(
      linkCode: _linkCodeController.text,
      rollNumber: _rollController.text,
    );

    if (!mounted || !ok) return;

    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.main,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      appBar: const PbAppBar(title: 'Link Your Child', showBackButton: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // School Link Code Banner
              PbCard(
                backgroundColor: colors.primaryContainer,
                borderColor: colors.primaryContainer,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: colors.isDark
                            ? colors.surface
                            : colors.primary,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                      ),
                      child: Icon(
                        Icons.qr_code_2,
                        size: 24,
                        color: colors.isDark
                            ? colors.primary
                            : colors.onPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'School Link Code',
                            style: AppTypography.titleMd(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Enter the code given by your school office.',
                            style: AppTypography.bodyMd(
                              color: colors.onPrimaryContainer
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              if (state.errorMessage != null) ...[
                PbCard(
                  backgroundColor: colors.errorContainer,
                  borderColor: colors.error,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    state.errorMessage!,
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
                        label: 'Link code',
                        controller: _linkCodeController,
                        hintText: 'e.g. K7P2M9QX',
                        helperText: '8-character school link code',
                        textCapitalization: TextCapitalization.characters,
                        mono: true,
                        validator: (v) => (v == null || v.trim().length < 4)
                            ? 'Enter a valid link code'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PbInputField(
                        label: "Child's roll number",
                        controller: _rollController,
                        hintText: 'e.g. 01',
                        helperText: 'Numeric roll number assigned by the school',
                        keyboardType: TextInputType.text,
                        mono: true,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter roll number'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      PbButton(
                        label: state.isLoading ? 'Linking...' : 'Link Child',
                        icon: Icons.link,
                        onPressed: state.isLoading ? null : _handleLinkChild,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Help Banner
              PbCard(
                backgroundColor: colors.warningContainer,
                borderColor: colors.outlineVariant,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: colors.warning,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.help_outline,
                        size: 18,
                        color: colors.isDark
                            ? colors.surface
                            : AppColors.onWarning,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Code not working?',
                            style: AppTypography.labelLg(
                              color: colors.onWarningContainer,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Contact the school office to request a fresh parent link code.',
                            style: AppTypography.bodyMd(
                              color: colors.onWarningContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
