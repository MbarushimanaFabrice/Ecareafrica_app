import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/section_scaffold.dart';

/// Timetable module — weekday selector + the day's periods.
/// Shared by the parent hub and the student shell.
class TimetableScreen extends StatefulWidget {
  /// When true, renders inside a plain scaffold (no gradient hero header) so it
  /// can sit directly inside the student bottom-nav shell.
  final bool embedded;

  const TimetableScreen({super.key, this.embedded = false});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now().weekday;
    _selectedDay = (today >= 1 && today <= 5) ? today : 1;
  }

  List<TimetableEntry> get _dayEntries {
    final entries = SchoolSeedData.timetable
        .where((e) => e.weekday == _selectedDay)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final body = Column(
      children: [
        _daySelector(),
        Expanded(child: _periodList()),
      ],
    );

    if (widget.embedded) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text('Timetable',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ),
        body: body,
      );
    }

    return SectionScaffold(
      title: 'Timetable',
      subtitle: 'Weekly class schedule',
      icon: Icons.calendar_view_week_rounded,
      accent: AppColors.modTimetable,
      scrollable: false,
      child: body,
    );
  }

  Widget _daySelector() {
    return Container(
      height: 88,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _dayNames.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final day = i + 1;
          final selected = day == _selectedDay;
          return GestureDetector(
            onTap: () => setState(() => _selectedDay = day),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 58,
              decoration: BoxDecoration(
                gradient: selected
                    ? AppGradients.accent(AppColors.modTimetable)
                    : null,
                color: selected ? null : AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: selected
                        ? Colors.transparent
                        : AppColors.cardBorder),
                boxShadow: selected ? AppGradients.softShadow : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_dayNames[i],
                      style: TextStyle(
                        color: selected
                            ? AppColors.white
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      )),
                  const SizedBox(height: 4),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.white
                          : AppColors.modTimetable.withValues(alpha: 0.4),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _periodList() {
    final entries = _dayEntries;
    if (entries.isEmpty) {
      return const Center(
        child: Text('No classes scheduled',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final e = entries[i];
        return _PeriodTile(entry: e, isLast: i == entries.length - 1)
            .animate(delay: (i * 45).ms)
            .fadeIn(duration: 260.ms)
            .slideX(begin: 0.05, end: 0);
      },
    );
  }
}

class _PeriodTile extends StatelessWidget {
  final TimetableEntry entry;
  final bool isLast;

  const _PeriodTile({required this.entry, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Time column
          SizedBox(
            width: 52,
            child: Column(
              children: [
                Text(entry.startTime,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
                Text(entry.endTime,
                    style: const TextStyle(
                        color: AppColors.textHint, fontSize: 11)),
              ],
            ),
          ),
          // Timeline rail
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: entry.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                        color: entry.color.withValues(alpha: 0.4),
                        blurRadius: 6),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppColors.cardBorder,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          // Card
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: Container(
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
                      width: 4,
                      height: 38,
                      decoration: BoxDecoration(
                        color: entry.color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(entry.subject,
                              style: const TextStyle(
                                  color: AppColors.primaryDark,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(entry.teacher,
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5)),
                        ],
                      ),
                    ),
                    if (entry.room.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: entry.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(entry.room,
                            style: TextStyle(
                                color: entry.color,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
