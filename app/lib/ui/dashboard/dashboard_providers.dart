import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:pms/data/models/allocation.dart';
import 'package:pms/data/models/dashboard.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The billing position of each of the organisation's leases, by lease ID.
final ProviderFamily<Map<String, Position>, String> positionsProvider = Provider
    .autoDispose
    .family<Map<String, Position>, String>(
      (ref, organisationId) => {
        for (final MapEntry(:key, :value)
            in ref.watch(billingByLeaseProvider(organisationId)).entries)
          key: value.position,
      },
    );

/// Where each unit of the organisation stands, by unit ID, for owners and
/// managers: the dashboard and the buildings' grids read the same answer.
final ProviderFamily<Map<String, UnitState>, String> unitStatesProvider =
    Provider.autoDispose.family<Map<String, UnitState>, String>(
      (ref, organisationId) => unitStates(
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [],
        ref.watch(leasesProvider(organisationId)).value ?? const [],
        ref.watch(positionsProvider(organisationId)),
        today(),
      ),
    );

/// The badge of a unit's state; null for a let unit with nothing due yet.
RentStatus? rentStatusFor(UnitState state) => switch (state) {
  UnitState.paid => RentStatus.paid,
  UnitState.partial => RentStatus.partial,
  UnitState.late => RentStatus.late,
  UnitState.vacant => RentStatus.vacant,
  UnitState.let => null,
};

/// How many units have each badge among [states].
Map<RentStatus, int> statusCounts(Iterable<UnitState> states) => {
  for (final MapEntry(:key, :value) in countStates(states).entries)
    ?rentStatusFor(key): value,
};
