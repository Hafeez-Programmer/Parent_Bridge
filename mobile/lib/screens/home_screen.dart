import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final colors = AppColors.of(context);
    final child = state.activeChild;
    final latestAnnouncements = state.announcements.take(2).toList();

    if (state.isLoading && child == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (child == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: PbCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.child_care, size: 48, color: colors.primary),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'No child linked yet',
                  style: AppTypography.titleLg(color: colors.onSurface),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Use the link code and roll number from your school to connect your child.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.md),
                PbButton(
                  label: 'Link your child',
                  icon: Icons.person_add,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.linkChild),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final heroBg = colors.isDark ? colors.primaryContainer : colors.primary;
    final heroFg = colors.isDark ? colors.onPrimaryContainer : colors.onPrimary;
    final latestExam = child.exams.isNotEmpty ? child.exams.first : null;

    return RefreshIndicator(
      onRefresh: state.refreshDashboard,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Solid Primary Child Switcher Card
          PbCard(
            backgroundColor: heroBg,
            borderColor: heroBg,
            padding: const EdgeInsets.all(AppSpacing.md),
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.childSelector),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    child.initial,
                    style: AppTypography.headlineMd(
                      color: colors.isDark
                          ? colors.primary
                          : AppColors.lightPrimary,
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
                        style: AppTypography.titleLg(color: heroFg),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${child.className} · Roll ${child.rollNumber}',
                        style: AppTypography.labelMd(
                          color: heroFg.withValues(alpha: 0.85),
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + 4,
                    vertical: AppSpacing.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: heroFg.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Switch',
                        style: AppTypography.labelMd(color: heroFg),
                      ),
                      const SizedBox(width: 2),
                      Icon(Icons.expand_more, size: 16, color: heroFg),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // 2-Column Bento KPI Cards
          Row(
            children: [
              Expanded(
                child: PbCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: () => onNavigateTab(1),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors.successContainer,
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: Icon(
                              Icons.check_circle,
                              size: 20,
                              color: colors.onSuccessContainer,
                            ),
                          ),
                          Icon(
                            Icons.arrow_outward,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        '${child.attendancePercent}%',
                        style: AppTypography.headlineLg(
                          color: colors.onSurface,
                          tabular: true,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Attendance',
                        style: AppTypography.labelMd(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: PbCard(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  onTap: () => onNavigateTab(2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: colors.lavenderContainer,
                              borderRadius: BorderRadius.circular(AppRadii.md),
                            ),
                            child: Icon(
                              Icons.school,
                              size: 20,
                              color: colors.onLavenderContainer,
                            ),
                          ),
                          Icon(
                            Icons.arrow_outward,
                            size: 18,
                            color: colors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        latestExam != null
                            ? '${latestExam.percentage.toStringAsFixed(0)}%'
                            : '--',
                        style: AppTypography.headlineLg(
                          color: colors.onSurface,
                          tabular: true,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        latestExam != null
                            ? 'Last result · ${latestExam.grade}'
                            : 'Last result · --',
                        style: AppTypography.labelMd(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Today's Attendance Status Card
          PbCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            onTap: () => onNavigateTab(1),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: colors.successContainer,
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: Icon(
                    Icons.event_available,
                    size: 20,
                    color: colors.onSuccessContainer,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's attendance",
                        style: AppTypography.titleMd(color: colors.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Daily status for ${child.name}',
                        style: AppTypography.labelSm(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PbBadge.attendance(child.todayStatus),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Recent Announcements Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent announcements',
                style: AppTypography.titleLg(color: colors.onSurface),
              ),
              TextButton(
                onPressed: () => onNavigateTab(3),
                child: Text(
                  'View all',
                  style: AppTypography.labelLg(color: colors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (latestAnnouncements.isEmpty)
            PbCard(
              child: Text(
                'No announcements yet.',
                style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
              ),
            )
          else
            ...List.generate(latestAnnouncements.length, (idx) {
              final item = latestAnnouncements[idx];
              final isPrimaryTone = idx.isOdd;
              final tileBg = isPrimaryTone
                  ? colors.primaryContainer
                  : colors.secondaryContainer;
              final tileFg = isPrimaryTone
                  ? colors.onPrimaryContainer
                  : colors.onSecondaryContainer;
              final icon = isPrimaryTone ? Icons.calendar_month : Icons.groups;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: PbCard(
                  onTap: () {
                    state.markAnnouncementRead(item.id);
                    Navigator.of(context).pushNamed(
                      AppRoutes.announcementDetail,
                      arguments: item,
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: tileBg,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Icon(icon, size: 20, color: tileFg),
                      ),
                      const SizedBox(width: AppSpacing.sm + 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (item.unread) ...[
                                  const PbUnreadDot(unread: true),
                                  const SizedBox(width: AppSpacing.xs),
                                ],
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: AppTypography.titleMd(
                                      color: colors.onSurface,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${item.audience} · ${item.timeLabel}',
                              style: AppTypography.labelSm(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        color: colors.onSurfaceVariant,
                      ),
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
