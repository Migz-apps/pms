import 'package:drift/drift.dart';

// Dates are kept as the server sends them ("2027-01-31") and amounts as
// decimal text with their currency ("150000.00", "RWF"), so nothing is
// rounded or shifted by a time zone on the phone.

/// The landlord's tenants. Staff phones receive the name, phone and unit only.
@DataClassName('LocalTenant')
class Tenants extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get fullName => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  // The person uses the app (their account is linked to this record).
  BoolColumn get linked => boolean().withDefault(const Constant(false))();
  // The unit of their active lease, as the server works it out.
  TextColumn get currentUnitId => text().nullable()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The terms a tenant rents a unit on. Owners and managers only.
@DataClassName('LocalLease')
class Leases extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get unitId => text()();
  TextColumn get tenantId => text()();
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();
  TextColumn get rentAmount => text()();
  TextColumn get rentCurrency => text()();
  IntColumn get rentPeriodMonths => integer()();
  IntColumn get dueDay => integer()();
  TextColumn get depositAmount => text().nullable()();
  TextColumn get depositCurrency => text().nullable()();
  IntColumn get noticeDays => integer().nullable()();

  /// Optional late fee (version 7): "fixed" with an amount, or "percent" of
  /// what is unpaid; null or empty for none.
  TextColumn get lateFeeKind => text().nullable()();
  TextColumn get lateFeeAmount => text().nullable()();
  TextColumn get lateFeeCurrency => text().nullable()();
  TextColumn get lateFeePercent => text().nullable()();
  IntColumn get lateFeeGraceDays => integer().nullable()();

  /// The first day rent is charged, set by the server (version 7).
  TextColumn get billingStartsOn => text().nullable()();
  TextColumn get endedOn => text().nullable()();
  // The tenant confirmed these terms in the app.
  BoolColumn get acknowledged => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Deposit money: received, deducted or refunded. Never changed once made.
@DataClassName('LocalDepositEntry')
class DepositEntries extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get leaseId => text()();
  TextColumn get kind => text()();
  TextColumn get amount => text()();
  TextColumn get currency => text()();
  TextColumn get entryDate => text()();
  TextColumn get reason => text().withDefault(const Constant(''))();

  /// For a reversal: the entry it undoes (version 6).
  TextColumn get reverses => text().nullable()();

  /// When the entry was made, in milliseconds since 1970, as the server counts
  /// it for the reversal window (version 6). Null until known.
  IntColumn get madeAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The landlord's lease documents. Only their details are kept offline; the
/// files are fetched from the server when opened.
@DataClassName('LocalLeaseDocument')
class LeaseDocuments extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get leaseId => text()();
  TextColumn get kind => text()();
  IntColumn get pages => integer()();
  IntColumn get sizeBytes => integer()();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
