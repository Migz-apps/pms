import 'package:pms/data/services/sync_api.dart';

/// What a staff member does, shown on the team list; every title has the
/// staff role's permissions (backend organisations.roles.JobTitle).
enum JobTitle {
  caretaker('caretaker'),
  security('security'),
  cleaner('cleaner'),
  accountant('accountant'),
  other('other');

  new(this.value);

  final String value;

  /// None for an empty or unknown value.
  static JobTitle? fromValue(String value) =>
      values.where((title) => title.value == value).firstOrNull;
}

/// The roles a member can be invited with, most powerful first.
const memberRoles = ['owner', 'manager', 'staff'];

enum InvitationStatus { pending, expired, declined }

/// An invitation as owners and managers see it, with the contact it was sent
/// to. Online only.
class MemberInvitation {
  new({
    required this.id,
    required this.contact,
    required this.role,
    required this.jobTitle,
    required this.buildingIds,
    required this.status,
    required this.invitedByName,
    required this.expiresAt,
  });

  factory fromJson(Json json) => MemberInvitation(
    id: json['id'] as String,
    contact: json['contact'] as String,
    role: json['role'] as String,
    jobTitle: JobTitle.fromValue(json['job_title'] as String? ?? ''),
    buildingIds: ((json['buildings'] as List<dynamic>?) ?? const [])
        .cast<String>(),
    status: InvitationStatus.values.byName(json['status'] as String),
    invitedByName: json['invited_by_name'] as String? ?? '',
    expiresAt: DateTime.parse(json['expires_at'] as String),
  );

  final String id;
  final String contact;
  final String role;
  final JobTitle? jobTitle;
  final List<String> buildingIds;
  final InvitationStatus status;
  final String invitedByName;
  final DateTime expiresAt;
}

/// An invitation as the invited person sees it: who invites them, and as
/// what. Never the contact. Online only.
class MyInvitation {
  new({
    required this.id,
    required this.organisationId,
    required this.organisationName,
    required this.role,
    required this.jobTitle,
    required this.invitedByName,
  });

  factory fromJson(Json json) => MyInvitation(
    id: json['id'] as String,
    organisationId: json['organisation'] as String,
    organisationName: json['organisation_name'] as String,
    role: json['role'] as String,
    jobTitle: JobTitle.fromValue(json['job_title'] as String? ?? ''),
    invitedByName: json['invited_by_name'] as String? ?? '',
  );

  final String id;
  final String organisationId;
  final String organisationName;
  final String role;
  final JobTitle? jobTitle;
  final String invitedByName;
}
