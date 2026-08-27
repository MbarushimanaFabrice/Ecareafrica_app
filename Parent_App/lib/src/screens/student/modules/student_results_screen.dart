import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';

/// Student Results — exam/assessment scores grouped by assessment, with an
/// overall average summary at the top.
class StudentResultsScreen extends StatelessWidget {
  const StudentResultsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final results = SchoolSeedData.results;
    final avg = results.isEmpty
        ? 0.0
        : results.map((r) => r.percent).reduce((a, b) => a + b) /
            results.length;

    // Group by assessment name, preserving order.
    final grouped = <String, List<ExamResult>>{};
    for (final r in results) {
      grouped.putIfAbsent(r.assessment, () => []).add(r);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('My Results',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _averageCard(avg, results.length)
              .animate()
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 20),
          for (final entry in grouped.entries) ...[
            _AssessmentGroup(name: entry.key, results: entry.value)
                .animate(delay: 80.ms)
                .fadeIn(duration: 300.ms),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _averageCard(double avg, int count) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppGradients.accent(AppColors.modResults),
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppGradients.softShadow,
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('OVERALL AVERAGE',
                  style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.85),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1)),
              const SizedBox(height: 6),
              Text('${avg.toStringAsFixed(1)}%',
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800)),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text('$count',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800)),
                Text('results',
                    style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.85),
                        fontSize: 11.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AssessmentGroup extends StatelessWidget {
  final String name;
  final List<ExamResult> results;

  const _AssessmentGroup({required this.name, required this.results});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d, yyyy');
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppGradients.softShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.assignment_turned_in_rounded,
                    color: AppColors.modResults, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(name,
                      style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800)),
                ),
                Text(fmt.format(results.first.date),
                    style: const TextStyle(
                        color: AppColors.textHint, fontSize: 11.5)),
              ],
            ),
          ),
          for (var i = 0; i < results.length; i++) ...[
            const Divider(height: 1, indent: 16, endIndent: 16,
                color: Color(0xFFEDF1F7)),
            _ResultRow(result: results[i]),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final ExamResult result;
  const _ResultRow({required this.result});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.subject,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: result.percent / 100,
                    minHeight: 6,
                    backgroundColor: AppColors.background,
                    valueColor: AlwaysStoppedAnimation(result.color),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '${result.score.toStringAsFixed(0)}/${result.maxScore.toStringAsFixed(0)}',
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(width: 12),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: result.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(result.grade,
                  style: TextStyle(
                      color: result.color,
                      fontSize: 14,
                      fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}
