import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/money.dart';

List<T> _list<T>(Object? rows, T Function(Json json) item) => [
  for (final row in (rows! as List<dynamic>).cast<Json>()) item(row),
];

/// Why and when a money record was undone; null when it was not.
class ReversalInfo {
  const new({required this.reason, required this.reversedOn});

  static ReversalInfo? fromJson(Object? json) => json is! Json
      ? null
      : ReversalInfo(
          reason: json['reason'] as String,
          reversedOn: dayOf(json['reversed_on'])!,
        );

  final String reason;
  final DateTime reversedOn;
}

class PersonSummary {
  const new({
    required this.person,
    required this.createdAt,
    required this.isActive,
    required this.deleted,
    required this.platformTeam,
  });

  factory fromJson(Json json) => PersonSummary(
    person: PersonRef.fromJson(json),
    createdAt: momentOf(json['created_at'])!,
    isActive: json['is_active'] as bool,
    deleted: json['deleted'] as bool,
    platformTeam: json['platform_team'] as bool,
  );

  final PersonRef person;
  final DateTime createdAt;
  final bool isActive;
  final bool deleted;
  final bool platformTeam;
}

class BuildingSummary {
  const new({
    required this.id,
    required this.name,
    required this.address,
    required this.organisation,
    required this.archived,
  });

  factory fromJson(Json json) => BuildingSummary(
    id: json['id'] as String,
    name: json['name'] as String,
    address: json['address'] as String,
    organisation: OrganisationRef.fromJson(json['organisation'] as Json),
    archived: json['archived'] as bool,
  );

  final String id;
  final String name;
  final String address;
  final OrganisationRef organisation;
  final bool archived;
}

class LeaseSummary {
  const new({
    required this.id,
    required this.tenant,
    required this.place,
    required this.startDate,
    required this.endedOn,
  });

  factory fromJson(Json json) => LeaseSummary(
    id: json['id'] as String,
    tenant: json['tenant'] as String,
    place: json['place'] as String,
    startDate: dayOf(json['start_date'])!,
    endedOn: dayOf(json['ended_on']),
  );

  final String id;
  final String tenant;

  /// "Kacyiru Flats · A1".
  final String place;
  final DateTime startDate;
  final DateTime? endedOn;
}

/// A payment or a charge, as search results and their pages show them.
class MoneyRecordSummary {
  const new({
    required this.id,
    required this.label,
    required this.amount,
    required this.day,
    required this.lease,
    required this.organisation,
    required this.reversal,
  });

  /// A payment: its receipt number, or its method when it has none.
  factory payment(Json json) => MoneyRecordSummary(
    id: json['id'] as String,
    label: (json['receipt'] as String).isEmpty
        ? json['method'] as String
        : json['receipt'] as String,
    amount: Money.fromApi(json['amount'])!,
    day: dayOf(json['paid_on'])!,
    lease: LeaseSummary.fromJson(json['lease'] as Json),
    organisation: OrganisationRef.fromJson(json['organisation'] as Json),
    reversal: ReversalInfo.fromJson(json['reversal']),
  );

  /// A charge: its number, dated by when it is due.
  factory charge(Json json) => MoneyRecordSummary(
    id: json['id'] as String,
    label: json['number'] as String,
    amount: Money.fromApi(json['amount'])!,
    day: dayOf(json['due_date'])!,
    lease: LeaseSummary.fromJson(json['lease'] as Json),
    organisation: OrganisationRef.fromJson(json['organisation'] as Json),
    reversal: ReversalInfo.fromJson(json['reversal']),
  );

  final String id;
  final String label;
  final Money amount;
  final DateTime day;
  final LeaseSummary lease;
  final OrganisationRef organisation;
  final ReversalInfo? reversal;
}

class SearchResults {
  const new({
    required this.people,
    required this.buildings,
    required this.payments,
    required this.charges,
  });

  factory fromJson(Json json) => SearchResults(
    people: _list(json['people'], PersonSummary.fromJson),
    buildings: _list(json['buildings'], BuildingSummary.fromJson),
    payments: _list(json['payments'], MoneyRecordSummary.payment),
    charges: _list(json['charges'], MoneyRecordSummary.charge),
  );

  final List<PersonSummary> people;
  final List<BuildingSummary> buildings;
  final List<MoneyRecordSummary> payments;
  final List<MoneyRecordSummary> charges;

  bool get isEmpty =>
      people.isEmpty &&
      buildings.isEmpty &&
      payments.isEmpty &&
      charges.isEmpty;
}

/// Where someone works or rents, with their role there.
class PlaceRole {
  const new({required this.organisation, required this.role});

  final OrganisationRef organisation;

  /// "owner", "manager", "staff", "tenant", or a landlord request's status.
  final String role;
}

class DeviceRow {
  const new({
    required this.name,
    required this.lastUsedAt,
    required this.appVersion,
  });

  factory fromJson(Json json) => DeviceRow(
    name: json['name'] as String,
    lastUsedAt: momentOf(json['last_used_at'])!,
    appVersion: [
      if ((json['app_platform'] as String).isNotEmpty) json['app_platform'],
      if ((json['app_version'] as String).isNotEmpty) json['app_version'],
      if (json['app_build'] != null) '(${json['app_build']})',
    ].join(' '),
  );

  final String name;
  final DateTime lastUsedAt;

  /// "android 0.2.0 (7)"; empty until the app says it.
  final String appVersion;
}

class PersonPage {
  const new({
    required this.summary,
    required this.lastSignedInAt,
    required this.deletionRequestedAt,
    required this.roles,
    required this.applications,
    required this.devices,
  });

  factory fromJson(Json json) => PersonPage(
    summary: PersonSummary.fromJson(json),
    lastSignedInAt: momentOf(json['last_signed_in_at']),
    deletionRequestedAt: momentOf(json['deletion_requested_at']),
    roles: [
      ..._list(
        json['memberships'],
        (row) => PlaceRole(
          organisation: OrganisationRef.fromJson(row['organisation'] as Json),
          role: row['role'] as String,
        ),
      ),
      ..._list(
        json['tenancies'],
        (row) => PlaceRole(
          organisation: OrganisationRef.fromJson(row['organisation'] as Json),
          role: 'tenant',
        ),
      ),
    ],
    applications: _list(
      json['landlord_applications'],
      (row) => (
        name: row['organisation_name'] as String,
        status: row['status'] as String,
      ),
    ),
    devices: _list(json['devices'], DeviceRow.fromJson),
  );

  final PersonSummary summary;
  final DateTime? lastSignedInAt;
  final DateTime? deletionRequestedAt;
  final List<PlaceRole> roles;
  final List<({String name, String status})> applications;
  final List<DeviceRow> devices;
}
