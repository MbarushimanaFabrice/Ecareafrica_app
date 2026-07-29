import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/section_scaffold.dart';

/// Reports module — term report cards with per-subject grades & remarks.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const report = SchoolSeedData.reportCard;
    const past = SchoolSeedData.pastReports;

    return SectionScaffold(
      title: 'Reports',
      subtitle: report.term,
      icon: Icons.assessment_rounded,
      accent: AppColors.modReports,
      headerContent: _summaryCard(report),
      actions: [
        Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.download_rounded, color: AppColors.white),
            tooltip: 'Download PDF',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('PDF download coming soon')),
            ),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Subject Grades'),
          const SizedBox(height: 10),
          for (var i = 0; i < report.grades.length; i++) ...[
            _GradeTile(grade: report.grades[i])
                .animate(delay: (i * 55).ms)
                .fadeIn(duration: 280.ms)
                .slideX(begin: 0.05, end: 0),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          _remarkCard(report.teacherRemark)
              .animate(delay: 300.ms)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 20),
          _label('Previous Terms'),
          const SizedBox(height: 10),
          for (final r in past) ...[
            _PastReportTile(report: r),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _summaryCard(ReportCard r) {
    Widget stat(String label, String value) => Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            Text(label,
                style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.8),
                    fontSize: 11.5)),
          ],
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          stat('Average', '${r.overallAverage.toStringAsFixed(1)}%'),
          _divider(),
          stat('Position', '${r.classPosition}/${r.classSize}'),
          _divider(),
          stat('Subjects', '${r.grades.length}'),
        ],
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 38,
        color: AppColors.white.withValues(alpha: 0.2),
      );

  Widget _remarkCard(String remark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.format_quote_rounded,
                  color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text("Class Teacher's Remark",
                  style: TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700)),
            ],
          ),          const SizedBox(height: 8),
          Text(remark,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 13.5, height: 1.5)),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(
        color: AppColors.primaryDark,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ));
}

class _GradeTile extends StatelessWidget {
  final SubjectGrade grade;
  const _GradeTile({required this.grade});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppGradients.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: grade.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(grade.grade,
                  style: TextStyle(
                      color: grade.color,
                      fontSize: 17,
                      fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(grade.subject,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: grade.score / 100,
                    minHeight: 6,
                    backgroundColor: AppColors.background,
                    valueColor: AlwaysStoppedAnimation(grade.color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${grade.score.toStringAsFixed(0)}%',
                  style: TextStyle(
                      color: grade.color,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
              Text(grade.remark,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 11.5)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PastReportTile extends StatelessWidget {
  final ReportCard report;
  const _PastReportTile({required this.report});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppGradients.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.modReports.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.description_rounded,
                color: AppColors.modReports),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(report.term,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700)),
                Text(
                    'Avg ${report.overallAverage.toStringAsFixed(1)}% • Position ${report.classPosition}/${report.classSize}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12.5)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded,
                color: AppColors.textHint, size: 20),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('PDF download coming soon')),
            ),
          ),
        ],
      ),
    );
  }
}
