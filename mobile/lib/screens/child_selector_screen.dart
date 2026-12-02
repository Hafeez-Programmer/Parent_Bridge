import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class ChildSelectorScreen extends StatelessWidget {
  const ChildSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final colors = AppColors.of(context);
    final children = state.children;

    return Scaffold(
      appBar: const PbAppBar(title: 'My Children', showBackButton: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              'Select a student profile to view attendance and results.',
              style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            ...List.generate(children.length, (index) {
              final child = children[index];
              final isSelected = index == state.selectedChildIndex;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PbCard(
                  backgroundColor:
                      isSelected ? colors.primaryContainer : colors.surface,
                  borderColor:
                      isSelected ? colors.primary : colors.outlineVariant,
                  borderWidth: isSelected ? 2 : 1,
                  onTap: () {
                    state.selectChild(index);
                    Navigator.of(context).pop();
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (colors.isDark
                                  ? colors.surface
                                  : colors.primary)
                              : colors.secondaryContainer,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? null
                              : Border.all(color: colors.outlineVariant),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          child.initial,
                          style: AppTypography.headlineMd(
                            color: isSelected
                                ? (colors.isDark
                                    ? colors.primary
                                    : colors.onPrimary)
                                : colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    child.name,
                                    style: AppTypography.titleMd(
                                      color: isSelected
                                          ? colors.onPrimaryContainer
                                          : colors.onSurface,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: AppSpacing.xs),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.isDark
                                          ? colors.surface
                                          : colors.primary,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.full,
                                      ),
                                    ),
                                    child: Text(
                                      'Active',
                                      style: AppTypography.labelSm(
                                        color: colors.isDark
                                            ? colors.primary
                                            : colors.onPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${child.className} · Roll ${child.rollNumber}',
                              style: AppTypography.labelMd(
                                color: isSelected
                                    ? colors.onPrimaryContainer
                                        .withValues(alpha: 0.85)
                                    : colors.onSurfaceVariant,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isSelected ? Icons.check_circle : Icons.chevron_right,
                        color: isSelected
                            ? (colors.isDark
                                ? colors.onPrimaryContainer
                                : colors.primary)
                            : colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.linkChild),
                style: OutlinedButton.styleFrom(
                  backgroundColor: colors.surface,
                  foregroundColor: colors.primary,
                  side: BorderSide(color: colors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                  ),
                ),
                icon: const Icon(Icons.person_add),
                label: Text(
                  'Link another child',
                  style: AppTypography.labelLg(color: colors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
