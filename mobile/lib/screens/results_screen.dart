import 'package:flutter/material.dart';
import '../navigation/app_router.dart';
import '../state/app_state_scope.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/pb_widgets.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  String _selectedTerm = 'Mid-Term';
  String _selectedSubject = 'All subjects';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final colors = AppColors.of(context);
    final child = state.activeChild;

    if (child == null) {
      return Center(
        child: Text(
          'Link a child to view results.',
          style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
        ),
      );
    }

    if (child.exams.isEmpty) {
      return RefreshIndicator(
        onRefresh: state.refreshDashboard,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            PbCard(
              child: Text(
                'No published exam results yet for ${child.name}.',
                style: AppTypography.bodyMd(color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      );
    }

    final exam = child.exams.firstWhere(
      (e) => e.term == _selectedTerm,
      orElse: () => child.exams.first,
    );

    final subjects = _selectedSubject == 'All subjects'
        ? exam.subjects
        : exam.subjects.where((s) => s.subject == _selectedSubject).toList();

    final heroBg = colors.isDark ? colors.primaryContainer : colors.primary;
    final heroFg = colors.isDark ? colors.onPrimaryContainer : colors.onPrimary;

    return RefreshIndicator(
      onRefresh: state.refreshDashboard,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Filter Pill Row
          Row(
            children: [
              Expanded(
                child: _FilterDropdown(
                  value: exam.term,
                  items: child.exams.map((e) => e.term).toSet().toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedTerm = val);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _FilterDropdown(
                  value: _selectedSubject,
                  items: [
                    'All subjects',
                    ...exam.subjects.map((s) => s.subject),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedSubject = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Total Summary Hero Card
          PbCard(
            backgroundColor: heroBg,
            borderColor: heroBg,
            padding: const EdgeInsets.all(AppSpacing.md),
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.resultDetail,
              arguments: exam,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${exam.term} Aggregate',
                        style: AppTypography.labelSm(
                          color: heroFg.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${exam.totalObtained} / ${exam.totalMax} · ${exam.percentage.toStringAsFixed(1)}%',
                        style: AppTypography.headlineMd(
                          color: heroFg,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + 2,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: Text(
                        'Grade ${exam.grade}',
                        style: AppTypography.labelMd(
                          color: colors.isDark
                              ? colors.primary
                              : AppColors.lightPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(Icons.chevron_right, color: heroFg),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Subject Score Cards with Progress Bars
          ...List.generate(subjects.length, (idx) {
            final subj = subjects[idx];
            final accent = idx.isEven ? colors.secondary : colors.primary;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PbCard(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.resultDetail,
                  arguments: exam,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          subj.subject,
                          style: AppTypography.titleMd(color: colors.onSurface),
                        ),
                        Text(
                          '${subj.obtained}/${subj.total}',
                          style: AppTypography.labelLg(
                            color: accent,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      child: LinearProgressIndicator(
                        value: subj.ratio.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: colors.isDark
                            ? colors.surfaceContainer
                            : colors.surfaceContainerLow,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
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

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final safeValue = items.contains(value) ? value : items.first;
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.full),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue,
          isExpanded: true,
          dropdownColor: colors.surface,
          icon: Icon(Icons.expand_more, color: colors.onSurfaceVariant),
          style: AppTypography.labelMd(color: colors.onSurface),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(item, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
