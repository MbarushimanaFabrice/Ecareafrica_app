import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../models/school_models.dart';
import '../../../services/attendance_seed_data.dart';
import '../../../services/school_seed_data.dart';
import '../../../services/auth_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/module_card.dart';
import '../../../providers/threads_provider.dart';
import '../../../services/demo_mode.dart';
import '../parent_home_screen.dart';
import '../attendance/attendance_shell.dart';
import '../attendance/student_profile_screen.dart';
import '../modules/fees_screen.dart';
import '../modules/payments_screen.dart';
import '../modules/notifications_screen.dart';
import '../modules/visitor_approvals_screen.dart';
import '../modules/boarding_screen.dart';
import '../modules/reports_screen.dart';
import '../modules/timetable_screen.dart';

/// Parent dashboard hub — gradient header with child summary + a grid of
/// all school-management modules.
class ParentDashboardScreen extends StatelessWidget {
  /// Called when the user taps a module handled by the shell's own tabs
  /// (Chat, Notifications, Profile) so we can switch tabs instead of pushing.
  final void Function(int shellTab)? onSwitchTab;

  const ParentDashboardScreen({super.key, this.onSwitchTab});

  void _push(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _openChat(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider<ThreadsProvider>(
          create: (_) => kDisableAuth ? MockThreadsProvider() : ThreadsProvider(),
          child: const ParentHomeScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const summary = AttendanceSeedData.summary;
    final fee = SchoolSeedData.feeSummary;
    final pendingVisitors = SchoolSeedData.visitorRequests
        .where((v) => v.status == VisitorStatus.pending)
        .length;

    final modules = <_Module>[
      _Module('Attendance', Icons.event_available_rounded,
          AppColors.modAttendance, '${summary.attendanceRate.round()}% present',
          () => _push(context, const AttendanceShell())),
      _Module('Fees', Icons.receipt_long_rounded, AppColors.modFees,
          '\$${fee.outstanding.toStringAsFixed(0)} due',
          () => _push(context, const FeesScreen())),
      _Module('Payments', Icons.account_balance_wallet_rounded,
          AppColors.modPayments, 'History & methods',
          () => _push(context, const PaymentsScreen())),
      _Module('Timetable', Icons.calendar_view_week_rounded,
          AppColors.modTimetable, 'Weekly schedule',
          () => _push(context, const TimetableScreen())),
      _Module('Reports', Icons.assessment_rounded, AppColors.modReports,
          'Term report cards',
          () => _push(context, const ReportsScreen())),
      _Module('Visitor Approvals', Icons.how_to_reg_rounded,
          AppColors.modVisitors, '$pendingVisitors pending',
          () => _push(context, const VisitorApprovalsScreen()),
          badge: pendingVisitors),
      _Module('Boarding', Icons.night_shelter_rounded, AppColors.modBoarding,
          'Hostel & leave',
          () => _push(context, const BoardingScreen())),
      _Module('Teacher Chat', Icons.chat_rounded, AppColors.modChat,
          'Message teachers', () => _openChat(context)),
      _Module('Notifications', Icons.notifications_rounded,
          AppColors.modNotifications, '${SchoolSeedData.unreadNotifications} new',
          () => onSwitchTab != null
              ? onSwitchTab!(2)
              : _push(context, const NotificationsScreen(showBack: true)),
          badge: SchoolSeedData.unreadNotifications),
      _Module('Student Profile', Icons.badge_rounded, AppColors.modProfile,
          'Identity & school',
          () => _push(context, const StudentProfileScreen())),
      _Module('Reports Center', Icons.insights_rounded, AppColors.modResults,
          'Analytics & trends',
          () => _push(context, const ReportsScreen())),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(fee: fee)),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            sliver: SliverToBoxAdapter(
              child: Text('School Modules',
                  style: TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 18,
                      fontWeight: FontWeight.w800)),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            sliver: SliverGrid(
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final m = modules[i];
                  return ModuleCard(
                    icon: m.icon,
                    title: m.title,
                    subtitle: m.subtitle,
                    accent: m.color,
                    badgeCount: m.badge,
                    onTap: m.onTap,
                  )
                      .animate(delay: (i * 45).ms)
                      .fadeIn(duration: 280.ms)
                      .slideY(begin: 0.08, end: 0);
                },
                childCount: modules.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Module {
  final String title;
  final IconData icon;
  final Color color;
  final String subtitle;
  final VoidCallback onTap;
  final int badge;

  _Module(this.title, this.icon, this.color, this.subtitle, this.onTap,
      {this.badge = 0});
}

class _Header extends StatelessWidget {
  final FeeSummary fee;
  const _Header({required this.fee});

  @override
  Widget build(BuildContext context) {
    final ctx = AuthService.instance.userContext;
    final parentName = ctx?.fullName ?? 'Parent';
    final child = (ctx != null && ctx.children.isNotEmpty)
        ? ctx.children.first.fullName
        : 'Ethan Thompson';
    final childClass = (ctx != null && ctx.children.isNotEmpty)
        ? 'Grade ${ctx.children.first.classId.replaceAll('grade-', '')} • Section ${ctx.children.first.section}'
        : 'Grade 5 • Section B';
    final greeting = _greeting();

    return Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.header,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('$greeting,',
                            style: TextStyle(
                                color: AppColors.white.withValues(alpha: 0.8),
                                fontSize: 14)),
                        Text(parentName,
                            style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  _iconButton(Icons.notifications_none_rounded, () {}),
                ],
              ),
              const SizedBox(height: 18),
              _childCard(child, childClass),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.white),
        onPressed: onTap,
      ),
    );
  }

  Widget _childCard(String child, String childClass) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.face_rounded,
                color: AppColors.primaryDark, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(child,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800)),
                Text(childClass,
                    style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.82),
                        fontSize: 12.5)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text('\$${fee.outstanding.toStringAsFixed(0)}',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800)),
                Text('due ${DateFormat('MMM d').format(fee.nextDueDate)}',
                    style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.8),
                        fontSize: 10.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
