import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../models/user_context.dart';
import '../providers/selected_child_provider.dart';
import '../providers/threads_provider.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/demo_mode.dart';
import '../theme/app_theme.dart';
import 'auth/teacher_parent_login_screen.dart';
import 'teacher/teacher_home_screen.dart';
import 'parent/parent_main_shell.dart';
import 'student/student_main_shell.dart';

/// First screen shown when the app opens.
/// Shows the ECareAfrica brand for ~2 s, then routes to login or home.
class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    // Minimum brand display time
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;

    // ── DEMO MODE: authentication disabled ──
    // Boots straight into the parent (or student) shell with seeded data.
    if (kDisableAuth) {
      if (kDemoRole == 'student') {
        AuthService.instance.setUserContext(demoStudentContext);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const StudentMainShell()),
        );
        return;
      }
      AuthService.instance.setUserContext(demoParentContext);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => _parentShell(demoParentContext)),
      );
      return;
    }

    // Try to restore a saved token
    await AuthService.instance.restoreToken();

    if (AuthService.instance.isAuthenticated) {
      // A stored refresh token means the session came from the parent
      // `/app/auth/*` flow, whose profile lives on a different endpoint than
      // the legacy teacher `/me`.
      if (AuthService.instance.currentRefreshToken != null) {
        final ctx = await _restoreParent();
        if (ctx != null) {
          if (!mounted) return;
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => _parentShell(ctx)),
          );
          return;
        }
      } else {
        try {
          final res = await ApiService.getMe();
          final ctx = UserContext.fromJson(
            Map<String, dynamic>.from(res.data['data'] as Map),
          );
          AuthService.instance.setUserContext(ctx);
          if (!mounted) return;
          _goHome(ctx.role);
          return;
        } catch (_) {
          await AuthService.instance.clearSession();
        }
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const TeacherParentLoginScreen()),
    );
  }

  /// Returns the hydrated parent context, or null when the stored session is no
  /// longer usable (the interceptor has already cleared it in that case).
  Future<UserContext?> _restoreParent() async {
    try {
      final res = await ApiService.getParentProfile();
      final profile = Map<String, dynamic>.from(res.data['data'] as Map);
      final ctx = UserContext.fromJson({
        ...profile,
        'user_id': profile['id'],
        'role': 'parent',
      });
      AuthService.instance.setUserContext(ctx);
      return ctx;
    } catch (_) {
      await AuthService.instance.clearSession();
      return null;
    }
  }

  /// The shell owns child scoping, so it must always be wrapped in a
  /// [SelectedChildProvider] — the dashboard watches it unconditionally.
  Widget _parentShell(UserContext? ctx) {
    return ChangeNotifierProvider(
      create: (_) => SelectedChildProvider()..hydrateFrom(ctx),
      child: const ParentMainShell(),
    );
  }

  void _goHome(String role) {
    Widget home;
    if (role == 'teacher') {
      home = ChangeNotifierProvider(
        create: (_) => ThreadsProvider(),
        child: const TeacherHomeScreen(),
      );
    } else if (role == 'parent' || role == 'school_admin') {
      home = _parentShell(AuthService.instance.userContext);
    } else {
      // Students get their own 5-tab shell
      // (Timetable / Attendance / Assignments / Results / Notifications).
      home = const StudentMainShell();
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => home),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary, Color(0xFF1976D2)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),

              // Logo
              Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.45),
                      blurRadius: 40,
                      spreadRadius: 4,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.school_rounded,
                      size: 68,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0.4, 0.4),
                    end: const Offset(1.0, 1.0),
                    duration: 700.ms,
                    curve: Curves.elasticOut,
                  )
                  .fadeIn(duration: 400.ms),

              const SizedBox(height: 28),

              const Text(
                'ECareAfrica',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.2, end: 0),

              const SizedBox(height: 6),

              Text(
                'CHATROOM',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.70),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 4,
                ),
              ).animate(delay: 400.ms).fadeIn(),

              const Spacer(flex: 3),

              // Loading dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) =>
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.6),
                      shape: BoxShape.circle,
                    ),
                  )
                  .animate(delay: (600 + i * 150).ms)
                  .fadeIn()
                  .then()
                  .animate(onPlay: (c) => c.repeat(reverse: true))
                  .fade(
                    begin: 0.3,
                    end: 1.0,
                    duration: 600.ms,
                    delay: (i * 200).ms,
                  ),
                ),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}
