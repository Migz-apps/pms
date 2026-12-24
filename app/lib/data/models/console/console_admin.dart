import 'dart:convert';

import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/money.dart';

/// The statuses of a landlord's request (backend LandlordApplication.Status).
abstract final class ApplicationStatus {
  static const pending = 'pending';
  static const approved = 'approved';
  static const rejected = 'rejected';
  static const withdrawn = 'withdrawn';
  static const List<String> all = [pending, approved, rejected, withdrawn];
}

/// A request for landlord access, or a landlord the team registered.
class LandlordApplication {
  const new({
    required this.id,
    required this.organisationName,
    required this.unitCount,
    required this.area,
    required this.status,
    required this.registeredByTeam,
    required this.createdAt,
    required this.reviewedAt,
    required this.reviewedBy,
    required this.rejectionReason,
    required this.applicant,
  });

  factory fromJson(Json json) => LandlordApplication(
    id: json['id'] as String,
    organisationName: json['organisation_name'] as String,
    unitCount: json['unit_count'] as int,
    area: json['area'] as String,
    status: json['status'] as String,
    registeredByTeam: json['source'] == 'admin',
    createdAt: momentOf(json['created_at'])!,
    reviewedAt: momentOf(json['reviewed_at']),
    reviewedBy: json['reviewed_by'] as String?,
    rejectionReason: json['rejection_reason'] as String,
    applicant: PersonRef.fromJson(json['applicant'] as Json),
  );

  final String id;
  final String organisationName;
  final int unitCount;
  final String area;
  final String status;
  final bool registeredByTeam;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final String rejectionReason;
  final PersonRef applicant;

  bool get waiting => status == ApplicationStatus.pending;
}

/// One sensitive action in the audit log, with the people and organisation
/// named.
class AuditEventRow {
  const new({
    required this.id,
    required this.occurredAt,
    required this.action,
    required this.actor,
    required this.organisation,
    required this.target,
    required this.changes,
    required this.amount,
    required this.paymentStatus,
    required this.requestId,
    required this.ipAddress,
  });

  factory fromJson(Json json) => AuditEventRow(
    id: json['id'] as String,
    occurredAt: momentOf(json['occurred_at'])!,
    action: json['action'] as String,
    actor: json['actor'] == null
        ? null
        : PersonRef.fromJson(json['actor'] as Json),
    organisation: json['organisation'] == null
        ? null
        : OrganisationRef.fromJson(json['organisation'] as Json),
    target: '${json['target_type']} ${json['target_id']}',
    changes: json['changes'] as Json,
    amount: Money.fromApi(json['amount']),
    paymentStatus: json['payment_status'] as String,
    requestId: json['request_id'] as String,
    ipAddress: json['ip_address'] as String?,
  );

  final String id;
  final DateTime occurredAt;

  /// `<record>.<what happened>`, such as "payment.reversed".
  final String action;

  /// Null for the platform's own jobs.
  final PersonRef? actor;
  final OrganisationRef? organisation;

  /// `<model> <id>`: the record acted on.
  final String target;

  /// {"field": [before, after]}, personal details shown as "hidden".
  final Json changes;
  final Money? amount;
  final String paymentStatus;
  final String requestId;
  final String? ipAddress;

  /// The changes as indented text, for reading.
  String get changesText => const JsonEncoder.withIndent('  ').convert(changes);
}

/// A member of the platform team.
class TeamMember {
  const new({
    required this.id,
    required this.fullName,
    required this.contact,
    required this.role,
    required this.isFoundingOwner,
    required this.hasPassword,
    required this.lastSignedInAt,
  });

  factory fromJson(Json json) => TeamMember(
    id: json['id'] as String,
    fullName: json['full_name'] as String,
    contact: json['contact'] as String,
    role: json['role'] as String,
    isFoundingOwner: json['is_founding_owner'] as bool,
    hasPassword: json['has_password'] as bool,
    lastSignedInAt: momentOf(json['last_signed_in_at']),
  );

  final String id;
  final String fullName;
  final String contact;
  final String role;
  final bool isFoundingOwner;

  /// False until they choose one at their first sign-in (or after a reset).
  final bool hasPassword;
  final DateTime? lastSignedInAt;
}
