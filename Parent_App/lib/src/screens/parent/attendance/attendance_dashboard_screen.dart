import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/attendance_models.dart';
import '../../../services/attendance_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

/// Dashboard tab — current attendance ring, today's presence, quick stats,
/// insight card and the recent activity feed.
class AttendanceDashboardScreen extends StatelessWidget {
  final VoidCallback? onViewHistory;

  const AttendanceDashboardScreen({super.key, this.onViewHistory});

  @override
  Widget build(BuildContext context) {
    const summary = AttendanceSeedData.summary;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AttendanceAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildAttendanceRing(summary)
              .animate()
              .fadeIn(duration: 350.ms)
              .slideY(begin: 0.05, end: 0),
          const SizedBox(height: 16),
          _buildTodayPresence().animate(delay: 80.ms).fadeIn(duration: 350.ms),
          const SizedBox(height: 16),
          _buildQuickStats(summary)
              .animate(delay: 160.ms)
              .fadeIn(duration: 350.ms),
          const SizedBox(height: 16),
          _buildInsightCard().animate(delay: 240.ms).fadeIn(duration: 350.ms),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Recent Activity',
            actionLabel: 'View History',
            onAction: onViewHistory,
          ),
          const SizedBox(height: 8),
          _buildActivityList().animate(delay: 320.ms).fadeIn(duration: 350.ms),
        ],
      ),
    );
  }

  // ── Current attendance ring ──────────────────────────────────────────

  Widget _buildAttendanceRing(AttendanceSummary summary) {
    return AttendanceCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          const Text(
            'CURRENT ATTENDANCE',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 210,
            height: 210,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CustomPaint(
                    painter: _RingPainter(
                      progress: summary.attendanceRate / 100,
                      color: AppColors.primaryDark,
                      trackColor: AppColors.primarySurface,
                      strokeWidth: 22,
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${summary.attendanceRate.round()}%',
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'Annual Goal: ${summary.annualGoal.round()}%',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'You are ${(summary.annualGoal - summary.attendanceRate).abs().round()}% away from your academic excellence target.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Today's presence ─────────────────────────────────────────────────

  Widget _buildTodayPresence() {
    const status = AttendanceSeedData.todayStatus;
    return AttendanceCard(
      color: const Color(0xFFE3E9F4),
      border: BorderSide.none,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'LIVE STATUS',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Today's Presence",
            style: TextStyle(
              color: AppColors.primaryDark,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: status.chipBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        color: status.color, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      status.label,
                      style: TextStyle(
                        color: status.color,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Checked in at ${AttendanceSeedData.todayCheckIn}',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Quick stats row ──────────────────────────────────────────────────

  Widget _buildQuickStats(AttendanceSummary summary) {
    Widget stat(String label, String value, Color valueColor,
        {Color? borderColor}) {
      return Expanded(
        child: AttendanceCard(
          padding: const EdgeInsets.symmetric(vertical: 18),
          border: borderColor != null
              ? BorderSide(color: borderColor, width: 1.4)
              : null,
          child: Column(
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        stat('Total', '${summary.totalDays}', AppColors.primaryDark),
        const SizedBox(width: 12),
        stat('Absences', '${summary.absences}', AppColors.error,
            borderColor: AppColors.error),
        const SizedBox(width: 12),
        stat('Lates', '${summary.lates}', AppColors.warning,
            borderColor: AppColors.warning),
      ],
    );
  }

  // ── Insight card ─────────────────────────────────────────────────────

  Widget _buildInsightCard() {
    return AttendanceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.lightbulb_outline_rounded,
                color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attendance Insight',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  AttendanceSeedData.insight,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Recent activity ──────────────────────────────────────────────────

  Widget _buildActivityList() {
    return AttendanceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < AttendanceSeedData.recentActivity.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 68, color: Color(0xFFEDF1F7)),
            _ActivityTile(item: AttendanceSeedData.recentActivity[i]),
          ],
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final ActivityItem item;

  const _ActivityTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    )),
                const SizedBox(height: 2),
                Text(item.subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          Text(item.time,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13)),
        ],
      ),
    );
  }
}

/// Circular progress ring with rounded caps.
class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color;
}
