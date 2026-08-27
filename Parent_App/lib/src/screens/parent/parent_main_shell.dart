import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/threads_provider.dart';
import '../../services/demo_mode.dart';
import '../../services/app_notification_service.dart';
import '../../theme/app_theme.dart';
import 'dashboard/parent_dashboard_screen.dart';
import 'parent_home_screen.dart';
import 'attendance/student_profile_screen.dart';
import 'modules/api_notifications_screen.dart';
import 'modules/notifications_screen.dart';

/// Parent-side main shell — 4-tab bottom navigation:
/// Dashboard (module hub) · Chat · Notifications · Profile.
/// The dashboard hub links out to every school-management module.
class ParentMainShell extends StatefulWidget {
  const ParentMainShell({super.key});

  @override
  State<ParentMainShell> createState() => _ParentMainShellState();
}

class _ParentMainShellState extends State<ParentMainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    if (!kDisableAuth) {
      AppNotificationService.instance.start();
    }
  }

  @override
  void dispose() {
    AppNotificationService.instance.stop();
    super.dispose();
  }

  void _switchTab(int i) => setState(() => _index = i);

  Widget _chatTab() {
    return ChangeNotifierProvider<ThreadsProvider>(
      create: (_) => kDisableAuth ? MockThreadsProvider() : ThreadsProvider(),
      child: const ParentHomeScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppNotificationService.instance,
      builder: (context, _) {
        final screens = [
          ParentDashboardScreen(onSwitchTab: _switchTab),
          _chatTab(),
          // Demo mode has no server to read notifications from, so it keeps the
          // seeded screen; authenticated sessions read parent_app_notifications.
          kDisableAuth
              ? const NotificationsScreen()
              : const ApiNotificationsScreen(),
          StudentProfileScreen(onOpenChat: () => _switchTab(1)),
        ];

        return Scaffold(
          backgroundColor: AppColors.background,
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
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: 'Dashboard',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: Icon(Icons.chat_bubble_rounded),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: _notificationIcon(),
                  selectedIcon: _notificationIcon(selected: true),
                  label: 'Alerts',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _notificationIcon({bool selected = false}) {
    final icon = Icon(
      selected ? Icons.notifications_rounded : Icons.notifications_none_rounded,
    );
    final unread = AppNotificationService.instance.unreadCount;
    if (unread == 0) return icon;
    return Badge(label: Text(unread > 99 ? '99+' : '$unread'), child: icon);
  }
}
