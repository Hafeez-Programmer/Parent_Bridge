import 'package:flutter/material.dart';
import '../models/parent_bridge_models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class ResultDetailScreen extends StatelessWidget {
  const ResultDetailScreen({super.key, required this.exam});

  final ExamResult exam;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final child = AppStateScope.of(context).activeChild;
    final heroBg = colors.isDark ? colors.primaryContainer : colors.primary;
    final heroFg = colors.isDark ? colors.onPrimaryContainer : colors.onPrimary;

    return Scaffold(
      appBar: PbAppBar(title: exam.title, showBackButton: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Total Score Hero Banner
            PbCard(
              backgroundColor: heroBg,
              borderColor: heroBg,
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (child != null) ...[
                          Text(
                            '${child.name} · ${child.className}',
                            style: AppTypography.labelSm(
                              color: heroFg.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                        ],
                        Text(
                          '${exam.totalObtained} / ${exam.totalMax}',
                          style: AppTypography.headlineLg(
                            color: heroFg,
                            tabular: true,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${exam.percentage.toStringAsFixed(1)}% overall score',
                          style: AppTypography.bodyMd(
                            color: heroFg.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Grade',
                          style: AppTypography.labelSm(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          exam.grade,
                          style: AppTypography.headlineMd(
                            color: colors.isDark
                                ? colors.primary
                                : AppColors.lightPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Subject Bar Chart
            PbCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Subject performance',
                    style: AppTypography.titleLg(color: colors.onSurface),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...List.generate(exam.subjects.length, (idx) {
                    final subj = exam.subjects[idx];
                    final barColor =
                        idx.isEven ? colors.secondary : colors.primary;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 60,
                            child: Text(
                              subj.shortName,
                              style: AppTypography.labelMd(
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.full),
                              child: LinearProgressIndicator(
                                value: subj.ratio.clamp(0.0, 1.0),
                                minHeight: 12,
                                backgroundColor: colors.isDark
                                    ? colors.surfaceContainer
                                    : colors.surfaceContainerLow,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(barColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          SizedBox(
                            width: 36,
                            child: Text(
                              '${subj.obtained}',
                              textAlign: TextAlign.right,
                              style: AppTypography.labelLg(
                                color: colors.onSurface,
                                tabular: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: PbButton(
                    label: 'Download',
                    icon: Icons.download,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${exam.title} report card saved.'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: PbButton(
                    label: 'Share',
                    icon: Icons.share,
                    variant: PbButtonVariant.secondary,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Report summary ready to share.'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
