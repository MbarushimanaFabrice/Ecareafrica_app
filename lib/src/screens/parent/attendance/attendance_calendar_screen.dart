import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/attendance_models.dart';
import '../../../services/attendance_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

/// Calendar tab — monthly attendance overview grid with status dots and a
/// per-day detail panel, matching the stitch "attendance_calendar" design.
class AttendanceCalendarScreen extends StatefulWidget {
  const AttendanceCalendarScreen({super.key});

  @override
  State<AttendanceCalendarScreen> createState() =>
      _AttendanceCalendarScreenState();
}

class _AttendanceCalendarScreenState extends State<AttendanceCalendarScreen> {
  late DateTime _month;
  late DateTime _selectedDay;
  late List<AttendanceRecord> _records;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
    _loadMonth();
  }

  void _loadMonth() {
    _records = AttendanceSeedData.monthRecords(_month);
  }

  void _changeMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _selectedDay = DateTime(_month.year, _month.month, 1);
      _loadMonth();
    });
  }

  AttendanceRecord? _recordFor(DateTime day) {
    for (final r in _records) {
      if (r.date.year == day.year &&
          r.date.month == day.month &&
          r.date.day == day.day) {
        return r;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AttendanceAppBar(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        onPressed: _reportAbsence,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          _buildCalendarCard().animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _buildDayDetailCard()
              .animate(key: ValueKey(_selectedDay))
              .fadeIn(duration: 250.ms)
              .slideY(begin: 0.03, end: 0),
        ],
      ),
    );
  }

  // ── Calendar grid ────────────────────────────────────────────────────

  Widget _buildCalendarCard() {
    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(_month),
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 14),
                    ),
                    const Text(
                      'Attendance\nOverview',
                      style: TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              _navButton(Icons.chevron_left_rounded, () => _changeMonth(-1)),
              const SizedBox(width: 8),
              _navButton(Icons.chevron_right_rounded, () => _changeMonth(1)),
            ],
          ),
          const SizedBox(height: 20),
          _buildWeekdayHeader(),
          const SizedBox(height: 8),
          _buildDaysGrid(),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFEDF1F7)),
          const SizedBox(height: 14),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _navButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primaryDark),
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    const labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return Row(
      children: labels
          .map((l) => Expanded(
                child: Center(
                  child: Text(
                    l,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildDaysGrid() {
    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    // Monday-first offset (weekday: Mon=1 … Sun=7)
    final leading = firstDay.weekday - 1;
    final prevMonthDays = DateTime(_month.year, _month.month, 0).day;

    final cells = <Widget>[];

    // Leading days from previous month (greyed)
    for (var i = 0; i < leading; i++) {
      cells.add(_DayCell(
        label: '${prevMonthDays - leading + i + 1}',
        muted: true,
      ));
    }

    for (var d = 1; d <= daysInMonth; d++) {
      final day = DateTime(_month.year, _month.month, d);
      final record = _recordFor(day);
      final isSelected = day.year == _selectedDay.year &&
          day.month == _selectedDay.month &&
          day.day == _selectedDay.day;
      cells.add(_DayCell(
        label: '$d',
        status: record?.status,
        selected: isSelected,
        onTap: () => setState(() => _selectedDay = day),
      ));
    }

    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      final rowCells = cells.sublist(i, (i + 7).clamp(0, cells.length));
      while (rowCells.length < 7) {
        rowCells.add(const SizedBox());
      }
      rows.add(Row(
        children: rowCells.map((c) => Expanded(child: c)).toList(),
      ));
    }
    return Column(children: rows);
  }

  Widget _buildLegend() {
    Widget item(DayStatus s) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration:
                  BoxDecoration(color: s.color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(s.label,
                style: const TextStyle(
                    color: AppColors.textPrimary, fontSize: 13)),
          ],
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        item(DayStatus.present),
        item(DayStatus.absent),
        item(DayStatus.late),
      ],
    );
  }

  // ── Selected day detail ──────────────────────────────────────────────

  Widget _buildDayDetailCard() {
    final record = _recordFor(_selectedDay);

    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('MMM d, yyyy').format(_selectedDay),
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Selected Day Details',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 16),
          if (record == null)
            _buildNoRecords()
          else ...[
            _buildStatusPanel(record),
            if (record.detail != null || record.note != null) ...[
              const SizedBox(height: 12),
              _buildNotesPanel(record),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildStatusPanel(AttendanceRecord record) {
    final s = record.status;
    final title = switch (s) {
      DayStatus.present => 'Present All Day',
      DayStatus.absent => 'Whole Day Absence',
      DayStatus.late => 'Late Arrival',
      DayStatus.none => 'No Record',
    };
    final subtitle = switch (s) {
      DayStatus.present =>
        'Checked in at ${record.checkInTime?.format(context) ?? '--:--'}.',
      DayStatus.absent => record.note ??
          'Status confirmed by administrative office.',
      DayStatus.late => record.detail ?? 'Arrived after the first bell.',
      DayStatus.none => '',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: s.color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusChip(status: s),
              const Spacer(),
              Icon(
                switch (s) {
                  DayStatus.present => Icons.check_circle_outline_rounded,
                  DayStatus.absent => Icons.cancel_outlined,
                  DayStatus.late => Icons.schedule_rounded,
                  DayStatus.none => Icons.help_outline_rounded,
                },
                color: s.color,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 14, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesPanel(AttendanceRecord record) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notes & Observations',
            style: TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.medical_information_outlined,
                    color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  record.detail ?? record.note ?? '',
                  style: const TextStyle(
                      color: AppColors.textPrimary, fontSize: 13.5),
                ),
              ),
            ],
          ),
          if (record.status == DayStatus.absent && record.excused) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () =>
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Certificate preview coming soon'),
                )),
                child: const Text('View Certificate',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoRecords() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFCBD5E1)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Icon(Icons.history_toggle_off_rounded,
              color: AppColors.textHint, size: 36),
          SizedBox(height: 10),
          Text(
            'No previous records for this date.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ],
      ),
    );
  }

  void _reportAbsence() {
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
            const Text(
              'Report Absence',
              style: TextStyle(
                color: AppColors.primaryDark,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Submit an absence note for your child. This is a UI preview — submission will be enabled when the backend is connected.',
              style: TextStyle(color: AppColors.textSecondary, height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Got it'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single day circle in the calendar grid with a status dot below.
class _DayCell extends StatelessWidget {
  final String label;
  final DayStatus? status;
  final bool muted;
  final bool selected;
  final VoidCallback? onTap;

  const _DayCell({
    required this.label,
    this.status,
    this.muted = false,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 54,
        margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
        decoration: selected
            ? BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primaryDark, width: 1.6),
              )
            : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                color: muted
                    ? AppColors.textHint.withValues(alpha: 0.6)
                    : selected
                        ? AppColors.primaryDark
                        : AppColors.textPrimary,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: status?.color ?? Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
