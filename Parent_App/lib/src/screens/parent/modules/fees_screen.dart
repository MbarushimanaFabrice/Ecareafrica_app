import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/section_scaffold.dart';

/// Fees module — outstanding balance overview + itemized fee breakdown.
class FeesScreen extends StatelessWidget {
  const FeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final summary = SchoolSeedData.feeSummary;
    final items = SchoolSeedData.feeItems;
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final dateFmt = DateFormat('MMM d, yyyy');

    return SectionScaffold(
      title: 'Fees',
      subtitle: summary.term,
      icon: Icons.receipt_long_rounded,
      accent: AppColors.modFees,
      headerContent: _balanceCard(summary, currency, dateFmt),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Fee Breakdown'),
          const SizedBox(height: 10),
          for (var i = 0; i < items.length; i++) ...[
            _FeeTile(item: items[i], currency: currency, dateFmt: dateFmt)
                .animate(delay: (i * 60).ms)
                .fadeIn(duration: 300.ms)
                .slideY(begin: 0.06, end: 0),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _balanceCard(
      FeeSummary s, NumberFormat currency, DateFormat dateFmt) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'OUTSTANDING BALANCE',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.8),
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            currency.format(s.outstanding),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: s.paidRatio,
              minHeight: 8,
              backgroundColor: AppColors.white.withValues(alpha: 0.25),
              valueColor:
                  const AlwaysStoppedAnimation(Color(0xFF7BE495)),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${currency.format(s.totalPaid)} paid',
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.9),
                  fontSize: 12.5,
                ),
              ),
              Text(
                'of ${currency.format(s.totalBilled)}',
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.75),
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.event_rounded,
                  size: 17, color: AppColors.white),
              const SizedBox(width: 8),
              Text(
                'Next due ${dateFmt.format(s.nextDueDate)}',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              _payButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _payButton() {
    return Builder(
      builder: (context) => ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.modFees,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment flow coming soon')),
        ),
        icon: const Icon(Icons.bolt_rounded, size: 18),
        label: const Text('Pay Now',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _FeeTile extends StatelessWidget {
  final FeeItem item;
  final NumberFormat currency;
  final DateFormat dateFmt;

  const _FeeTile({
    required this.item,
    required this.currency,
    required this.dateFmt,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: item.status.chipBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_iconFor(item.category),
                color: item.status.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(
                  item.balance > 0
                      ? 'Due ${dateFmt.format(item.dueDate)}'
                      : 'Fully paid',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12.5),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currency.format(item.balance > 0 ? item.balance : item.amount),
                style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontSize: 15,
                    fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: item.status.chipBackground,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.status.label.toUpperCase(),
                  style: TextStyle(
                    color: item.status.color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'Tuition':
        return Icons.school_rounded;
      case 'Boarding':
        return Icons.bed_rounded;
      case 'Transport':
        return Icons.directions_bus_rounded;
      case 'Activities':
        return Icons.sports_soccer_rounded;
      default:
        return Icons.receipt_rounded;
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.primaryDark,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
