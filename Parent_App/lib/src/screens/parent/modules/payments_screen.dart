import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/school_models.dart';
import '../../../services/school_seed_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/common/section_scaffold.dart';

/// Payments module — saved payment methods + transaction history.
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final payments = SchoolSeedData.payments;
    const methods = SchoolSeedData.savedMethods;
    final currency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final dateFmt = DateFormat('MMM d, yyyy • h:mm a');

    final totalPaid = payments
        .where((p) => p.successful)
        .fold<double>(0, (s, p) => s + p.amount);

    return SectionScaffold(
      title: 'Payments',
      subtitle: 'Transaction history',
      icon: Icons.account_balance_wallet_rounded,
      accent: AppColors.modPayments,
      headerContent: _totalCard(currency.format(totalPaid), payments.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionRow('Payment Methods'),
          const SizedBox(height: 10),
          ...methods.map((m) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MethodTile(method: m),
              )),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add payment method coming soon')),
              ),
              icon: const Icon(Icons.add_rounded, color: AppColors.modPayments),
              label: const Text('Add method',
                  style: TextStyle(
                      color: AppColors.modPayments,
                      fontWeight: FontWeight.w700)),
            ),
          ),
          const SizedBox(height: 8),
          _sectionRow('Recent Transactions'),
          const SizedBox(height: 10),
          for (var i = 0; i < payments.length; i++) ...[
            _PaymentTile(
              payment: payments[i],
              currency: currency,
              dateFmt: dateFmt,
            ).animate(delay: (i * 60).ms).fadeIn(duration: 300.ms),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _totalCard(String total, int count) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('TOTAL PAID THIS YEAR',
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.8),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  )),
              const SizedBox(height: 6),
              Text(total,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  )),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text('$count',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
                Text('records',
                    style: TextStyle(
                        color: AppColors.white.withValues(alpha: 0.8),
                        fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionRow(String title) => Text(
        title,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _MethodTile extends StatelessWidget {
  final SavedPaymentMethod method;
  const _MethodTile({required this.method});

  @override
  Widget build(BuildContext context) {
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
              gradient: AppGradients.accent(AppColors.modPayments),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(method.method.icon, color: AppColors.white, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(method.label,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700)),
                Text(method.method.label,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12.5)),
              ],
            ),
          ),
          if (method.isDefault)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.modPayments.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text('DEFAULT',
                  style: TextStyle(
                      color: AppColors.modPayments,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5)),
            ),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final PaymentRecord payment;
  final NumberFormat currency;
  final DateFormat dateFmt;

  const _PaymentTile({
    required this.payment,
    required this.currency,
    required this.dateFmt,
  });

  @override
  Widget build(BuildContext context) {
    final ok = payment.successful;
    final statusColor = ok ? AppColors.success : AppColors.error;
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
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              ok ? Icons.check_circle_rounded : Icons.error_rounded,
              color: statusColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(payment.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.primaryDark,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(payment.method.icon,
                        size: 13, color: AppColors.textHint),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '${payment.reference} • ${dateFmt.format(payment.date)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11.5),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            currency.format(payment.amount),
            style: TextStyle(
              color: ok ? AppColors.primaryDark : AppColors.error,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              decoration: ok ? null : TextDecoration.lineThrough,
            ),
          ),
        ],
      ),
    );
  }
}
