import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/money/add_charge_screen.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/money/billing_reversal.dart';
import 'package:pms/ui/money/billing_tiles.dart';
import 'package:pms/ui/money/payment_screen.dart';
import 'package:pms/ui/money/record_payment_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Records shown before "Show all".
const _shown = 4;

/// What a lease's tenant owes, then either the charges still unpaid or the
/// payments made and charges settled, newest first so the latest is always
/// on top. Rent invoices come from the server ahead of each due date;
/// payments and other charges are recorded here, also offline.
class LeaseBillingSection extends ConsumerStatefulWidget {
  const new({required this.lease, required this.canEdit, super.key});

  final LocalLease lease;
  final bool canEdit;

  @override
  ConsumerState<LeaseBillingSection> createState() =>
      _LeaseBillingSectionState();
}

class _LeaseBillingSectionState extends ConsumerState<LeaseBillingSection> {
  var _showAll = false;

  /// The latest payments first: what landlords check most.
  BillingView _view = BillingView.paid;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final lease = widget.lease;
    final billing = ref.watch(
      billingByLeaseProvider(lease.organisationId),
    )[lease.id];
    final canReverse = widget.canEdit && ref.watch(canReverseMoneyProvider);
    final unpaid = _view == BillingView.unpaid;
    final charges =
        (unpaid ? billing?.unpaidCharges : billing?.settledCharges)?.reversed
            .toList() ??
        const <LocalInvoice>[];
    final payments = unpaid
        ? const <LocalPayment>[]
        : billing?.payments ?? const <LocalPayment>[];
    final limited =
        !_showAll && (charges.length > _shown || payments.length > _shown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (billing == null || billing.isEmpty)
          Text(
            lease.billingStartsOn == null
                ? texts.billingNotStarted
                : texts.billingStartsOn(
                    dayText(parseDate(lease.billingStartsOn!)),
                  ),
          )
        else ...[
          ...billingSummary(context, billing),
          BillingViewChoice(
            billing: billing,
            view: _view,
            onChanged: (view) => setState(() {
              _view = view;
              _showAll = false;
            }),
          ),
          if (charges.isEmpty && payments.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Spacing.md),
              child: Text(
                unpaid ? texts.billingNothingUnpaid : texts.noPaymentsYet,
              ),
            ),
        ],
        if (payments.isNotEmpty) billingHeading(context, texts.paymentsTitle),
        for (final payment in limited ? payments.take(_shown) : payments)
          paymentTile(
            context,
            billing!,
            payment,
            onTap: () => unawaited(
              openPaymentScreen(context, payment.id, canEdit: widget.canEdit),
            ),
          ),
        if (charges.isNotEmpty) billingHeading(context, texts.chargesTitle),
        for (final invoice in limited ? charges.take(_shown) : charges)
          _chargeTile(context, billing!, invoice, canReverse),
        Wrap(
          spacing: Spacing.sm,
          children: [
            if (limited)
              TextButton(
                onPressed: () => setState(() => _showAll = true),
                child: Text(texts.showAll),
              ),
            if (widget.canEdit) ...[
              TextButton.icon(
                onPressed: () => unawaited(
                  openRecordPayment(
                    context,
                    lease.organisationId,
                    lease: lease,
                  ),
                ),
                icon: const Icon(Icons.add),
                label: Text(texts.recordPayment),
              ),
              TextButton.icon(
                onPressed: () => unawaited(openAddCharge(context, lease)),
                icon: const Icon(Icons.add),
                label: Text(texts.addCharge),
              ),
            ],
          ],
        ),
      ],
    );
  }

  /// Owners reverse a charge by tapping it, within 7 days of it being made.
  Widget _chargeTile(
    BuildContext context,
    LeaseBilling billing,
    LocalInvoice invoice,
    bool canReverse,
  ) {
    final reversible =
        canReverse &&
        !billing.reversals.containsKey(invoice.id) &&
        canStillReverse(invoice.madeAt, DateTime.now());
    return chargeTile(
      context,
      billing,
      invoice,
      onTap: reversible
          ? () => unawaited(showBillingReversal(context, invoice: invoice))
          : null,
    );
  }
}
