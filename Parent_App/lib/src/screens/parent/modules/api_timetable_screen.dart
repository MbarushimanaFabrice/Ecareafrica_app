import 'package:flutter/material.dart';
import '../../../models/app_models.dart';
import '../../../models/user_context.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

const _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

class ApiTimetableScreen extends StatefulWidget {
  final ChildInfo child;

  const ApiTimetableScreen({super.key, required this.child});

  @override
  State<ApiTimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<ApiTimetableScreen> {
  List<TimetableSlot> _slots = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTimetable();
  }

  Future<void> _loadTimetable() async {
    setState(() { _loading = true; _error = null; });
    try {
      final res = await ApiService.getChildTimetable(widget.child.studentId);
      final data = res.data['data'] as List? ?? [];
      setState(() {
        _slots = data
            .map((j) => TimetableSlot.fromJson(j as Map<String, dynamic>))
            .toList();
      });
    } catch (e) {
      setState(() => _error = 'Failed to load timetable. Pull to retry.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Map<int, List<TimetableSlot>> _groupByDay() {
    final map = <int, List<TimetableSlot>>{};
    for (final s in _slots) {
      map.putIfAbsent(s.dayOfWeek, () => []).add(s);
    }
    for (final day in map.keys) {
      map[day]!.sort((a, b) => a.period.sortOrder.compareTo(b.period.sortOrder));
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AttendanceAppBar(title: '${widget.child.fullName} - Timetable'),
      body: RefreshIndicator(
        onRefresh: _loadTimetable,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(_error!, textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary)),
                    ),
                  )
                : _buildTimetable(),
      ),
    );
  }

  Widget _buildTimetable() {
    final grouped = _groupByDay();
    if (grouped.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 120),
          Center(
            child: Column(
              children: [
                Icon(Icons.calendar_month_outlined, size: 64, color: AppColors.textHint),
                SizedBox(height: 16),
                Text('No timetable available',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: List.generate(5, (i) {
        final day = i + 1;
        final slots = grouped[day] ?? [];
        return _DayColumn(dayIndex: day, slots: slots);
      }),
    );
  }
}

class _DayColumn extends StatelessWidget {
  final int dayIndex;
  final List<TimetableSlot> slots;

  const _DayColumn({required this.dayIndex, required this.slots});

  @override
  Widget build(BuildContext context) {
    final dayName = dayIndex <= _days.length ? _days[dayIndex - 1] : 'Day $dayIndex';
    return AttendanceCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dayName,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: AppColors.primaryDark)),
          const SizedBox(height: 8),
          if (slots.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No classes scheduled',
                  style: TextStyle(color: AppColors.textSecondary)),
            )
          else
            ...slots.map((s) => _SlotRow(slot: s)),
        ],
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  final TimetableSlot slot;

  const _SlotRow({required this.slot});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: slot.period.isBreak
            ? const Color(0xFFFFF3E0)
            : AppColors.primarySurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            alignment: Alignment.center,
            child: Text(
              slot.period.startTime?.substring(0, 5) ?? '',
              style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(slot.period.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: AppColors.primaryDark)),
                if (!slot.period.isBreak) ...[
                  const SizedBox(height: 2),
                  Text('${slot.subject.name} - ${slot.teacher.name}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                ],
                if (slot.room != null)
                  Text('Room: ${slot.room}',
                      style: const TextStyle(
                          color: AppColors.textHint, fontSize: 12)),
              ],
            ),
          ),
          if (slot.period.isBreak)
            const Text('BREAK',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                    fontSize: 12)),
        ],
      ),
    );
  }
}
