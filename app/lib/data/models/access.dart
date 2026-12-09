import 'package:pms/data/models/account.dart';
import 'package:pms/ui/core/shell/portal.dart';

/// One thing the person can open: a portal for one organisation.
class AccessRole {
  const new({
    required this.portal,
    required this.role,
    required this.organisationId,
    required this.organisationName,
  });

  factory fromJson(Json json) {
    final organisation = json['organisation'] as Json;
    return AccessRole(
      portal: Portal.values.byName(json['portal'] as String),
      role: json['role'] as String,
      organisationId: organisation['id'] as String,
      organisationName: organisation['name'] as String,
    );
  }

  final Portal portal;

  /// owner, manager, staff or tenant.
  final String role;
  final String organisationId;
  final String organisationName;

  /// Stable key, remembered to reopen the last role used.
  String get key => '${portal.name}:$organisationId';

  Json toJson() => {
    'portal': portal.name,
    'role': role,
    'organisation': {'id': organisationId, 'name': organisationName},
  };
}

enum ReviewStatus { pending, approved, rejected, withdrawn }

/// A request for landlord access, as its sender sees it.
class LandlordApplication {
  const new({
    required this.organisationName,
    required this.status,
    required this.rejectionReason,
  });

  factory fromJson(Json json) => LandlordApplication(
    organisationName: json['organisation_name'] as String,
    status: ReviewStatus.values.byName(json['status'] as String),
    rejectionReason: json['rejection_reason'] as String? ?? '',
  );

  final String organisationName;
  final ReviewStatus status;
  final String rejectionReason;

  Json toJson() => {
    'organisation_name': organisationName,
    'status': status.name,
    'rejection_reason': rejectionReason,
  };
}

/// Everything the person can open, and their latest landlord request.
class AccessSummary {
  const new({required this.roles, required this.landlordApplication});

  factory fromJson(Json json) => AccessSummary(
    roles: [
      for (final role in (json['roles'] as List<dynamic>).cast<Json>())
        AccessRole.fromJson(role),
    ],
    landlordApplication: switch (json['landlord_application']) {
      final Json application => LandlordApplication.fromJson(application),
      _ => null,
    },
  );

  final List<AccessRole> roles;
  final LandlordApplication? landlordApplication;

  Json toJson() => {
    'roles': [for (final role in roles) role.toJson()],
    'landlord_application': landlordApplication?.toJson(),
  };
}

enum TenantRequestStatus { pending, accepted, declined, withdrawn }

/// A request to join a landlord as a tenant.
class TenantRequest {
  const new({
    required this.id,
    required this.organisationName,
    required this.fullName,
    required this.contact,
    required this.message,
    required this.status,
  });

  factory fromJson(Json json) => TenantRequest(
    id: json['id'] as String,
    organisationName: json['organisation_name'] as String? ?? '',
    fullName: json['full_name'] as String? ?? '',
    contact: (json['phone'] ?? json['email'] ?? '') as String,
    message: json['message'] as String,
    status: TenantRequestStatus.values.byName(json['status'] as String),
  );

  final String id;

  /// Filled for the sender's own requests.
  final String organisationName;

  /// Filled for requests a landlord receives.
  final String fullName;
  final String contact;
  final String message;
  final TenantRequestStatus status;
}

/// An organisation found from its landlord's phone or email.
class OrganisationSummary {
  const new({required this.id, required this.name});

  factory fromJson(Json json) => OrganisationSummary(
    id: json['id'] as String,
    name: json['name'] as String,
  );

  final String id;
  final String name;
}
