import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/app_models.dart';
import '../../../models/user_context.dart';
import '../../../services/api_service.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/attendance/attendance_widgets.dart';

class FinanceScreen extends StatefulWidget {
  final ChildInfo child;

  const FinanceScreen({super.key, required this.child});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ApiFeeSummary? _summary;
  List<AppInvoice> _invoices = [];
  List<FeeTransaction> _transactions = [];
  bool _loadingSummary = true;
  bool _loadingInvoices = true;
  bool _loadingTransactions = true;
  String? _summaryError;
  String? _invoicesError;
  String? _transactionsError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    _loadSummary();
    _loadInvoices();
    _loadTransactions();
  }

  Future<void> _loadSummary() async {
    setState(() {
      _loadingSummary = true;
      _summaryError = null;
    });
    try {
      final res = await ApiService.getChildFeeSummary(widget.child.studentId);
      final data = res.data['data'] as Map<String, dynamic>;
      _summary = ApiFeeSummary.fromJson(data);
    } catch (e) {
      _summaryError = e.toString();
    }
    if (mounted) setState(() => _loadingSummary = false);
  }

  Future<void> _loadInvoices() async {
    setState(() {
      _loadingInvoices = true;
      _invoicesError = null;
    });
    try {
      final res = await ApiService.getChildInvoices(widget.child.studentId);
      final data = res.data['data'] as List;
      _invoices = data
          .map((j) => AppInvoice.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _invoicesError = e.toString();
    }
    if (mounted) setState(() => _loadingInvoices = false);
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _loadingTransactions = true;
      _transactionsError = null;
    });
    try {
      final res = await ApiService.getChildTransactions(widget.child.studentId);
      final data = res.data['data'] as List;
      _transactions = data
          .map((j) => FeeTransaction.fromJson(j as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _transactionsError = e.toString();
    }
    if (mounted) setState(() => _loadingTransactions = false);
  }

  @override
  Widget build(BuildContext context) {
    final currency = _summary?.currency ?? 'RWF';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Finance'),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'Fees'),
            Tab(text: 'Invoices'),
            Tab(text: 'Payments'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeesTab(currency),
          _buildInvoicesTab(),
          _buildTransactionsTab(),
        ],
      ),
    );
  }

  Widget _buildFeesTab(String currency) {
    if (_loadingSummary) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_summaryError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text('Could not load fee info', style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    final s = _summary!;
    return RefreshIndicator(
      onRefresh: _loadSummary,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AttendanceCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Fee Balance',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text(
                  '$currency ${_formatAmount(s.balance)}',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: double.tryParse(s.balance) != null &&
                            double.parse(s.balance) > 0
                        ? Colors.red
                        : Colors.green,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _summaryChip('Total Due', '$currency ${_formatAmount(s.totalDue)}', AppColors.primaryDark),
                    _summaryChip('Total Paid', '$currency ${_formatAmount(s.totalPaid)}', Colors.green),
                  ],
                ),
              ],
            ),
          ).animate().fadeIn(duration: 300.ms),
          const SizedBox(height: 8),
          Text('Fee Assignments',
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...s.assignments.map((a) => _buildFeeAssignmentCard(a)),
        ],
      ),
    );
  }

  Widget _summaryChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: color)),
      ],
    );
  }

  Widget _buildFeeAssignmentCard(FeeAssignment a) {
    final statusColors = {
      'paid': Colors.green,
      'unpaid': Colors.red,
      'partial': Colors.orange,
      'waived': Colors.grey,
      'overdue': Colors.red.shade700,
    };
    final statusColor = statusColors[a.status] ?? AppColors.textSecondary;

    return AttendanceCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(a.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(a.status.toUpperCase(),
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _feeField('Due', '${a.currency} ${_formatAmount(a.amountDue)}'),
              const SizedBox(width: 16),
              _feeField('Paid', '${a.currency} ${_formatAmount(a.amountPaid)}'),
              const SizedBox(width: 16),
              _feeField('Balance', '${a.currency} ${_formatAmount(a.balance)}',
                  bold: true),
            ],
          ),
          if (a.dueDate != null) ...[
            const SizedBox(height: 6),
            Text('Due: ${a.dueDate}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _feeField(String label, String value, {bool bold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13)),
      ],
    );
  }

  Widget _buildInvoicesTab() {
    if (_loadingInvoices) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_invoicesError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text('Could not load invoices',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    if (_invoices.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 64, color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text('No invoices yet',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadInvoices,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _invoices.length,
        itemBuilder: (_, i) => _buildInvoiceCard(_invoices[i]),
      ),
    );
  }

  Widget _buildInvoiceCard(AppInvoice inv) {
    final statusColors = {
      'draft': Colors.grey,
      'pending': Colors.orange,
      'partially_paid': Colors.blue,
      'paid': Colors.green,
      'cancelled': Colors.red,
    };
    final statusColor = statusColors[inv.status] ?? AppColors.textSecondary;

    return AttendanceCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openInvoiceDetail(inv),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(inv.invoiceNumber,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(inv.status.replaceAll('_', ' ').toUpperCase(),
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: statusColor)),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: AppColors.textSecondary),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('${inv.currency} ${_formatAmount(inv.total)}',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800)),
                const Spacer(),
                Text('Balance: ${inv.currency} ${_formatAmount(inv.balance)}',
                    style: TextStyle(
                        fontSize: 12,
                        color: double.tryParse(inv.balance) != null &&
                                double.parse(inv.balance) > 0
                            ? Colors.red
                            : Colors.green)),
              ],
            ),
            const SizedBox(height: 6),
            Text('Issue: ${inv.issueDate}  |  Due: ${inv.dueDate}',
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionsTab() {
    if (_loadingTransactions) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_transactionsError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text('Could not load payment history',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    if (_transactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.payments_outlined,
                size: 64, color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 12),
            Text('No payments recorded yet',
                style: TextStyle(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadTransactions,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _transactions.length,
        itemBuilder: (_, i) => _buildTransactionCard(_transactions[i]),
      ),
    );
  }

  Widget _buildTransactionCard(FeeTransaction t) {
    final date = _formatDate(t.paidAt);
    final methodIcons = {
      'cash': Icons.money,
      'mtn_momo': Icons.phone_android,
      'airtel_money': Icons.phone_android,
      'bank_transfer': Icons.account_balance,
      'cheque': Icons.receipt,
    };
    return AttendanceCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(methodIcons[t.paymentMethod] ?? Icons.payment,
                color: Colors.green, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${t.currency} ${_formatAmount(t.amount)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text(t.receiptNumber,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
                Text(date,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 11)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(t.paymentMethod.replaceAll('_', ' '),
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark)),
          ),
        ],
      ),
    );
  }

  void _openInvoiceDetail(AppInvoice inv) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _InvoiceDetailScreen(
          child: widget.child,
          invoice: inv,
          currency: _summary?.currency ?? 'RWF',
        ),
      ),
    );
  }

  String _formatAmount(String amount) {
    final parsed = double.tryParse(amount);
    if (parsed == null) return amount;
    return NumberFormat('#,##0.##', 'en_US').format(parsed);
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('dd MMM yyyy, HH:mm').format(dt);
  }
}

