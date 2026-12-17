import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Which lease money is recorded for: "Aline Uwase · Kigali Heights · A1".
/// Active leases first; ended ones too, as tenants may still owe on them.
class LeaseChoiceField extends ConsumerWidget {
  const new({
    required this.organisationId,
    required this.lease,
    required this.onChanged,
    super.key,
  });

  final String organisationId;
  final LocalLease? lease;
  final ValueChanged<LocalLease?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final leases = ref.watch(leasesProvider(organisationId)).value ?? const [];
    final tenants =
        ref.watch(tenantsProvider(organisationId)).value ?? const [];
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    String label(LocalLease lease) => [
      ?tenants
          .where((tenant) => tenant.id == lease.tenantId)
          .map((tenant) => tenant.fullName)
          .firstOrNull,
      placeLabel(
        units.where((unit) => unit.id == lease.unitId).firstOrNull,
        buildings,
      ),
      if (lease.endedOn != null) texts.leaseEndedShort,
    ].where((part) => part.isNotEmpty).join(' · ');
    final ordered = [
      ...leases.where((lease) => lease.endedOn == null),
      ...leases.where((lease) => lease.endedOn != null),
    ];
    return DropdownButtonFormField<String>(
      initialValue: lease?.id,
      isExpanded: true,
      decoration: InputDecoration(labelText: texts.leaseTitle),
      items: [
        for (final lease in ordered)
          DropdownMenuItem(
            value: lease.id,
            child: Text(label(lease), overflow: TextOverflow.ellipsis),
          ),
      ],
      validator: (id) => id == null ? texts.fieldRequired : null,
      onChanged: (id) =>
          onChanged(ordered.where((lease) => lease.id == id).firstOrNull),
    );
  }
}
