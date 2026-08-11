import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../models/app_models.dart';
import '../../../models/user_context.dart';
import '../../../providers/selected_child_provider.dart';
import '../../../services/api_service.dart';
import '../../../services/auth_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';
import '../../auth/teacher_parent_login_screen.dart';

/// Profile tab — the signed-in parent, their linked children, and the school,
/// all read from `/app/parent/profile`. Also hosts the sign-out action.
class StudentProfileScreen extends StatefulWidget {
  final VoidCallback? onOpenChat;

  const StudentProfileScreen({super.key, this.onOpenChat});

  @override
  State<StudentProfileScreen> createState() => _StudentProfileScreenState();
}

class _StudentProfileScreenState extends State<StudentProfileScreen> {
  ApiParentProfile? _profile;
  List<ChildInfo> _children = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ApiService.getParentProfile();
      final data = res.data['data'] as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _profile = ApiParentProfile.fromJson(data);
        _children = (data['children'] as List? ?? [])
            .map((c) => ChildInfo.fromJson(c as Map<String, dynamic>))
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load your profile. Pull down to retry.';
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
            'You will need your phone number and a new verification code to sign back in.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await AuthService.instance.clearSession();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const TeacherParentLoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AttendanceAppBar(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final profile = _profile;
    if (profile == null) {
      // RefreshIndicator needs a scrollable child for pull-to-retry to work.
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 80, 16, 24),
        children: [
          const Icon(Icons.cloud_off_rounded,
              size: 56, color: AppColors.textSecondary),
          const SizedBox(height: 16),
          Text(
            _error ?? 'Profile unavailable.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _identityCard(profile).animate().fadeIn(duration: 300.ms),
        const SizedBox(height: 16),
        _contactCard(profile).animate(delay: 80.ms).fadeIn(duration: 300.ms),
        const SizedBox(height: 16),
        _childrenCard().animate(delay: 160.ms).fadeIn(duration: 300.ms),
        if (profile.school != null) ...[
          const SizedBox(height: 16),
          _schoolCard(profile.school!)
              .animate(delay: 240.ms)
              .fadeIn(duration: 300.ms),
        ],
        const SizedBox(height: 24),
        _logoutButton().animate(delay: 320.ms).fadeIn(duration: 300.ms),
      ],
    );
  }

  // ── Identity ─────────────────────────────────────────────────────────

  Widget _identityCard(ApiParentProfile profile) {
    return AttendanceCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 110,
            height: 110,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySurface,
              border: Border.all(color: AppColors.primaryLight, width: 3),
            ),
            child: Text(
              profile.initials,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 40,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (profile.relationship != null &&
              profile.relationship!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              profile.relationship!,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 15),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_user_rounded,
                    size: 18, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Parent / Guardian',
                  style: TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Contact ──────────────────────────────────────────────────────────

  Widget _contactCard(ApiParentProfile profile) {
    final rows = <Widget>[
      if (profile.phone != null && profile.phone!.isNotEmpty)
        _contactRow(Icons.phone_outlined, profile.phone!),
      if (profile.phoneAlt != null && profile.phoneAlt!.isNotEmpty)
        _contactRow(Icons.phone_android_rounded, profile.phoneAlt!),
      if (profile.email != null && profile.email!.isNotEmpty)
        _contactRow(Icons.mail_outline_rounded, profile.email!),
      if (profile.address != null && profile.address!.isNotEmpty)
        _contactRow(Icons.location_on_outlined, profile.address!),
      if (profile.occupation != null && profile.occupation!.isNotEmpty)
        _contactRow(Icons.work_outline_rounded, profile.occupation!),
    ];

    return _sectionCard(
      icon: Icons.contact_page_outlined,
      title: 'My Details',
      child: rows.isEmpty
          ? const Text('No contact details on file.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14))
          : Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  rows[i],
                ],
              ],
            ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 14.5)),
        ),
      ],
    );
  }

  // ── Children ─────────────────────────────────────────────────────────

  Widget _childrenCard() {
    final selectedId = context.watch<SelectedChildProvider>().selectedStudentId;

    return _sectionCard(
      icon: Icons.family_restroom_rounded,
      title: _children.length == 1 ? 'My Child' : 'My Children',
      child: _children.isEmpty
          ? const Text('No students are linked to your number yet.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14))
          : Column(
              children: [
                for (var i = 0; i < _children.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _childRow(_children[i],
                      isSelected: _children[i].studentId == selectedId),
                ],
              ],
            ),
    );
  }

  Widget _childRow(ChildInfo child, {required bool isSelected}) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.read<SelectedChildProvider>().select(child),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primarySurface.withValues(alpha: 0.6)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.face_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.fullName,
                    style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    child.classLabel,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                  if (child.studentIdNumber != null &&
                      child.studentIdNumber!.isNotEmpty)
                    Text(
                      'ID: ${child.studentIdNumber}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 12),
                    ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.primary, size: 20),
          ],
        ),
      ),
    );
  }

  // ── School ───────────────────────────────────────────────────────────

  Widget _schoolCard(ApiSchoolInfo school) {
    return _sectionCard(
      icon: Icons.school_outlined,
      title: 'School Information',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            school.name,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (school.location.isNotEmpty) ...[
            const SizedBox(height: 12),
            _contactRow(Icons.location_on_outlined, school.location),
          ],
          if (school.phone != null && school.phone!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _contactRow(Icons.phone_outlined, school.phone!),
          ],
          if (school.email != null && school.email!.isNotEmpty) ...[
            const SizedBox(height: 10),
            _contactRow(Icons.alternate_email_rounded, school.email!),
          ],
          if (widget.onOpenChat != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onPressed: widget.onOpenChat,
                icon: const Icon(Icons.chat_rounded, size: 18),
                label: const Text('Message Teacher',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Shared chrome ────────────────────────────────────────────────────

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primaryDark, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFEF4444),
          side: const BorderSide(color: Color(0xFFEF4444)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: _logout,
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: const Text('Sign Out',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      ),
    );
  }
}
