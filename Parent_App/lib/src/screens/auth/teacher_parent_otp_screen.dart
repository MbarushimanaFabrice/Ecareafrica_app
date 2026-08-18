import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../../models/user_context.dart';
import '../../providers/selected_child_provider.dart';
import '../../providers/threads_provider.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../teacher/teacher_home_screen.dart';
import '../parent/parent_main_shell.dart';

class TeacherParentOtpScreen extends StatefulWidget {
  final String phone;

  /// Parents authenticate against the `/app/auth/*` endpoints, which return an
  /// access + refresh token pair and the full parent profile. Teachers still go
  /// through the legacy shared verify endpoint.
  final bool isParent;

  const TeacherParentOtpScreen({
    super.key,
    required this.phone,
    this.isParent = false,
  });

  @override
  State<TeacherParentOtpScreen> createState() => _TeacherParentOtpScreenState();
}

class _TeacherParentOtpScreenState extends State<TeacherParentOtpScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otp.length < 6) {
      setState(() => _error = 'Please enter the complete 6-digit OTP.');
      return;
    }
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      if (widget.isParent) {
        await _verifyParent();
      } else {
        await _verifyTeacher();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error =
            'Incorrect OTP. Check the SMS sent to your phone and try again.';
        for (final c in _controllers) {
          c.clear();
        }
        _focusNodes[0].requestFocus();
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyParent() async {
    final res = await ApiService.parentVerifyOtp(widget.phone, _otp);
    final data = Map<String, dynamic>.from(res.data['data'] as Map);

    // The backend rotates the refresh token, so both must be persisted.
    await AuthService.instance.setToken(data['accessToken'] as String);
    await AuthService.instance.setRefreshToken(data['refreshToken'] as String);

    final profile = Map<String, dynamic>.from(data['parent'] as Map);
    final ctx = UserContext.fromJson({
      ...profile,
      'user_id': profile['id'],
      'role': 'parent',
    });
    AuthService.instance.setUserContext(ctx);

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ThreadsProvider()),
            ChangeNotifierProvider(
              create: (_) => SelectedChildProvider()..hydrateFrom(ctx),
            ),
          ],
          child: const ParentMainShell(),
        ),
      ),
      (_) => false,
    );
  }

  Future<void> _verifyTeacher() async {
    final res = await ApiService.verifyOtp(widget.phone, _otp);
    final token = res.data['token'] as String;

    await AuthService.instance.setToken(token);

    // Hydrate user context before navigating
    try {
      final ctxRes = await ApiService.getMe();
      final ctx = UserContext.fromJson(
        Map<String, dynamic>.from(ctxRes.data['data'] as Map),
      );
      AuthService.instance.setUserContext(ctx);
    } catch (_) {
      // Non-fatal — proceed anyway
    }

    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => ThreadsProvider(),
          child: const TeacherHomeScreen(),
        ),
      ),
      (_) => false,
    );
  }

  void _onDigitEntered(int index, String value) {
    if (value.isNotEmpty && index < 5) _focusNodes[index + 1].requestFocus();
    if (value.isEmpty && index > 0) _focusNodes[index - 1].requestFocus();
    if (_otp.length == 6) _verify();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ────────────────────────────────────────────────────
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.sms_rounded,
                            size: 38, color: Colors.white),
                      )
                          .animate()
                          .scale(duration: 500.ms, curve: Curves.elasticOut),
                      const SizedBox(height: 16),
                      const Text(
                        'Enter OTP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ).animate(delay: 150.ms).fadeIn(),
                      const SizedBox(height: 6),
                      Text(
                        'A 6-digit code was sent to\n${widget.phone}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.78),
                          fontSize: 13,
                        ),
                      ).animate(delay: 250.ms).fadeIn(),
                    ],
                  ),
                ),
              ),

              // ── OTP form ──────────────────────────────────────────────────
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(
                            6,
                            (i) => _OtpBox(
                              controller: _controllers[i],
                              focusNode: _focusNodes[i],
                              onChanged: (v) => _onDigitEntered(i, v),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: AppColors.error, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(_error!,
                                      style: const TextStyle(
                                          color: AppColors.error,
                                          fontSize: 13)),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _verify,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: AppColors.white),
                                  )
                                : const Text('Verify OTP',
                                    style: TextStyle(fontSize: 16)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('← Back'),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'OTP expires in ${const String.fromEnvironment('OTP_MINUTES', defaultValue: '10')} minutes',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.textHint),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate(delay: 150.ms).slideY(begin: 0.1, end: 0).fadeIn(),
            ],
          ),
        ),
      ),
    );
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final void Function(String) onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 56,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        onChanged: onChanged,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
