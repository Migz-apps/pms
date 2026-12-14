import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/sync_api.dart';

/// A lease as its tenant sees it (online only): the place, the terms they
/// confirm and the landlord's documents.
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
    this.endDate,
    this.deposit,
    this.noticeDays,
    this.endedOn,
  });

  factory fromJson(Json json) {
    final place = json['place'] as Json;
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
  final DateTime? endedOn;
  final bool acknowledged;
  final List<TenantLeaseDocument> documents;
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
