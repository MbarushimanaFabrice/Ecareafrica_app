import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import 'attendance_calendar_screen.dart';
import 'attendance_dashboard_screen.dart';
import 'attendance_history_screen.dart';

/// Attendance module sub-shell — hosts the attendance tracker tabs
/// (Overview / Calendar / History). Each child screen keeps its own
/// [AttendanceAppBar]; this shell only provides the segmented navigation.
/// Reached from the parent dashboard hub.
class AttendanceShell extends StatefulWidget {
  const AttendanceShell({super.key});

  @override
  State<AttendanceShell> createState() => _AttendanceShellState();
}

class _AttendanceShellState extends State<AttendanceShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      AttendanceDashboardScreen(onViewHistory: () => setState(() => _index = 2)),
      const AttendanceCalendarScreen(),
      const AttendanceHistoryScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.modAttendance.withValues(alpha: 0.14),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected)
                  ? AppColors.modAttendance
                  : AppColors.textSecondary,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? AppColors.modAttendance
                  : AppColors.textSecondary,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          height: 66,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today_rounded),
              label: 'Calendar',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_rounded),
              selectedIcon: Icon(Icons.history_rounded),
              label: 'History',
            ),
          ],
        ),
      ),
    );
  }
}
