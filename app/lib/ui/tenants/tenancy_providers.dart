import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/lease_document_repository.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/data/repositories/tenant_repository.dart';
import 'package:pms/l10n/date_input_format.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/fact_row.dart';

/// Used until the organisation's country has synced: the platform starts in
/// Rwanda.
const defaultCurrency = 'RWF';

final StreamProviderFamily<List<LocalTenant>, String> tenantsProvider =
    StreamProvider.autoDispose.family<List<LocalTenant>, String>(
      (ref, organisationId) =>
          ref.watch(tenantRepositoryProvider).watchTenants(organisationId),
    );

final StreamProviderFamily<LocalTenant?, String> tenantProvider = StreamProvider
    .autoDispose
    .family<LocalTenant?, String>(
      (ref, id) => ref.watch(tenantRepositoryProvider).watchTenant(id),
    );

final StreamProviderFamily<List<LocalLease>, String> leasesProvider =
    StreamProvider.autoDispose.family<List<LocalLease>, String>(
      (ref, organisationId) =>
          ref.watch(leaseRepositoryProvider).watchLeases(organisationId),
    );

final StreamProviderFamily<List<LocalLease>, String> tenantLeasesProvider =
    StreamProvider.autoDispose.family<List<LocalLease>, String>(
      (ref, tenantId) =>
          ref.watch(leaseRepositoryProvider).watchLeasesOfTenant(tenantId),
    );

final StreamProviderFamily<LocalLease?, String> leaseProvider = StreamProvider
    .autoDispose
    .family<LocalLease?, String>(
      (ref, id) => ref.watch(leaseRepositoryProvider).watchLease(id),
    );

/// The unit's active lease, if it is let.
final StreamProviderFamily<LocalLease?, String> unitLeaseProvider =
    StreamProvider.autoDispose.family<LocalLease?, String>(
      (ref, unitId) =>
          ref.watch(leaseRepositoryProvider).watchActiveLeaseOfUnit(unitId),
    );

final StreamProviderFamily<List<LocalDepositEntry>, String>
depositEntriesProvider = StreamProvider.autoDispose
    .family<List<LocalDepositEntry>, String>(
      (ref, leaseId) =>
          ref.watch(leaseRepositoryProvider).watchDepositEntries(leaseId),
    );

final StreamProviderFamily<List<LocalLeaseDocument>, String>
leaseDocumentsProvider = StreamProvider.autoDispose
    .family<List<LocalLeaseDocument>, String>(
      (ref, leaseId) =>
          ref.watch(leaseDocumentRepositoryProvider).watchDocuments(leaseId),
    );

final StreamProviderFamily<String?, String> currencyProvider = StreamProvider
    .autoDispose
    .family<String?, String>(
      (ref, organisationId) =>
          ref.watch(leaseRepositoryProvider).watchCurrency(organisationId),
    );

/// A day as people type it in this country: 31/01/2027.
String dayText(DateTime day) => DateInputFormat.rwanda.format(day);

String moneyText(BuildContext context, Money money) =>
    money.format(Localizations.localeOf(context).languageCode);

String rentPeriodLabel(AppLocalizations texts, RentPeriod period) =>
    switch (period) {
      RentPeriod.monthly => texts.rentPeriodMonthly,
      RentPeriod.quarterly => texts.rentPeriodQuarterly,
      RentPeriod.halfYearly => texts.rentPeriodHalfYearly,
      RentPeriod.yearly => texts.rentPeriodYearly,
    };

String depositKindLabel(AppLocalizations texts, DepositKind kind) =>
    switch (kind) {
      DepositKind.received => texts.depositReceived,
      DepositKind.deduction => texts.depositDeduction,
      DepositKind.refund => texts.depositRefund,
      DepositKind.reversal => texts.depositReversal,
    };

/// Whether the person may reverse money entries: owners only, set by the
/// portal for its role (the server checks it again). No one by default.
final Provider<bool> canReverseMoneyProvider = Provider<bool>(
  (ref) => false,
  dependencies: const [],
);

/// "Kigali Heights · A1", or the unit alone when its building is unknown.
String placeLabel(LocalUnit? unit, List<LocalBuilding> buildings) {
  if (unit == null) return '';
  final building = buildings
      .where((building) => building.id == unit.buildingId)
      .firstOrNull;
  return building == null ? unit.name : '${building.name} · ${unit.name}';
}

/// The terms of a lease as rows of facts, the same for the landlord and the
/// tenant.
List<Widget> leaseTermRows(
  BuildContext context,
  AppLocalizations texts, {
  required DateTime startDate,
  required DateTime? endDate,
  required Money rent,
  required RentPeriod period,
  required int dueDay,
  required Money? deposit,
  required int? noticeDays,
}) => [
  FactRow(label: texts.leaseStart, value: dayText(startDate)),
  FactRow(
    label: texts.leaseEnd,
    value: endDate == null ? texts.leaseNoEnd : dayText(endDate),
  ),
  FactRow(
    label: texts.leaseRent,
    value: '${moneyText(context, rent)} · ${rentPeriodLabel(texts, period)}',
  ),
  FactRow(label: texts.leaseDueDay, value: texts.dueDayValue(dueDay)),
  FactRow(
    label: texts.leaseDeposit,
    value: deposit == null ? texts.leaseNoDeposit : moneyText(context, deposit),
  ),
  if (noticeDays != null)
    FactRow(label: texts.leaseNotice, value: texts.noticeDaysValue(noticeDays)),
];

/// "2 pages · 1.2 MB".
String documentDetail(AppLocalizations texts, int pages, int? sizeBytes) {
  final size = switch (sizeBytes) {
    null => null,
    < _bytesPerMegabyte => '${(sizeBytes / _bytesPerKilobyte).ceil()} KB',
    _ => '${(sizeBytes / _bytesPerMegabyte).toStringAsFixed(1)} MB',
  };
  return [texts.documentPages(pages), ?size].join(' · ');
}

const _bytesPerKilobyte = 1024;
const int _bytesPerMegabyte = 1024 * 1024;
