import 'package:drift/drift.dart' show Value;
import 'package:pms/data/local/app_database.dart';

/// What the landlord fills in for a tenant. The phone number is sent as typed
/// ("0788 123 456"); the server writes it in the international form.
class TenantDetails {
  const new({
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.notes = '',
  });

  factory fromLocal(LocalTenant tenant) => TenantDetails(
    fullName: tenant.fullName,
    phone: tenant.phone ?? '',
    email: tenant.email ?? '',
    notes: tenant.notes,
  );

  final String fullName;
  final String phone;
  final String email;
  final String notes;

  String? _orNull(String value) => value.trim().isEmpty ? null : value.trim();

  /// Field values as the server names them.
  Map<String, Object?> toServerFields() => {
    'full_name': fullName.trim(),
    'phone': _orNull(phone),
    'email': _orNull(email)?.toLowerCase(),
    'notes': notes.trim(),
  };

  TenantsCompanion toColumns() => TenantsCompanion(
    fullName: Value(fullName.trim()),
    phone: Value(_orNull(phone)),
    email: Value(_orNull(email)?.toLowerCase()),
    notes: Value(notes.trim()),
  );
}
