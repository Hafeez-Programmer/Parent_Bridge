import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  int _selectedFilter = 0; // 0 = All, 1 = Unread, 2 = Active Class

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final colors = AppColors.of(context);
    final all = state.announcements;
    final unreadCount = all.where((a) => a.unread).length;
    final activeClass = state.activeChild?.className;

    final filtered = switch (_selectedFilter) {
      1 => all.where((a) => a.unread).toList(),
      2 when activeClass != null => all
          .where(
            (a) =>
                a.audience.toLowerCase().contains(activeClass.toLowerCase()),
          )
          .toList(),
      _ => all,
    };

    return RefreshIndicator(
      onRefresh: state.refreshDashboard,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _selectedFilter == 0,
                  onTap: () => setState(() => _selectedFilter = 0),
                ),
                const SizedBox(width: AppSpacing.sm),
                _FilterChip(
                  label: 'Unread ($unreadCount)',
                  selected: _selectedFilter == 1,
                  onTap: () => setState(() => _selectedFilter = 1),
                ),
                if (activeClass != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(
                    label: activeClass,
                    selected: _selectedFilter == 2,
                    onTap: () => setState(() => _selectedFilter = 2),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          if (filtered.isEmpty)
            PbCard(
              child: Text(
                all.isEmpty
                    ? 'No announcements yet.'
                    : 'No announcements match this filter.',
                style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
              ),
            )
          else
            ...List.generate(filtered.length, (index) {
              final item = filtered[index];
              final (tileBg, tileFg, icon) = switch (index % 4) {
                0 => (
                    colors.secondaryContainer,
                    colors.onSecondaryContainer,
                    Icons.emoji_events,
                  ),
                1 => (
                    colors.primaryContainer,
                    colors.onPrimaryContainer,
                    Icons.calculate,
                  ),
                2 => (
                    colors.lavenderContainer,
                    colors.onLavenderContainer,
                    Icons.ac_unit,
                  ),
                _ => (
                    colors.tertiaryContainer,
                    colors.onTertiaryContainer,
                    Icons.campaign,
                  ),
              };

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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bg = selected
        ? (colors.isDark ? colors.primaryContainer : colors.primary)
        : colors.surface;
    final fg = selected
        ? (colors.isDark ? colors.onPrimaryContainer : colors.onPrimary)
        : colors.onSurfaceVariant;

    return Material(
      color: bg,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs + 2,
          ),
          child: Text(
            label,
            style: AppTypography.labelMd(color: fg),
          ),
        ),
      ),
    );
  }
}
