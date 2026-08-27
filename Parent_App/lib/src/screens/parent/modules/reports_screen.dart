import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/app_models.dart';
import '../../../models/user_context.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/section_scaffold.dart';

/// Reports module — published term report cards fetched from the backend.
///
/// Only report cards for terms where the school has published results are
/// shown; the API never returns unpublished data.
class ReportsScreen extends StatefulWidget {
  final ChildInfo child;

  const ReportsScreen({super.key, required this.child});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  List<PublishedReportCard> _reports = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.getChildReports(widget.child.studentId);
      final data = res.data['data'] as Map<String, dynamic>? ?? {};
      setState(() {
        _reports = ReportsResponse.fromJson(data).reports;
      });
    } catch (e) {
      setState(() => _error = 'Failed to load reports. Pull to retry.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionScaffold(
      title: 'Reports',
      subtitle: '${widget.child.fullName}',
      icon: Icons.assessment_rounded,
      accent: AppColors.modReports,
      child: RefreshIndicator(
        onRefresh: _loadReports,
        color: AppColors.modReports,
        child: _loading
            ? const SizedBox(
                height: 300,
                child: Center(child: CircularProgressIndicator()),
              )
            : _error != null
                ? SizedBox(
                    height: 300,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(_error!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                      ),
                    ),
                  )
                : _reports.isEmpty
                    ? SizedBox(
                        height: 300,
                        child: ListView(
                          children: const [
                            SizedBox(height: 60),
                            Icon(Icons.description_outlined,
                                size: 64, color: AppColors.textHint),
                            SizedBox(height: 16),
                            Center(
                              child: Text(
                                'No published reports yet',
                                style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            SizedBox(height: 6),
                            Center(
                              child: Text(
                                'Reports appear here once your school '
                                'publishes results.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color: AppColors.textHint, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          const SizedBox(height: 6),
                          for (var i = 0; i < _reports.length; i++) ...[
                            _ReportCardSection(report: _reports[i])
                                .animate(delay: (i * 60).ms)
                                .fadeIn(duration: 280.ms)
                                .slideY(begin: 0.06, end: 0),
                            const SizedBox(height: 14),
                          ],
                        ],
                      ),
      ),
    );
  }
}

class _ReportCardSection extends StatelessWidget {
  final PublishedReportCard report;

  const _ReportCardSection({required this.report});

  @override
  Widget build(BuildContext context) {
    final isCurrent = report.term.isCurrent;
    final subjects = report.subjects;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrent
              ? AppColors.modReports.withValues(alpha: 0.5)
              : AppColors.cardBorder,
        ),
        boxShadow: AppGradients.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isCurrent
                  ? AppColors.modReports.withValues(alpha: 0.08)
                  : AppColors.primarySurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.modReports.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.description_rounded,
                      color: AppColors.modReports, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(report.term.label,
                                style: const TextStyle(
                                    color: AppColors.primaryDark,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800)),
                          ),
                          if (isCurrent) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.modReports,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: const Text('CURRENT',
                                  style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4)),
                            ),
                          ],
                        ],
                      ),
                      if (subjects.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${subjects.length} subjects'
                          '${report.overallAverage != null ? ' • Avg ${report.overallAverage!.toStringAsFixed(1)}%' : ''}'
                          '${report.classPosition != null ? ' • Pos ${report.classPosition}' : ''}',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12.5),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (subjects.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'No published results for this term yet.',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13.5),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                children: [
                  for (var i = 0; i < subjects.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _GradeRow(grade: subjects[i]),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _GradeRow extends StatelessWidget {
  final ReportSubjectGrade grade;

  const _GradeRow({required this.grade});

  @override
  Widget build(BuildContext context) {
    final pct = grade.percentage;
    final pctLabel = grade.isAbsent
        ? 'ABS'
        : pct != null
            ? '${pct.round()}%'
            : '—';
    final color = grade.isAbsent
        ? AppColors.textHint
        : (pct ?? 0) >= 80
            ? const Color(0xFF22C55E)
            : (pct ?? 0) >= 65
                ? AppColors.modReports
                : (pct ?? 0) >= 50
                    ? const Color(0xFFF59E0B)
                    : const Color(0xFFEF4444);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(
            child: Text(
              grade.grade ?? '—',
              style: TextStyle(
                  color: color, fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(grade.subjectName,
                  style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700)),
              if (grade.comments != null && grade.comments!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(grade.comments!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(pctLabel,
            style: TextStyle(
                color: color, fontSize: 15, fontWeight: FontWeight.w800)),
      ],
    );
  }
}
