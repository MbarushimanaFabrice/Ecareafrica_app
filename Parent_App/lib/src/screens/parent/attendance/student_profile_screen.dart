import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/attendance_models.dart';
import '../../../services/attendance_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

/// Profile tab — student identity card, guardian contacts, school info,
/// quick links, and attendance overview, matching "student_profile".
class StudentProfileScreen extends StatelessWidget {
  final VoidCallback? onOpenChat;

  const StudentProfileScreen({super.key, this.onOpenChat});

  @override
  Widget build(BuildContext context) {
    const profile = AttendanceSeedData.studentProfile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AttendanceAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _buildIdentityCard(profile).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _buildGuardianCard(profile.guardian)
              .animate(delay: 80.ms)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _buildSchoolCard(context, profile.school)
              .animate(delay: 160.ms)
              .fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _buildAttendanceOverview(profile)
              .animate(delay: 240.ms)
              .fadeIn(duration: 300.ms),
        ],
      ),
    );
  }

  // ── Identity ─────────────────────────────────────────────────────────

  Widget _buildIdentityCard(StudentProfile profile) {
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
            child: const Icon(Icons.face_rounded,
                size: 64, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 16),
          Text(
            profile.fullName,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profile.gradeLabel,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 14),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.fingerprint_rounded,
                    size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'ID: ${profile.studentCode}',
                  style: const TextStyle(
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

  // ── Guardian ─────────────────────────────────────────────────────────

  Widget _buildGuardianCard(GuardianContact guardian) {
    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.family_restroom_rounded,
                  color: AppColors.primaryDark, size: 22),
              SizedBox(width: 10),
              Text(
                'Parent/Guardian',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_outline_rounded,
                    color: AppColors.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (guardian.isPrimary)
                      const Text(
                        'PRIMARY CONTACT',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      guardian.name,
                      style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      guardian.relation,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _contactRow(Icons.phone_outlined, guardian.phone),
          const SizedBox(height: 8),
          _contactRow(Icons.mail_outline_rounded, guardian.email),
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

  // ── School info ──────────────────────────────────────────────────────

  Widget _buildSchoolCard(BuildContext context, SchoolInfo school) {
    Widget field(String label, Widget value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 12.5)),
          const SizedBox(height: 4),
          value,
        ],
      );
    }

    return AttendanceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.school_outlined,
                  color: AppColors.primaryDark, size: 22),
              SizedBox(width: 10),
              Text(
                'School Information',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          field(
            'School Name',
            Text(
              school.name,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 14),
          field('Principal', _contactRow(Icons.person_outline_rounded, school.principal)),
          const SizedBox(height: 14),
          field('Address', _contactRow(Icons.location_on_outlined, school.address)),
          const SizedBox(height: 14),
          field(
            'School Contact',
            Column(
              children: [
                _contactRow(Icons.phone_outlined, school.phone),
                const SizedBox(height: 8),
                _contactRow(Icons.alternate_email_rounded, school.email),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _buildQuickLinks(context),
        ],
      ),
    );
  }

  Widget _buildQuickLinks(BuildContext context) {
    void stub(String what) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$what coming soon')),
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySurface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                ),
                onPressed: () => stub('Absence reporting'),
                child: const Text('Report Absence',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD6E4F7),
                  foregroundColor: AppColors.primary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 12),
                ),
                onPressed: () => stub('Report card'),
                child: const Text('View Report Card',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              TextButton(
                onPressed: onOpenChat ?? () => stub('School calendar'),
                child: Text(
                  onOpenChat != null ? 'Message Teacher' : 'School Calendar',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Attendance overview ──────────────────────────────────────────────

  Widget _buildAttendanceOverview(StudentProfile profile) {
    Widget stat(String label, String value, DayStatus status) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: status.chipBackground,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: status.color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  color: status.color,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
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
              Icon(Icons.insert_chart_outlined_rounded,
                  color: AppColors.primaryDark, size: 22),
              SizedBox(width: 10),
              Text(
                'Attendance Overview',
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              stat('Present', '${profile.presentPercent}%', DayStatus.present),
              const SizedBox(width: 12),
              stat('Late', '${profile.lateCount}', DayStatus.late),
              const SizedBox(width: 12),
              stat('Absent', '${profile.absentCount}', DayStatus.absent),
            ],
          ),
        ],
      ),
    );
  }
}
