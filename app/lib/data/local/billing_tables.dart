import 'package:drift/drift.dart';

// Billing, for owners and managers. Nothing here is ever changed once made: a
// mistake is undone by a reversal, as on the server. Dates and amounts are
// kept as the server sends them (see tenancy_tables.dart).

/// What a tenant is asked to pay: a rent period, a one-off charge, a late fee
/// or an opening balance; a credit gives back unused days of a rent invoice.
@DataClassName('LocalInvoice')
class Invoices extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get leaseId => text()();
  TextColumn get kind => text()();
  // Given by the server: empty for a charge made on the phone until it syncs.
  TextColumn get number => text().nullable()();
  TextColumn get amount => text()();
  TextColumn get currency => text()();
  TextColumn get issueDate => text()();
  TextColumn get dueDate => text()();
  TextColumn get periodStart => text().nullable()();
  TextColumn get periodEnd => text().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get credits => text().nullable()();
  TextColumn get lateFeeFor => text().nullable()();

  /// When it was made, in milliseconds since 1970, as the server counts it
  /// for the reversal window. Null until known.
  IntColumn get madeAt => integer().nullable()();

  /// When it was saved (ms): orders charges due the same day.
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Money a tenant paid, recorded by hand (cash, bank or mobile money).
@DataClassName('LocalPayment')
class Payments extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get leaseId => text()();
  TextColumn get amount => text()();
  TextColumn get currency => text()();
  TextColumn get paidOn => text()();
  TextColumn get method => text()();
  TextColumn get reference => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get channel => text().withDefault(const Constant('by_hand'))();
  IntColumn get madeAt => integer().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A payment's receipt, made by the server when the payment reaches it.
@DataClassName('LocalReceipt')
class Receipts extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get paymentId => text()();
  TextColumn get leaseId => text()();
  TextColumn get number => text()();
  // What the tenant owed after the payment; below zero, a credit.
  TextColumn get balanceAfter => text()();
  TextColumn get currency => text()();
  TextColumn get issuedOn => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Undoes one invoice or one payment, with the reason.
@DataClassName('LocalReversal')
class Reversals extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get invoiceId => text().nullable()();
  TextColumn get paymentId => text().nullable()();
  TextColumn get reason => text()();
  TextColumn get reversedOn => text()();
  IntColumn get madeAt => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