class _InvoiceDetailScreen extends StatelessWidget {
  final ChildInfo child;
  final AppInvoice invoice;
  final String currency;

  const _InvoiceDetailScreen({
    required this.child,
    required this.invoice,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(invoice.invoiceNumber),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AttendanceCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Total',
                    style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text('$currency ${_fmt(invoice.total)}',
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _infoChip('Paid', '$currency ${_fmt(invoice.amountPaid)}',
                        Colors.green),
                    _infoChip('Balance', '$currency ${_fmt(invoice.balance)}',
                        Colors.red),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AttendanceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Invoice Details',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                _detailRow('Invoice #', invoice.invoiceNumber),
                _detailRow('Issue Date', invoice.issueDate),
                _detailRow('Due Date', invoice.dueDate),
                _detailRow('Status', invoice.status.replaceAll('_', ' ')),
                if (invoice.notes != null && invoice.notes!.isNotEmpty)
                  _detailRow('Notes', invoice.notes!),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AttendanceCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Line Items',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 12),
                ...invoice.items.map(
                    (item) => _itemRow(item.label, item.amount)),
                const Divider(height: 24),
                _itemRow('Subtotal', invoice.subtotal, bold: true),
                if (double.tryParse(invoice.discount) != null &&
                    double.parse(invoice.discount) > 0)
                  _itemRow('Discount', '-${invoice.discount}', bold: true),
                if (double.tryParse(invoice.previousBalance) != null &&
                    double.parse(invoice.previousBalance) > 0)
                  _itemRow('Previous Balance', invoice.previousBalance,
                      bold: true),
                if (double.tryParse(invoice.lateCharges) != null &&
                    double.parse(invoice.lateCharges) > 0)
                  _itemRow('Late Charges', invoice.lateCharges, bold: true),
                const Divider(height: 24),
                _itemRow('Total', invoice.total,
                    bold: true, total: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(String label, String value, Color color) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text('$label: ',
              style:
                  TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Expanded(
            child: Text(value,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _itemRow(String label, String amount,
      {bool bold = false, bool total = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontWeight: total
                        ? FontWeight.w800
                        : bold
                            ? FontWeight.w700
                            : FontWeight.w500,
                    fontSize: total ? 16 : 13)),
          ),
          Text('$currency ${_fmt(amount)}',
              style: TextStyle(
                  fontWeight:
                      total ? FontWeight.w800 : FontWeight.w600,
                  fontSize: total ? 16 : 13)),
        ],
      ),
    );
  }

  String _fmt(String amt) {
    final parsed = double.tryParse(amt);
    if (parsed == null) return amt;
    return NumberFormat('#,##0.##', 'en_US').format(parsed);
  }
}
