import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../models/app_models.dart';
import '../../../models/user_context.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

/// Student identity screen for one child — name, class, admission ID and a
/// live attendance breakdown from `/app/parent/children/:id/attendance`.
class ChildProfileScreen extends StatefulWidget {
  final ChildInfo child;

  const ChildProfileScreen({super.key, required this.child});

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  List<ApiAttendanceRecord> _records = const [];
  ApiFeeSummary? _fees;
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
      // Fees are supplementary — a school with no fee module configured still
      // gets a working profile, so its failure must not blank the whole screen.
      final results = await Future.wait([
        ApiService.getChildAttendance(widget.child.studentId),
        ApiService.getChildFeeSummary(widget.child.studentId)
            .then<Object?>((r) => r)
            .catchError((_) => null),
      ]);

      final attendance = (results[0] as dynamic).data['data'] as List? ?? [];
      final feeRes = results[1];

      if (!mounted) return;
      setState(() {
        _records = attendance
            .map((r) =>
                ApiAttendanceRecord.fromJson(r as Map<String, dynamic>))
            .toList();
        _fees = feeRes == null
            ? null
            : ApiFeeSummary.fromJson(
                (feeRes as dynamic).data['data'] as Map<String, dynamic>);
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load this student. Pull down to retry.';
        _loading = false;
      });
    }
  }

  int _count(String status) =>
      _records.where((r) => r.status.toLowerCase() == status).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        title: const Text('Student Profile'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _identityCard().animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 16),
                  _detailsCard().animate(delay: 80.ms).fadeIn(duration: 300.ms),
                  const SizedBox(height: 16),
                  _attendanceCard()
                      .animate(delay: 160.ms)
                      .fadeIn(duration: 300.ms),
                  if (_fees != null) ...[
                    const SizedBox(height: 16),
                    _feesCard(_fees!)
                        .animate(delay: 240.ms)
                        .fadeIn(duration: 300.ms),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _identityCard() {
    final child = widget.child;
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
            child.fullName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            child.classLabel,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 15),
          ),
          if (child.studentIdNumber != null &&
              child.studentIdNumber!.isNotEmpty) ...[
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
                    'ID: ${child.studentIdNumber}',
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
        ],
      ),
    );
  }

  Widget _detailsCard() {
    final child = widget.child;
    final rows = <Widget>[
      if (child.gender != null && child.gender!.isNotEmpty)
        _row(Icons.wc_rounded, 'Gender', _titleCase(child.gender!)),
      if (child.dateOfBirth != null && child.dateOfBirth!.isNotEmpty)
        _row(Icons.cake_outlined, 'Date of Birth',
            _formatDate(child.dateOfBirth!)),
      if (child.studentType != null && child.studentType!.isNotEmpty)
        _row(Icons.badge_outlined, 'Student Type',
            _titleCase(child.studentType!)),
      if (child.section != null)
        _row(Icons.groups_outlined, 'Section', child.section!.fullName),
    ];

    return _sectionCard(
      icon: Icons.info_outline_rounded,
      title: 'Student Details',
      child: rows.isEmpty
          ? const Text('No additional details on file.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14))
          : Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  rows[i],
                ],
              ],
            ),
    );
  }

  Widget _attendanceCard() {
    final total = _records.length;
    final present = _count('present');
    final rate = total == 0 ? 0 : ((present / total) * 100).round();

    Widget stat(String label, String value, Color color, Color bg) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                    color: color, fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      );
    }

    return _sectionCard(
      icon: Icons.insert_chart_outlined_rounded,
      title: 'Attendance Overview',
      child: total == 0
          ? const Text('No attendance has been recorded yet.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14))
          : Column(
              children: [
                Row(
                  children: [
                    stat('Present', '$rate%', const Color(0xFF15803D),
                        const Color(0xFFDCFCE7)),
                    const SizedBox(width: 12),
                    stat('Late', '${_count('late')}',
                        const Color(0xFFB45309), const Color(0xFFFEF3C7)),
                    const SizedBox(width: 12),
                    stat('Absent', '${_count('absent')}',
                        const Color(0xFFB91C1C), const Color(0xFFFEE2E2)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Based on $total recorded ${total == 1 ? 'session' : 'sessions'}.',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12.5),
                ),
              ],
            ),
    );
  }

  Widget _feesCard(ApiFeeSummary fees) {
    return _sectionCard(
      icon: Icons.receipt_long_outlined,
      title: 'Fees',
      child: Column(
        children: [
          _row(Icons.summarize_outlined, 'Total Due',
              '${fees.currency} ${fees.totalDue}'),
          const SizedBox(height: 12),
          _row(Icons.check_circle_outline_rounded, 'Total Paid',
              '${fees.currency} ${fees.totalPaid}'),
          const SizedBox(height: 12),
          _row(Icons.account_balance_wallet_outlined, 'Balance',
              '${fees.currency} ${fees.balance}'),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14)),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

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

  String _titleCase(String v) =>
      v.isEmpty ? v : v[0].toUpperCase() + v.substring(1);

  String _formatDate(String iso) {
    final parsed = DateTime.tryParse(iso);
    if (parsed == null) return iso;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }
}
