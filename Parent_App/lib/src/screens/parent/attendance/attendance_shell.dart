import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../models/app_models.dart';
import '../../../models/user_context.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

/// Attendance for one child, read from
/// `/app/parent/children/:id/attendance` — summary tiles plus the full record
/// list, newest first.
class AttendanceShell extends StatefulWidget {
  final ChildInfo child;

  const AttendanceShell({super.key, required this.child});

  @override
  State<AttendanceShell> createState() => _AttendanceShellState();
}

class _AttendanceShellState extends State<AttendanceShell> {
  List<ApiAttendanceRecord> _records = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.getChildAttendance(widget.child.studentId);
      final list = res.data['data'] as List? ?? [];
      if (!mounted) return;
      setState(() {
        _records = list
            .map((r) =>
                ApiAttendanceRecord.fromJson(r as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load attendance. Pull down to retry.';
        _loading = false;
      });
    }
  }

  int _count(String status) =>
      _records.where((r) => r.status.toLowerCase() == status).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        title: const Text('Attendance'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _summaryCard().animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 16),
                  _historyCard().animate(delay: 80.ms).fadeIn(duration: 300.ms),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _summaryCard() {
    final total = _records.length;
    final present = _count('present');
    final rate = total == 0 ? 0 : ((present / total) * 100).round();

    Widget stat(String label, String value, Color color, Color bg) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                    color: color, fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      );
    }

    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.child.fullName,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            widget.child.classLabel,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 16),
          if (total == 0)
            const Text('No attendance has been recorded yet.',
                style:
                    TextStyle(color: AppColors.textSecondary, fontSize: 14))
          else ...[
            Row(
              children: [
                stat('Present', '$rate%', const Color(0xFF15803D),
                    const Color(0xFFDCFCE7)),
                const SizedBox(width: 12),
                stat('Late', '${_count('late')}', const Color(0xFFB45309),
                    const Color(0xFFFEF3C7)),
                const SizedBox(width: 12),
                stat('Absent', '${_count('absent')}',
                    const Color(0xFFB91C1C), const Color(0xFFFEE2E2)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Based on $total recorded ${total == 1 ? 'session' : 'sessions'}.',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12.5),
            ),
          ],
        ],
      ),
    );
  }

  Widget _historyCard() {
    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history_rounded,
                  color: AppColors.primaryDark, size: 22),
              SizedBox(width: 10),
              Text(
                'Recent Records',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_records.isEmpty)
            const Text('Nothing to show yet.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14))
          else
            for (var i = 0; i < _records.length; i++) ...[
              if (i > 0) const Divider(height: 20),
              _recordRow(_records[i]),
            ],
        ],
      ),
    );
  }

  Widget _recordRow(ApiAttendanceRecord record) {
    final status = record.status.toLowerCase();
    final (color, bg) = switch (status) {
      'present' => (const Color(0xFF15803D), const Color(0xFFDCFCE7)),
      'late' => (const Color(0xFFB45309), const Color(0xFFFEF3C7)),
      'absent' => (const Color(0xFFB91C1C), const Color(0xFFFEE2E2)),
      _ => (AppColors.textSecondary, const Color(0xFFF1F5F9)),
    };

    final subtitle = [
      record.session?.subject?.name,
      record.session?.section?.fullName,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatDate(record),
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(subtitle,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12.5)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            status.isEmpty
                ? '—'
                : status[0].toUpperCase() + status.substring(1),
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  /// The API's `date` field is an unparsed JS date string and is sometimes
  /// blank, so fall back to `scanned_at` before giving up.
  String _formatDate(ApiAttendanceRecord record) {
    for (final raw in [record.date, record.scannedAt]) {
      if (raw == null || raw.isEmpty) continue;
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return _pretty(parsed);
      // "Sat Jul 25 2026 02:00:00 GM…" — take the readable head.
      final parts = raw.split(' ');
      if (parts.length >= 4) {
        return '${parts[0]} ${parts[1]} ${parts[2]}, ${parts[3]}';
      }
      return raw;
    }
    return 'Unknown date';
  }

  String _pretty(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
