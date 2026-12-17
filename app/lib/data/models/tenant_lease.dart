import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/late_fee.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/sync_api.dart';

/// A lease as its tenant sees it (online only): the place, the terms they
/// confirm (late fee included), the landlord's documents and the deposit.
class TenantLease {
  const new({
    required this.id,
    required this.organisationId,
    required this.organisationName,
    required this.unit,
    required this.building,
    required this.address,
    required this.landmark,
    required this.startDate,
    required this.rent,
    required this.period,
    required this.dueDay,
    required this.acknowledged,
    required this.documents,
    this.depositEntries = const [],
    this.endDate,
    this.deposit,
    this.noticeDays,
    this.lateFee,
    this.endedOn,
  });

  factory fromJson(Json json) {
    final place = json['place'] as Json;
    final lateFeeKind = LateFeeKind.fromValue(json['late_fee_kind'] as String?);
    return TenantLease(
      id: json['id'] as String,
      organisationId: json['organisation'] as String,
      organisationName: json['organisation_name'] as String,
      unit: place['unit'] as String,
      building: place['building'] as String,
      address: place['address'] as String? ?? '',
      landmark: place['landmark'] as String? ?? '',
      startDate: parseDate(json['start_date'] as String),
      endDate: parseOptionalDate(json['end_date'] as String?),
      rent: Money.fromApi(json['rent'])!,
      period: RentPeriod.fromMonths(json['rent_period_months'] as int),
      dueDay: json['due_day'] as int,
      deposit: Money.fromApi(json['deposit']),
      noticeDays: json['notice_days'] as int?,
      lateFee: lateFeeKind == null
          ? null
          : LateFee(
              kind: lateFeeKind,
              graceDays: json['late_fee_grace_days'] as int? ?? 0,
              amount: Money.fromApi(json['late_fee_amount']),
              percent: json['late_fee_percent'] as String?,
            ),
      depositEntries: [
        for (final entry
            in (json['deposit_entries'] as List<dynamic>? ?? const [])
                .cast<Json>())
          _depositEntry(json, entry),
      ],
      endedOn: parseOptionalDate(json['ended_on'] as String?),
      acknowledged: json['acknowledged'] as bool,
      documents: [
        for (final document
            in (json['documents'] as List<dynamic>).cast<Json>())
          TenantLeaseDocument(
            id: document['id'] as String,
            isPdf: document['kind'] == 'pdf',
            pages: document['pages'] as int,
          ),
      ],
    );
  }

  final String id;
  final String organisationId;
  final String organisationName;
  final String unit;
  final String building;
  final String address;
  final String landmark;
  final DateTime startDate;
  final DateTime? endDate;
  final Money rent;
  final RentPeriod period;
  final int dueDay;
  final Money? deposit;
  final int? noticeDays;
  final LateFee? lateFee;
  final DateTime? endedOn;
  final bool acknowledged;
  final List<TenantLeaseDocument> documents;

  /// Read into the row class the landlord's phone keeps (never saved), so
  /// the deposit held is worked out the same way.
  final List<LocalDepositEntry> depositEntries;

  /// "Kigali Heights · A1".
  String get place => '$building · $unit';
}

/// A deposit movement; the reason is sent only where it explains money kept
/// or undone (deductions and reversals).
LocalDepositEntry _depositEntry(Json lease, Json json) {
  final amount = json['amount'] as Json;
  return LocalDepositEntry(
    id: json['id'] as String,
    organisationId: lease['organisation'] as String,
    leaseId: lease['id'] as String,
    kind: json['kind'] as String,
    amount: amount['amount'] as String,
    currency: amount['currency'] as String,
    entryDate: json['entry_date'] as String,
    reason: json['reason'] as String? ?? '',
    reverses: json['reverses'] as String?,
  );
}

class TenantLeaseDocument {
  const new({required this.id, required this.isPdf, required this.pages});

  final String id;
  final bool isPdf;
  final int pages;
}

/// A new invitation code, shown once.
class Invitation {
  const new({required this.id, required this.code, required this.expiresAt});

  factory fromJson(Json json) => Invitation(
    id: json['id'] as String,
    code: json['code'] as String,
    expiresAt: DateTime.parse(json['expires_at'] as String).toLocal(),
  );

  final String id;
  final String code;
  final DateTime expiresAt;

  /// As people read it out: "ABCD-EFGH".
  String get grouped =>
      code.length == 8 ? '${code.substring(0, 4)}-${code.substring(4)}' : code;
}
