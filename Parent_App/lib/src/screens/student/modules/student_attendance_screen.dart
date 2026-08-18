import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/attendance_models.dart';
import '../../../services/attendance_seed_data.dart';
import '../../../theme/app_theme.dart';

/// Student Attendance — compact self-view: rate ring, streak, recent records.
class StudentAttendanceScreen extends StatelessWidget {
  const StudentAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const summary = AttendanceSeedData.summary;
    final history = AttendanceSeedData.detailedHistory;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('My Attendance',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _rateCard(summary).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _statsRow(summary).animate(delay: 80.ms).fadeIn(duration: 300.ms),
          const SizedBox(height: 20),
          const Text('Recent Records',
              style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 17,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          for (var i = 0; i < history.length; i++) ...[
            _RecordTile(record: history[i])
                .animate(delay: (120 + i * 55).ms)
                .fadeIn(duration: 280.ms),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _rateCard(AttendanceSummary s) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppGradients.softShadow,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 92,
            height: 92,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 92,
                  height: 92,
                  child: CircularProgressIndicator(
                    value: s.attendanceRate / 100,
                    strokeWidth: 9,
                    backgroundColor: AppColors.white.withValues(alpha: 0.25),
                    valueColor:
                        const AlwaysStoppedAnimation(Color(0xFF7BE495)),
                  ),
                ),
                Text('${s.attendanceRate.round()}%',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Attendance Rate',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'You\'ve attended ${s.totalDays - s.absences} of ${s.totalDays} school days this year.',
                  style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.85),
                      fontSize: 12.5,
                      height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsRow(AttendanceSummary s) {
    Widget stat(String label, String value, Color color, IconData icon) =>
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.cardBorder),
              boxShadow: AppGradients.softShadow,
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(height: 6),
                Text(value,
                    style: TextStyle(
                        color: color,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
        );

    return Row(
      children: [
        stat('Present', '${s.totalDays - s.absences}', AppColors.success,
            Icons.check_circle_outline_rounded),
        const SizedBox(width: 12),
        stat('Absences', '${s.absences}', AppColors.error,
            Icons.cancel_outlined),
        const SizedBox(width: 12),
        stat('Lates', '${s.lates}', AppColors.warning,
            Icons.schedule_rounded),
      ],
    );
  }
}

class _RecordTile extends StatelessWidget {
  final AttendanceRecord record;
  const _RecordTile({required this.record});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEE, MMM d');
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
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: record.status.chipBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(_icon(record.status),
                color: record.status.color, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fmt.format(record.date),
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700)),
                if (record.reason != null)
                  Text(record.reason!,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12.5)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: record.status.chipBackground,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(record.status.label.toUpperCase(),
                style: TextStyle(
                    color: record.status.color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  IconData _icon(DayStatus s) {
    switch (s) {
      case DayStatus.present:
        return Icons.check_circle_outline_rounded;
      case DayStatus.absent:
        return Icons.cancel_outlined;
      case DayStatus.late:
        return Icons.schedule_rounded;
      case DayStatus.none:
        return Icons.remove_circle_outline_rounded;
    }
  }
}
