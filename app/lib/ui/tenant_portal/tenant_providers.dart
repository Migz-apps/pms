import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/billing_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The signed-in tenant's charges and payments with one landlord. Online
/// only, like the rest of the tenant side.
final FutureProviderFamily<TenantBilling, String> myBillingProvider =
    FutureProvider.autoDispose.family<TenantBilling, String>(
      (ref, organisationId) =>
          ref.read(billingApiProvider).myBilling(organisationId),
    );

/// The tenant's leases with one landlord, oldest first: what came first is
/// paid first.
List<TenantLease> leasesWith(List<TenantLease> all, String organisationId) => [
  for (final lease in all.reversed)
    if (lease.organisationId == organisationId) lease,
];

/// "From 01/01/2027", and when it ended.
String leaseDates(AppLocalizations texts, TenantLease lease) => [
  texts.leaseFrom(dayText(lease.startDate)),
  if (lease.endedOn case final ended?) texts.leaseEndedBadge(dayText(ended)),
].join(' · ');

/// What the tenant owes on a lease, or has paid in advance.
String balanceText(BuildContext context, Money balance) => moneyText(
  context,
  balance.hundredths < 0 ? Money.zero(balance.currency) - balance : balance,
);

/// The badge for where a lease's rent stands; none before anything is due.
MoneyRecordStatus? standingStatus(
  AppLocalizations texts,
  BillingRecords billing,
) => switch (rentStanding(billing.position, today())) {
  RentStanding.late => MoneyRecordStatus(
    label: texts.rentLate,
    tone: StatusTone.error,
    icon: Icons.error_outline,
  ),
  RentStanding.partial => MoneyRecordStatus(
    label: texts.rentPartial,
    tone: StatusTone.warning,
    icon: Icons.timelapse,
  ),
  RentStanding.paid => MoneyRecordStatus(
    label: texts.rentPaid,
    tone: StatusTone.success,
    icon: Icons.check_circle_outline,
  ),
  null =>
    billing.position.balance.hundredths < 0
        ? MoneyRecordStatus(label: texts.tenantCredit, tone: StatusTone.success)
        : null,
};
