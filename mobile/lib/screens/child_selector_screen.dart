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
                              ? colors.primary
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
                                ? colors.onPrimary
                                : colors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              child.name,
                              style: AppTypography.titleMd(
                                color: isSelected
                                    ? colors.onPrimaryContainer
                                    : colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${child.className} · Roll ${child.rollNumber}',
                              style: AppTypography.labelMd(
                                color: isSelected
                                    ? colors.onPrimaryContainer.withValues(alpha: 0.8)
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
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppSpacing.sm),
            PbButton(
              label: 'Link another child',
              icon: Icons.person_add,
              variant: PbButtonVariant.secondary,
              onPressed: () => Navigator.of(context).pushNamed(AppRoutes.linkChild),
            ),
          ],
        ),
      ),
    );
  }
}
