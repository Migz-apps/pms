import 'package:pms/data/models/account.dart';

/// What a platform role may do (backend console.roles.PlatformPermission).
abstract final class ConsolePermission {
  static const view = 'view';
  static const approveLandlords = 'approve_landlords';
  static const resolveErrors = 'resolve_errors';
  static const showContacts = 'show_contacts';
  static const reverseMoney = 'reverse_money';
  static const seeRefusedValues = 'see_refused_values';
  static const setMinimumVersion = 'set_minimum_version';
}

/// The platform team's roles (backend console.models.PlatformRole).
abstract final class PlatformRole {
  static const owner = 'owner';
  static const support = 'support';
}

/// The platform team member signed in to the console.
class ConsoleMe {
  const new({
    required this.id,
    required this.fullName,
    required this.contact,
    required this.role,
    required this.isFoundingOwner,
    required this.permissions,
  });

  factory fromJson(Json json) => ConsoleMe(
    id: json['id'] as String,
    fullName: json['full_name'] as String,
    contact: json['contact'] as String,
    role: json['role'] as String,
    isFoundingOwner: json['is_founding_owner'] as bool,
    permissions: Set.unmodifiable(json['permissions'] as List<dynamic>),
  );

  final String id;
  final String fullName;

  /// Their phone number or email, mostly hidden.
  final String contact;
  final String role;

  /// The one account that adds, changes and removes the platform team.
  final bool isFoundingOwner;
  final Set<Object?> permissions;

  bool can(String permission) => permissions.contains(permission);
}

/// One page of a console list, newest first; [next] is where the following
/// page is, null on the last one.
class CursorPage<T> {
  const new({required this.items, required this.next});

  factory fromJson(Json json, T Function(Json json) item) => CursorPage(
    items: [
      for (final row in (json['results'] as List<dynamic>).cast<Json>())
        item(row),
    ],
    next: json['next'] as String?,
  );

  final List<T> items;
  final String? next;
}

/// A moment the server sent, in this device's time; null when absent.
DateTime? momentOf(Object? value) =>
    value == null ? null : DateTime.parse(value as String).toLocal();

/// A day the server sent ("2027-01-05"); null when absent.
DateTime? dayOf(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

/// Someone the console names: their account and name, sometimes with their
/// phone number or email mostly hidden.
class PersonRef {
  const new({required this.id, required this.fullName, this.contact = ''});

  factory fromJson(Json json) => PersonRef(
    id: json['id'] as String,
    fullName: json['full_name'] as String,
    contact: json['contact'] as String? ?? '',
  );

  final String id;
  final String fullName;
  final String contact;
}

/// An organisation the console names.
class OrganisationRef {
  const new({required this.id, required this.name});

  factory fromJson(Json json) =>
      OrganisationRef(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;
}
