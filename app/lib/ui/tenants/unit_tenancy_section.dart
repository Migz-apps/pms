import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/tenants/lease_form_screen.dart';
import 'package:pms/ui/tenants/lease_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Who rents a unit. Owners and managers see its lease and can add one when
/// it is free; staff see the tenant's name and phone only (their phones
/// receive no leases).
class UnitTenancySection extends ConsumerWidget {
  const new({required this.unit, required this.canEdit, super.key});

  final LocalUnit unit;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final tenants =
        ref.watch(tenantsProvider(unit.organisationId)).value ?? const [];
    if (!canEdit) {
      final renting = [
        for (final tenant in tenants)
          if (tenant.currentUnitId == unit.id) tenant,
      ];
      if (renting.isEmpty) return const _Vacant();
      return Column(
        children: [
          for (final tenant in renting)
            FactRow(
              label: tenant.fullName,
              value: tenant.phone ?? texts.notSet,
            ),
        ],
      );
    }
    final lease = ref.watch(unitLeaseProvider(unit.id)).value;
    if (lease == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Vacant(),
          if (!unit.archived)
            TextButton.icon(
              onPressed: () => unawaited(
                openLeaseForm(context, unit.organisationId, unitId: unit.id),
              ),
              icon: const Icon(Icons.add),
              label: Text(texts.addLease),
            ),
        ],
      );
    }
    final name = tenants
        .where((tenant) => tenant.id == lease.tenantId)
        .map((tenant) => tenant.fullName)
        .firstOrNull;
    final rent = Money.fromText(lease.rentAmount, lease.rentCurrency);
    final period = RentPeriod.fromMonths(lease.rentPeriodMonths);
    final status = rentStatusOf(
      ref.watch(billingByLeaseProvider(unit.organisationId))[lease.id],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Where the rent stands, before anything else about the tenant.
        if (status != null) RentStatusBadge(status: status),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.person_outline),
          title: Text(name ?? ''),
          subtitle: Text(
            '${moneyText(context, rent)} · ${rentPeriodLabel(texts, period)}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              unawaited(openLeaseScreen(context, lease.id, canEdit: true)),
        ),
      ],
    );
  }
}

class _Vacant extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Align(
    alignment: AlignmentDirectional.centerStart,
    child: RentStatusBadge(status: RentStatus.vacant),
  );
}
