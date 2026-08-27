import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../../models/user_context.dart';
import '../../../providers/selected_child_provider.dart';
import '../../../services/auth_service.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/module_card.dart';
import '../../../providers/threads_provider.dart';
import '../../../services/demo_mode.dart';
import '../parent_home_screen.dart';
import '../attendance/attendance_shell.dart';
import '../attendance/child_profile_screen.dart';
import '../modules/api_timetable_screen.dart';
import '../modules/finance_screen.dart';
import '../modules/grades_screen.dart';
import '../modules/leave_request_screen.dart';
import '../modules/notifications_screen.dart';
import '../modules/reports_screen.dart';

/// Parent dashboard hub — gradient header with child summary + a grid of
/// all school-management modules.
class ParentDashboardScreen extends StatefulWidget {
  /// Called when the user taps a module handled by the shell's own tabs
  /// (Chat, Notifications, Profile) so we can switch tabs instead of pushing.
  final void Function(int shellTab)? onSwitchTab;

  const ParentDashboardScreen({super.key, this.onSwitchTab});

  @override
  State<ParentDashboardScreen> createState() => _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends State<ParentDashboardScreen> {
  /// Live tile subtitles. Null until the summary call lands, so the card shows
  /// a neutral label rather than a wrong number.
  int? _attendanceRate;
  String? _feeBalance;
  String? _loadedForStudentId;

  @override
  void initState() {
    super.initState();
    if (!kDisableAuth) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<SelectedChildProvider>().load();
      });
    }
  }

  String get _attendanceSubtitle =>
      _attendanceRate == null ? 'Daily records' : '$_attendanceRate% present';

  String get _feesSubtitle =>
      _feeBalance == null ? 'Invoices & balance' : 'Balance $_feeBalance';

  /// Pulls the two headline numbers for the selected child. Failures leave the
  /// subtitles on their neutral fallback — the modules themselves still work.
  Future<void> _loadSummary(String studentId) async {
    _loadedForStudentId = studentId;

    try {
      final res = await ApiService.getChildAttendance(studentId);
      final records = res.data['data'] as List? ?? [];
      if (records.isNotEmpty) {
        final present = records
            .where((r) =>
                (r as Map)['status'].toString().toLowerCase() == 'present')
            .length;
        final rate = ((present / records.length) * 100).round();
        if (mounted && _loadedForStudentId == studentId) {
          setState(() => _attendanceRate = rate);
        }
      }
    } catch (_) {
      // Neutral subtitle is the correct fallback.
    }

    try {
      final res = await ApiService.getChildFeeSummary(studentId);
      final data = res.data['data'] as Map<String, dynamic>;
      final balance = '${data['currency'] ?? 'RWF'} ${data['balance']}';
      if (mounted && _loadedForStudentId == studentId) {
        setState(() => _feeBalance = balance);
      }
    } catch (_) {
      // Neutral subtitle is the correct fallback.
    }
  }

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
    final childState = context.watch<SelectedChildProvider>();
    final child = childState.selected;

    if (childState.isLoading && child == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (child == null) {
      return _NoChildrenState(
        error: childState.error,
        onRetry: () => context.read<SelectedChildProvider>().load(),
      );
    }

    // Re-fetch whenever the parent switches child; the guard stops the build
    // from scheduling the same request on every rebuild.
    if (child.studentId != _loadedForStudentId) {
      final id = child.studentId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _loadedForStudentId != id) {
          setState(() {
            _attendanceRate = null;
            _feeBalance = null;
          });
          _loadSummary(id);
        }
      });
    }

    final modules = <_Module>[
      _Module('Attendance', Icons.event_available_rounded,
          AppColors.modAttendance, _attendanceSubtitle,
          () => _push(context, AttendanceShell(child: child))),
      _Module('Grades', Icons.grading_rounded, AppColors.modResults,
          'Exam results',
          () => _push(context, GradesScreen(child: child))),
      _Module('Timetable', Icons.calendar_view_week_rounded,
          AppColors.modTimetable, 'Weekly schedule',
          () => _push(context, ApiTimetableScreen(child: child))),
      _Module('Permission Request', Icons.event_busy_rounded,
          AppColors.modBoarding, 'Request & track leave',
          () => _push(context, LeaveRequestScreen(child: child))),
      _Module('Fees', Icons.receipt_long_rounded, AppColors.modFees,
          _feesSubtitle,
          () => _push(context, FinanceScreen(child: child))),
      _Module('Reports', Icons.assessment_rounded, AppColors.modReports,
          'Term report cards',
          () => _push(context, ReportsScreen(child: child))),
      _Module('Teacher Chat', Icons.chat_rounded, AppColors.modChat,
          'Message teachers', () => _openChat(context)),
      _Module('Notifications', Icons.notifications_rounded,
          AppColors.modNotifications, 'School announcements',
          () => widget.onSwitchTab != null
              ? widget.onSwitchTab!(2)
              : _push(context, const NotificationsScreen(showBack: true))),
      _Module('Student Profile', Icons.badge_rounded, AppColors.modProfile,
          'Identity & attendance',
          () => _push(context, ChildProfileScreen(child: child))),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _Header(child: child)),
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

/// Shown when the authenticated parent has no linked students — without this
/// every module would query an empty student id and surface a raw 400.
class _NoChildrenState extends StatelessWidget {
  final String? error;
  final VoidCallback onRetry;

  const _NoChildrenState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.family_restroom_rounded,
                  size: 64, color: AppColors.textHint),
              const SizedBox(height: 16),
              Text(
                error ?? 'No students are linked to your phone number yet.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please contact your school administrator.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.textHint),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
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

  _Module(this.title, this.icon, this.color, this.subtitle, this.onTap);
}

class _Header extends StatelessWidget {
  final ChildInfo? child;
  const _Header({this.child});

  @override
  Widget build(BuildContext context) {
    final ctx = AuthService.instance.userContext;
    final parentName = ctx?.fullName ?? 'Parent';
    final childName = child?.fullName ?? '—';
    final childClass = child?.classLabel ?? 'Not enrolled';
    final greeting = _greeting();
    final siblings = context.watch<SelectedChildProvider>().children;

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
              _childCard(context, childName, childClass, siblings),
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

  Widget _childCard(
    BuildContext context,
    String childName,
    String childClass,
    List<ChildInfo> siblings,
  ) {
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
                Text(childName,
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
          if (siblings.length > 1)
            _childSwitcher(context, siblings)
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.verified_user_rounded,
                  color: AppColors.white, size: 20),
            ),
        ],
      ),
    );
  }

  Widget _childSwitcher(BuildContext context, List<ChildInfo> siblings) {
    final provider = context.read<SelectedChildProvider>();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: PopupMenuButton<String>(
        tooltip: 'Switch child',
        icon: const Icon(Icons.swap_horiz_rounded, color: AppColors.white),
        onSelected: (id) => provider
            .select(siblings.firstWhere((c) => c.studentId == id)),
        itemBuilder: (_) => siblings
            .map((c) => PopupMenuItem<String>(
                  value: c.studentId,
                  child: Row(
                    children: [
                      if (c.studentId == provider.selectedStudentId)
                        const Icon(Icons.check_rounded,
                            size: 16, color: AppColors.primary)
                      else
                        const SizedBox(width: 16),
                      const SizedBox(width: 8),
                      Flexible(child: Text(c.fullName)),
                    ],
                  ),
                ))
            .toList(),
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
