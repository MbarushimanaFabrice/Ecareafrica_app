import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/threads_provider.dart';
import '../../services/auth_service.dart';
import '../../services/demo_mode.dart';
import '../../theme/app_theme.dart';
import 'attendance/attendance_calendar_screen.dart';
import 'attendance/attendance_dashboard_screen.dart';
import 'attendance/attendance_history_screen.dart';
import 'attendance/student_profile_screen.dart';
import 'attendance/subscription_screen.dart';
import 'parent_home_screen.dart';
import 'grades_screen.dart';
import 'timetable_screen.dart';
import 'leave_request_screen.dart';
import 'finance_screen.dart';
import 'notifications_screen.dart';

/// Parent-side main shell — hosts tabs for attendance, grades, timetable,
/// leave requests, and profile. Provides access to chatroom via FAB.
class ParentMainShell extends StatefulWidget {
  const ParentMainShell({super.key});

  @override
  State<ParentMainShell> createState() => _ParentMainShellState();
}

class _ParentMainShellState extends State<ParentMainShell> {
  int _index = 0;

  void _openChat() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<ThreadsProvider>(
          create: (_) =>
              kDisableAuth ? MockThreadsProvider() : ThreadsProvider(),
          child: const ParentHomeScreen(),
        ),
      ),
    );
  }

  void _openGrades() => _navigateTo(GradesScreen(child: _selectedChild));
  void _openTimetable() => _navigateTo(TimetableScreen(child: _selectedChild));
  void _openLeave() => _navigateTo(LeaveRequestScreen(child: _selectedChild));
  void _openFinance() => _navigateTo(FinanceScreen(child: _selectedChild));
  void _openNotifications() => _navigateTo(const NotificationsScreen());

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  ChildInfo get _selectedChild {
    final ctx = AuthService.instance.userContext;
    if (ctx != null && ctx.children.isNotEmpty) {
      return ctx.children.first;
    }
    // Fallback if no children loaded yet
    return const ChildInfo(
      studentId: '',
      fullName: 'Child',
      firstName: '',
      lastName: '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final child = _selectedChild;

    final screens = [
      AttendanceDashboardScreen(
        onViewHistory: () => setState(() => _index = 2),
      ),
      const AttendanceCalendarScreen(),
      const AttendanceHistoryScreen(),
      const SubscriptionScreen(),
      StudentProfileScreen(
        onOpenChat: _openChat,
        onViewGrades: _openGrades,
        onViewTimetable: _openTimetable,
        onRequestLeave: _openLeave,
        onViewFinance: _openFinance,
        onViewNotifications: _openNotifications,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.primarySurface,
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              fontSize: 12,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
              color: states.contains(WidgetState.selected)
                  ? AppColors.primaryDark
                  : AppColors.textSecondary,
            ),
          ),
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? AppColors.primaryDark
                  : AppColors.textSecondary,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          height: 68,
          elevation: 8,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Dashboard',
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
            NavigationDestination(
              icon: Icon(Icons.notifications_none_rounded),
              selectedIcon: Icon(Icons.notifications_rounded),
              label: 'Alerts',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton(
              heroTag: 'chat-fab',
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.primaryDark,
              tooltip: 'Open Chatroom',
              onPressed: _openChat,
              child: const Icon(Icons.chat_bubble_outline_rounded),
            )
          : null,
    );
  }
}
