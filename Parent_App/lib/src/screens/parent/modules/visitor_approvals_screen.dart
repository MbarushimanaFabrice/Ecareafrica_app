import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/section_scaffold.dart';

/// Visitor Approvals module — approve or deny pickup / visit requests.
class VisitorApprovalsScreen extends StatefulWidget {
  const VisitorApprovalsScreen({super.key});

  @override
  State<VisitorApprovalsScreen> createState() => _VisitorApprovalsScreenState();
}

class _VisitorApprovalsScreenState extends State<VisitorApprovalsScreen> {
  late List<VisitorRequest> _requests;

  @override
  void initState() {
    super.initState();
    _requests = List.of(SchoolSeedData.visitorRequests);
  }

  void _setStatus(VisitorRequest r, VisitorStatus status) {
    final idx = _requests.indexOf(r);
    if (idx == -1) return;
    setState(() => _requests[idx] = r.copyWith(status: status));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${r.visitorName} ${status.label.toLowerCase()}'),
        backgroundColor: status.color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pending =
        _requests.where((r) => r.status == VisitorStatus.pending).toList();
    final resolved =
        _requests.where((r) => r.status != VisitorStatus.pending).toList();

    return SectionScaffold(
      title: 'Visitor Approvals',
      subtitle: '${pending.length} awaiting your response',
      icon: Icons.how_to_reg_rounded,
      accent: AppColors.modVisitors,
      headerContent: _statsRow(pending.length, resolved.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pending.isNotEmpty) ...[
            _label('Pending Requests'),
            const SizedBox(height: 10),
            for (var i = 0; i < pending.length; i++) ...[
              _VisitorCard(
                request: pending[i],
                onApprove: () =>
                    _setStatus(pending[i], VisitorStatus.approved),
                onDeny: () => _setStatus(pending[i], VisitorStatus.denied),
              ).animate(delay: (i * 70).ms).fadeIn(duration: 300.ms).slideY(
                    begin: 0.06,
                    end: 0,
                  ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 8),
          ],
          if (resolved.isNotEmpty) ...[
            _label('History'),
            const SizedBox(height: 10),
            for (final r in resolved) ...[
              _VisitorCard(request: r),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }

  Widget _statsRow(int pending, int resolved) {
    Widget stat(String label, int value, IconData icon) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              border:
                  Border.all(color: AppColors.white.withValues(alpha: 0.18)),
            ),
            child: Column(
              children: [
                Icon(icon, color: AppColors.white, size: 22),
                const SizedBox(height: 6),
                Text('$value',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                Text(label,
                    style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.8),
                        fontSize: 11.5)),
              ],
            ),
          ),
        );

    return Row(
      children: [
        stat('Pending', pending, Icons.hourglass_top_rounded),
        const SizedBox(width: 12),
        stat('Resolved', resolved, Icons.task_alt_rounded),
      ],
    );
  }

  Widget _label(String text) => Text(text,
      style: const TextStyle(
        color: AppColors.primaryDark,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ));
}

class _VisitorCard extends StatelessWidget {
  final VisitorRequest request;
  final VoidCallback? onApprove;
  final VoidCallback? onDeny;

  const _VisitorCard({
    required this.request,
    this.onApprove,
    this.onDeny,
  });

  @override
  Widget build(BuildContext context) {
    final pending = request.status == VisitorStatus.pending;
    final dateFmt = DateFormat('EEE, MMM d • h:mm a');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppGradients.softShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: AppGradients.accent(AppColors.modVisitors),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    request.photoInitials ?? '?',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(request.visitorName,
                        style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontSize: 16,
                            fontWeight: FontWeight.w800)),
                    Text(request.relation,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: request.status.chipBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(request.status.label.toUpperCase(),
                    style: TextStyle(
                        color: request.status.color,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _infoRow(Icons.info_outline_rounded, request.purpose),
          const SizedBox(height: 8),
          _infoRow(Icons.schedule_rounded, dateFmt.format(request.visitTime)),
          if (pending) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDeny,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Deny',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onApprove,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Approve',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 13.5)),
        ),
      ],
    );
  }
}
