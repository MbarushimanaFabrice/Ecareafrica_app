import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/attendance_models.dart';
import '../../../services/attendance_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

/// History tab — detailed absence/late history with term filter and
/// summary stat cards, matching the stitch "detailed_reports" design.
class AttendanceHistoryScreen extends StatefulWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  int _segment = 0; // 0 = This Term, 1 = Academic Year

  @override
  Widget build(BuildContext context) {
    const summary = AttendanceSeedData.summary;
    final records = AttendanceSeedData.detailedHistory;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AttendanceAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const Text(
            'Detailed History',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Review all absences and lates for the current period.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 16),
          _buildSegmentedControl(),
          const SizedBox(height: 16),
          _buildStatCard(
            icon: Icons.error_outline_rounded,
            iconColor: AppColors.error,
            label: 'Total Absences',
            value: summary.absences.toString().padLeft(2, '0'),
            footer: TextSpan(
              children: [
                TextSpan(
                  text: '${summary.unexcusedAbsences} Unexcused ',
                  style: const TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: 'this month'),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 12),
          _buildStatCard(
            icon: Icons.schedule_rounded,
            iconColor: AppColors.warning,
            label: 'Total Lates',
            value: summary.lates.toString().padLeft(2, '0'),
            footer: TextSpan(
              children: [
                TextSpan(
                  text: 'Average ${summary.averageLateMinutes} min ',
                  style: const TextStyle(
                      color: AppColors.warning, fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: 'delayed'),
              ],
            ),
          ).animate(delay: 80.ms).fadeIn(duration: 300.ms),
          const SizedBox(height: 12),
          _buildStatCard(
            icon: Icons.bar_chart_rounded,
            iconColor: AppColors.primary,
            label: 'Attendance Rate',
            value: '${summary.attendanceRate}%',
            footer: TextSpan(
              children: [
                TextSpan(
                  text: '↑ ${summary.rateChangeFromLastTerm}% ',
                  style: const TextStyle(
                      color: AppColors.success, fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: 'from last term'),
              ],
            ),
          ).animate(delay: 160.ms).fadeIn(duration: 300.ms),
          const SizedBox(height: 20),
          for (var i = 0; i < records.length; i++) ...[
            _HistoryTile(record: records[i])
                .animate(delay: (240 + i * 60).ms)
                .fadeIn(duration: 300.ms)
                .slideY(begin: 0.04, end: 0),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          _buildDownloadButton(),
        ],
      ),
    );
  }

  // ── Term segmented control ───────────────────────────────────────────

  Widget _buildSegmentedControl() {
    Widget seg(int index, String label) {
      final active = _segment == index;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _segment = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? AppColors.primaryDark : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: active ? AppColors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE7ECF4),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [seg(0, 'This Term'), seg(1, 'Academic Year')],
      ),
    );
  }

  // ── Summary stat card ────────────────────────────────────────────────

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required TextSpan footer,
  }) {
    return AttendanceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(
            footer,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ── CSV download stub ────────────────────────────────────────────────

  Widget _buildDownloadButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primarySurface,
          foregroundColor: AppColors.primaryDark,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV export coming soon')),
        ),
        icon: const Icon(Icons.download_rounded),
        label: const Text(
          'Download Detailed CSV Report',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }
}

/// A single absence/late history entry card.
class _HistoryTile extends StatelessWidget {
  final AttendanceRecord record;

  const _HistoryTile({required this.record});

  @override
  Widget build(BuildContext context) {
    return AttendanceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date block
              Container(
                width: 54,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('MMM').format(record.date).toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      '${record.date.day}',
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusChip(status: record.status),
                    const SizedBox(height: 6),
                    Text(
                      record.reason ?? record.status.label,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (record.detail != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        record.detail!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.primarySurface,
                  foregroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _showNotes(context),
                icon: const Icon(Icons.description_outlined, size: 18),
                label: const Text('View Notes',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.more_vert_rounded,
                    color: AppColors.textSecondary),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showNotes(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusChip(status: record.status),
                const SizedBox(width: 10),
                Text(
                  DateFormat('EEEE, MMM d').format(record.date),
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              record.reason ?? 'Attendance Note',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              record.note ?? record.detail ?? 'No additional notes recorded.',
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
