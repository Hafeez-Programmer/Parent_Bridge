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

    return RefreshIndicator(
      onRefresh: state.refreshDashboard,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Filter Row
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
                  items: ['All subjects', ...exam.subjects.map((s) => s.subject)],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedSubject = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Subject List
          ...subjects.map(
            (subj) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PbCard(
                onTap: () => Navigator.of(context).pushNamed(
                  AppRoutes.resultDetail,
                  arguments: exam,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      subj.subject,
                      style: AppTypography.titleMd(color: colors.onSurface),
                    ),
                    Text(
                      '${subj.obtained}/${subj.total}',
                      style: AppTypography.labelLg(
                        color: colors.onSurface,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          // Total Summary Card
          PbCard(
            backgroundColor: colors.primaryContainer,
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.resultDetail,
              arguments: exam,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total ${exam.totalObtained}/${exam.totalMax} · Grade ${exam.grade}',
                        style: AppTypography.titleMd(
                          color: colors.onPrimaryContainer,
                          tabular: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Tap for breakdown & report',
                        style: AppTypography.labelSm(
                          color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: colors.onPrimaryContainer),
              ],
            ),
          ),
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
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadii.base),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          dropdownColor: colors.surface,
          style: AppTypography.labelMd(color: colors.onSurface),
          items: items
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
