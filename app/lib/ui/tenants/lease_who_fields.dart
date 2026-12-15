import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The unit and the tenant of a lease. A new lease chooses them among free
/// units and current tenants; afterwards they are only shown.
class LeaseWhoFields extends ConsumerWidget {
  const new({
    required this.organisationId,
    required this.unitId,
    required this.tenantId,
    required this.onUnit,
    required this.onTenant,
    this.lease,
    super.key,
  });

  final String organisationId;
  final String? unitId;
  final String? tenantId;
  final ValueChanged<String?> onUnit;
  final ValueChanged<String?> onTenant;
  final LocalLease? lease;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final tenants =
        ref.watch(tenantsProvider(organisationId)).value ?? const [];
    final leases = ref.watch(leasesProvider(organisationId)).value ?? const [];
    String place(LocalUnit unit) => placeLabel(unit, buildings);
    if (lease case final lease?) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _fixed(
            texts.leaseUnit,
            placeLabel(
              units.where((unit) => unit.id == lease.unitId).firstOrNull,
              buildings,
            ),
          ),
          const SizedBox(height: Spacing.lg),
          _fixed(
            texts.leaseTenant,
            tenants
                    .where((tenant) => tenant.id == lease.tenantId)
                    .map((tenant) => tenant.fullName)
                    .firstOrNull ??
                '',
          ),
        ],
      );
    }
    // A unit has one active lease at a time.
    final let = {
      for (final lease in leases)
        if (lease.endedOn == null) lease.unitId,
    };
    final free = [
      for (final unit in units)
        if (unit.id == unitId || (!unit.archived && !let.contains(unit.id)))
          unit,
    ]..sort((a, b) => place(a).compareTo(place(b)));
    final current = [
      for (final tenant in tenants)
        if (tenant.id == tenantId || !tenant.archived) tenant,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Rebuilt when the choices arrive, so a unit given in advance shows.
        DropdownButtonFormField<String>(
          key: ValueKey('units ${free.length}'),
          initialValue: free.any((unit) => unit.id == unitId) ? unitId : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.leaseUnit),
          disabledHint: Text(texts.noFreeUnits),
          items: [
            for (final unit in free)
              DropdownMenuItem(value: unit.id, child: Text(place(unit))),
          ],
          validator: (id) => id == null ? texts.fieldRequired : null,
          onChanged: onUnit,
        ),
        const SizedBox(height: Spacing.lg),
        DropdownButtonFormField<String>(
          key: ValueKey('tenants ${current.length}'),
          initialValue: current.any((tenant) => tenant.id == tenantId)
              ? tenantId
              : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.leaseTenant),
          disabledHint: Text(texts.noTenantsToChoose),
          items: [
            for (final tenant in current)
              DropdownMenuItem(value: tenant.id, child: Text(tenant.fullName)),
          ],
          validator: (id) => id == null ? texts.fieldRequired : null,
          onChanged: onTenant,
        ),
      ],
    );
  }

  // Keyed by its value: the field reads it once, and it arrives from the
  // phone database after the first frame.
  Widget _fixed(String label, String value) => TextFormField(
    key: ValueKey('$label $value'),
    initialValue: value,
    enabled: false,
    decoration: InputDecoration(labelText: label),
  );
}
