import 'package:flutter/material.dart';
import '../models/parent_bridge_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class AnnouncementDetailScreen extends StatelessWidget {
  const AnnouncementDetailScreen({super.key, required this.announcement});

  final Announcement announcement;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      appBar: const PbAppBar(title: 'Announcement', showBackButton: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            PbCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      PbBadge(
                        label: announcement.audience,
                        tone: PbBadgeTone.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          announcement.postedAt,
                          style: AppTypography.labelSm(
                            color: colors.onSurfaceVariant,
                            tabular: true,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    announcement.title,
                    style: AppTypography.headlineMd(color: colors.onSurface),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < announcement.paragraphs.length; i++) ...[
                    Text(
                      announcement.paragraphs[i],
                      style: i == 0
                          ? AppTypography.bodyLg(color: colors.onSurface)
                          : AppTypography.bodyMd(
                              color: colors.onSurfaceVariant,
                            ),
                    ),
                    if (i < announcement.paragraphs.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PbCard(
              backgroundColor: colors.surfaceContainerLow,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + 4,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Posted by: ${announcement.postedBy}',
                        style: AppTypography.labelMd(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Official',
                    style: AppTypography.labelSm(color: colors.secondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
