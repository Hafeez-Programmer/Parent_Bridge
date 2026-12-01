import 'package:flutter/material.dart';
import '../models/parent_bridge_models.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';

enum PbBadgeTone { success, warning, error, primary, secondary }

class PbBadge extends StatelessWidget {
  const PbBadge({
    super.key,
    required this.label,
    this.tone = PbBadgeTone.primary,
  });

  factory PbBadge.attendance(AttendanceStatus? status) {
    switch (status) {
      case AttendanceStatus.present:
        return const PbBadge(label: 'Present', tone: PbBadgeTone.success);
      case AttendanceStatus.absent:
        return const PbBadge(label: 'Absent', tone: PbBadgeTone.error);
      case AttendanceStatus.late:
        return const PbBadge(label: 'Late', tone: PbBadgeTone.warning);
      case AttendanceStatus.leave:
        return const PbBadge(label: 'Leave', tone: PbBadgeTone.primary);
      case null:
        return const PbBadge(label: 'Not marked', tone: PbBadgeTone.primary);
    }
  }

  final String label;
  final PbBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (bg, fg) = switch (tone) {
      PbBadgeTone.success => (colors.successContainer, colors.onSuccessContainer),
      PbBadgeTone.warning => (colors.warningContainer, colors.onWarningContainer),
      PbBadgeTone.error => (colors.errorContainer, colors.onErrorContainer),
      PbBadgeTone.primary => (colors.primaryContainer, colors.onPrimaryContainer),
      PbBadgeTone.secondary => (
          colors.secondaryContainer,
          colors.onSecondaryContainer
        ),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + 2,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.full),
        ),
        child: Text(
          label,
          style: AppTypography.labelSm(color: fg),
        ),
      ),
    );
  }
}

class PbUnreadDot extends StatelessWidget {
  const PbUnreadDot({super.key, required this.unread});

  final bool unread;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: unread ? colors.secondary : colors.outlineVariant,
        shape: BoxShape.circle,
      ),
    );
  }
}
