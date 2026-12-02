import 'package:flutter/material.dart';
import '../models/parent_bridge_models.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final colors = AppColors.of(context);
    final child = state.activeChild;

    if (child == null) {
      return Center(
        child: Text(
          'Link a child to view attendance.',
          style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: state.refreshDashboard,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Circular Progress Hero Card
          PbCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PbBadge(
                        label: 'Current Term',
                        tone: PbBadgeTone.primary,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        child.name,
                        style: AppTypography.headlineMd(color: colors.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${child.recentDays.length} school days recorded',
                        style: AppTypography.bodyMd(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: 96,
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 88,
                        height: 88,
                        child: CircularProgressIndicator(
                          value: (child.attendancePercent / 100).clamp(0.0, 1.0),
                          strokeWidth: 9,
                          strokeCap: StrokeCap.round,
                          backgroundColor: colors.surfaceContainer,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(colors.secondary),
                        ),
                      ),
                      Text(
                        '${child.attendancePercent}%',
                        style: AppTypography.headlineMd(
                          color: colors.onSurface,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 3-Column Tonal Breakdown
          Row(
            children: [
              Expanded(
                child: _BreakdownTile(
                  icon: Icons.check_circle,
                  count: child.presentCount,
                  label: 'Present',
                  backgroundColor: colors.successContainer,
                  textColor: colors.onSuccessContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _BreakdownTile(
                  icon: Icons.cancel,
                  count: child.absentCount,
                  label: 'Absent',
                  backgroundColor: colors.errorContainer,
                  textColor: colors.onErrorContainer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _BreakdownTile(
                  icon: Icons.schedule,
                  count: child.lateCount,
                  label: 'Late',
                  backgroundColor: colors.warningContainer,
                  textColor: colors.onWarningContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Recent Days
          Text(
            'Recent days',
            style: AppTypography.titleLg(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (child.recentDays.isEmpty)
            PbCard(
              child: Text(
                'No attendance records yet.',
                style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
              ),
            )
          else
            ...child.recentDays.map((day) {
              final (icon, tileBg, tileFg) = switch (day.status) {
                AttendanceStatus.present => (
                    Icons.check,
                    colors.successContainer,
                    colors.onSuccessContainer,
                  ),
                AttendanceStatus.absent => (
                    Icons.close,
                    colors.errorContainer,
                    colors.onErrorContainer,
                  ),
                AttendanceStatus.late => (
                    Icons.schedule,
                    colors.warningContainer,
                    colors.onWarningContainer,
                  ),
                AttendanceStatus.leave => (
                    Icons.event_note,
                    colors.primaryContainer,
                    colors.onPrimaryContainer,
                  ),
              };

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PbCard(
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: tileBg,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Icon(icon, size: 18, color: tileFg),
                      ),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(
                        child: Text(
                          day.dateLabel,
                          style: AppTypography.titleMd(
                            color: colors.onSurface,
                            tabular: day.tabular,
                          ),
                        ),
                      ),
                      PbBadge.attendance(day.status),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _BreakdownTile extends StatelessWidget {
  const _BreakdownTile({
    required this.icon,
    required this.count,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final IconData icon;
  final int count;
  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return PbCard(
      backgroundColor: backgroundColor,
      borderColor: colors.outlineVariant,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.md,
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: textColor),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$count',
            style: AppTypography.headlineMd(color: textColor, tabular: true),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.labelSm(color: textColor),
          ),
        ],
      ),
    );
  }
}
