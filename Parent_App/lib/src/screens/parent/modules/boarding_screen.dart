import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/section_scaffold.dart';

/// Boarding module — hostel details, roommates, warden contact, leave requests.
class BoardingScreen extends StatelessWidget {
  const BoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final b = SchoolSeedData.boarding;

    return SectionScaffold(
      title: 'Boarding',
      subtitle: '${b.hostelName} • ${b.roomNumber}',
      icon: Icons.night_shelter_rounded,
      accent: AppColors.modBoarding,
      headerContent: _roomCard(b),
      floatingActionButton: Builder(
        builder: (context) => FloatingActionButton.extended(
          backgroundColor: AppColors.modBoarding,
          foregroundColor: AppColors.white,
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('New leave request coming soon')),
          ),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Leave Request'),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _wardenCard(b).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 16),
          _label('Roommates'),
          const SizedBox(height: 10),
          _roommates(b.roommates).animate(delay: 80.ms).fadeIn(duration: 300.ms),
          const SizedBox(height: 20),
          _label('Meal Plan'),
          const SizedBox(height: 10),
          _mealCard(b.mealPlan).animate(delay: 140.ms).fadeIn(duration: 300.ms),
          const SizedBox(height: 20),
          _label('Leave Requests'),
          const SizedBox(height: 10),
          for (var i = 0; i < b.leaveRequests.length; i++) ...[
            _LeaveTile(request: b.leaveRequests[i])
                .animate(delay: (200 + i * 60).ms)
                .fadeIn(duration: 300.ms),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Widget _roomCard(BoardingInfo b) {
    Widget cell(String label, String value, IconData icon) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.white, size: 18),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
              Text(label,
                  style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.78),
                      fontSize: 11.5)),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          cell('Block', b.block, Icons.apartment_rounded),
          cell('Room', b.roomNumber, Icons.meeting_room_rounded),
          cell('Bed', b.bedNumber, Icons.bed_rounded),
        ],
      ),
    );
  }

  Widget _wardenCard(BoardingInfo b) {
    return Builder(
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.cardBorder),
          boxShadow: AppGradients.softShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.modBoarding.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.shield_moon_rounded,
                  color: AppColors.modBoarding),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('HOUSE WARDEN',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8)),
                  const SizedBox(height: 2),
                  Text(b.wardenName,
                      style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700)),
                  Text(b.wardenPhone,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                ],
              ),
            ),
            IconButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Calling coming soon')),
              ),
              icon: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.phone_rounded,
                    color: AppColors.success, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roommates(List<String> names) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppGradients.softShadow,
      ),
      child: Column(
        children: [
          for (var i = 0; i < names.length; i++) ...[
            if (i > 0)
              const Divider(height: 1, indent: 60, color: Color(0xFFEDF1F7)),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.modBoarding.withValues(alpha: 0.14),
                child: Text(
                  names[i].isNotEmpty ? names[i][0] : '?',
                  style: const TextStyle(
                      color: AppColors.modBoarding,
                      fontWeight: FontWeight.w700),
                ),
              ),
              title: Text(names[i],
                  style: const TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5)),
              trailing: const Icon(Icons.person_outline_rounded,
                  color: AppColors.textHint, size: 20),
            ),
          ],
        ],
      ),
    );
  }

  Widget _mealCard(String plan) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppGradients.accent(AppColors.modBoarding),
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppGradients.softShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.restaurant_rounded,
                color: AppColors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text('Active this term',
                    style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.85),
                        fontSize: 12.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(
        color: AppColors.primaryDark,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ));
}

class _LeaveTile extends StatelessWidget {
  final LeaveRequest request;
  const _LeaveTile({required this.request});

  Color get _statusColor {
    switch (request.status) {
      case 'Approved':
        return AppColors.success;
      case 'Pending':
        return AppColors.warning;
      default:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d');
    final range = request.from == request.to
        ? fmt.format(request.from)
        : '${fmt.format(request.from)} – ${fmt.format(request.to)}';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppGradients.softShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(Icons.luggage_rounded, color: _statusColor, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.reason,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700)),
                Text(range,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12.5)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(request.status.toUpperCase(),
                style: TextStyle(
                    color: _statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }
}
