import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/adaptive_list.dart';
import '../../../shared/widgets/role_guard.dart';
import '../../../shared/widgets/status_chip.dart';
import '../models/payment_transaction.dart';
import '../providers/payment_provider.dart';

/// Lightweight payments listing screen - shared by all three roles.
/// (RoleGuard hides destructive actions for non-admins.)
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentProvider>().fetchPaymentHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PaymentProvider>();
    final currency = NumberFormat.simpleCurrency();
    final dateFmt = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Payments')),
      body: Padding(
        padding: AppTheme.pagePadding,
        child: _buildBody(provider, currency, dateFmt),
      ),
    );
  }

  Widget _buildBody(
    PaymentProvider provider,
    NumberFormat currency,
    DateFormat dateFmt,
  ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.hasError) {
      return Center(child: Text(provider.errorMessage!));
    }

    return AdaptiveList<PaymentTransaction>(
      items: provider.transactions,
      columns: [
        AdaptiveColumn(
          label: 'Student',
          cellBuilder: (t) => Text(t.studentName),
        ),
        AdaptiveColumn(
          label: 'Amount',
          numeric: true,
          cellBuilder: (t) => Text(currency.format(t.amount)),
        ),
        AdaptiveColumn(
          label: 'Due',
          cellBuilder: (t) => Text(dateFmt.format(t.dueDate)),
        ),
        AdaptiveColumn(
          label: 'Status',
          cellBuilder: (t) => _statusChip(t.status),
        ),
        AdaptiveColumn(
          label: '',
          cellBuilder: (t) => RoleGuard.adminOnly(
            child: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: () =>
                  context.read<PaymentProvider>().deletePayment(t.id),
            ),
          ),
        ),
      ],
      mobileCardBuilder: (context, t) => Card(
        child: ListTile(
          title: Text(t.studentName),
          subtitle: Text(
            '${currency.format(t.amount)} · Due ${dateFmt.format(t.dueDate)}',
          ),
          trailing: _statusChip(t.status),
        ),
      ),
      emptyPlaceholder: const Text('No payments recorded yet.'),
    );
  }

  Widget _statusChip(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.paid:
        return const StatusChip(
          label: 'Paid',
          kind: StatusKind.success,
          icon: Icons.check_circle_outline,
        );
      case PaymentStatus.pending:
        return const StatusChip(
          label: 'Pending',
          kind: StatusKind.warning,
          icon: Icons.schedule,
        );
      case PaymentStatus.overdue:
        return const StatusChip(
          label: 'Overdue',
          kind: StatusKind.danger,
          icon: Icons.error_outline,
        );
      case PaymentStatus.refunded:
        return const StatusChip(
          label: 'Refunded',
          kind: StatusKind.neutral,
          icon: Icons.undo,
        );
    }
  }
}
