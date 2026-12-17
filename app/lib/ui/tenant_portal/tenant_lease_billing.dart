import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/money/billing_tiles.dart';
import 'package:pms/ui/tenant_portal/my_payment_screen.dart';

/// What the tenant owes on one lease, then either the charges still to pay,
/// oldest first (what came first is paid first), or the payments made and
/// charges settled, newest first, as the landlord sees them.
class TenantLeaseBilling extends StatefulWidget {
  const new({required this.lease, required this.billing, super.key});

  final TenantLease lease;
  final TenantBilling billing;

  @override
  State<TenantLeaseBilling> createState() => _TenantLeaseBillingState();
}

class _TenantLeaseBillingState extends State<TenantLeaseBilling> {
  /// Until the tenant chooses: what is unpaid, if anything is.
  BillingView? _view;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final lease = widget.lease;
    final records = widget.billing.of(lease.id, lease.rent.currency);
    if (records.isEmpty) return Text(texts.tenantNothingBilled);
    final view =
        _view ??
        (records.unpaidCharges.isEmpty ? BillingView.paid : BillingView.unpaid);
    final unpaid = view == BillingView.unpaid;
    final charges = unpaid
        ? records.unpaidCharges
        : records.settledCharges.reversed.toList();
    final payments = unpaid
        ? const <LocalPayment>[]
        : records.payments.reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...billingSummary(context, records),
        BillingViewChoice(
          billing: records,
          view: view,
          onChanged: (view) => setState(() => _view = view),
        ),
        if (charges.isEmpty && payments.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.md),
            child: Text(
              unpaid ? texts.billingNothingUnpaid : texts.noPaymentsYet,
            ),
          ),
        if (payments.isNotEmpty) billingHeading(context, texts.paymentsTitle),
        for (final payment in payments)
          paymentTile(
            context,
            records,
            payment,
            onTap: () => unawaited(
              openMyPayment(context, lease: lease, billing: records, payment),
            ),
          ),
        if (charges.isNotEmpty) billingHeading(context, texts.chargesTitle),
        for (final invoice in charges) chargeTile(context, records, invoice),
      ],
    );
  }
}
