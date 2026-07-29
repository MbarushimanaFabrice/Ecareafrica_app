import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/attendance_models.dart';
import '../../../services/attendance_seed_data.dart';
import '../../../services/auth_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

/// Profile tab — student identity card, guardian contacts, school info,
/// quick links, and attendance overview, matching "student_profile".
class StudentProfileScreen extends StatelessWidget {
  final VoidCallback? onOpenChat;
  final VoidCallback? onViewGrades;
  final VoidCallback? onViewTimetable;
  final VoidCallback? onRequestLeave;
  final VoidCallback? onViewFinance;
  final VoidCallback? onViewNotifications;

  const StudentProfileScreen({
    super.key,
    this.onOpenChat,
    this.onViewGrades,
    this.onViewTimetable,
    this.onRequestLeave,
    this.onViewFinance,
    this.onViewNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final profile = AttendanceSeedData.studentProfile;
    final ctx = AuthService.instance.userContext;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AttendanceAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildParentIdentityCard(ctx).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _buildChildInfo(ctx)
              .animate(delay: 80.ms)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _buildQuickLinks(context)
              .animate(delay: 160.ms)
              .fadeIn(duration: 300.ms),
        ],
      ),
    );
  }

  Widget _buildParentIdentityCard(context) {
    final ctx = AuthService.instance.userContext;
    return AttendanceCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: Column(
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primarySurface,
              border: Border.all(color: AppColors.primaryLight, width: 3),
            ),
            child: const Icon(Icons.person_rounded,
                size: 64, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 16),
          Text(
            ctx?.fullName ?? 'Parent',
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          if (ctx?.phone != null)
            Text(
              ctx!.phone!,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 15),
            ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }

  Widget _buildChildInfo(context) {
    final ctx = AuthService.instance.userContext;
    final children = ctx?.children ?? [];

    if (children.isEmpty) {
      return AttendanceCard(
        padding: const EdgeInsets.all(20),
        child: const Center(
          child: Text('No children linked to your account',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.children_rounded,
                  color: AppColors.primaryDark, size: 22),
              SizedBox(width: 10),
              Text(
                'My Children',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children.map((child) {
            final classInfo = child.classInfo;
            final sectionInfo = child.section;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.face_rounded,
                        color: AppColors.primaryDark),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(child.fullName,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                                fontSize: 16)),
                        if (classInfo != null || sectionInfo != null)
                          Text(
                            '${classInfo?.name ?? ''} ${sectionInfo?.fullName ?? ''}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Links',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _quickLinkButton(
            icon: Icons.grade_outlined,
            label: 'View Grades',
            color: AppColors.primaryDark,
            onTap: onViewGrades,
          ),
          const SizedBox(height: 10),
          _quickLinkButton(
            icon: Icons.calendar_month_outlined,
            label: 'View Timetable',
            color: AppColors.primary,
            onTap: onViewTimetable,
          ),
          const SizedBox(height: 10),
          _quickLinkButton(
            icon: Icons.logout_outlined,
            label: 'Request Leave',
            color: const Color(0xFFF59E0B),
            onTap: onRequestLeave,
          ),
          const SizedBox(height: 10),
          _quickLinkButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: 'Message Teacher',
            color: const Color(0xFF22C55E),
            onTap: onOpenChat,
          ),
          const SizedBox(height: 10),
          _quickLinkButton(
            icon: Icons.account_balance_wallet_outlined,
            label: 'Finance',
            color: const Color(0xFF8B5CF6),
            onTap: onViewFinance,
          ),
          const SizedBox(height: 10),
          _quickLinkButton(
            icon: Icons.notifications_outlined,
            label: 'Notifications',
            color: const Color(0xFFEC4899),
            onTap: onViewNotifications,
          ),
        ],
      ),
    );
  }

  Widget _quickLinkButton({
    required IconData icon,
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withValues(alpha: 0.1),
          foregroundColor: color,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
