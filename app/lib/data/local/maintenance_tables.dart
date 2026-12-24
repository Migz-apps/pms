import 'package:drift/drift.dart';

// Repairs and what they cost. Owners and managers keep every repair of their
// organisation, staff the ones involving them; only owners and managers keep
// costs. A repair's history and its costs are never changed once made, as on
// the server. Names come with the records: phones know members' names but not
// tenants'.

/// A problem to fix in a unit, or in a building's common areas (no unit).
@DataClassName('LocalRepair')
class RepairRequests extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get buildingId => text()();
  TextColumn get unitId => text().nullable()();

  /// The lease running in the unit when it was reported; set by the server.
  TextColumn get leaseId => text().nullable()();
  TextColumn get reportedById => text().nullable()();
  TextColumn get reportedByName => text().withDefault(const Constant(''))();
  TextColumn get category => text()();
  TextColumn get urgency => text()();
  TextColumn get description => text()();
  BoolColumn get mayEnter => boolean().nullable()();
  TextColumn get visitTimes => text().withDefault(const Constant(''))();
  TextColumn get status => text()();

  /// A member's user ID, or none for a worker from outside (named below).
  TextColumn get assigneeId => text().nullable()();
  TextColumn get assigneeName => text().withDefault(const Constant(''))();
  TextColumn get workerPhone => text().nullable()();
  IntColumn get rating => integer().nullable()();
  TextColumn get ratingComment => text().withDefault(const Constant(''))();

  /// When it was reported (ms).
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One step of a repair's history: who did what and when.
@DataClassName('LocalRepairUpdate')
class RepairUpdates extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get repairId => text()();
  TextColumn get kind => text()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// For "changed": {"field": [before, after]}, as JSON.
  TextColumn get changes => text().withDefault(const Constant('{}'))();
  TextColumn get assigneeName => text().withDefault(const Constant(''))();
  IntColumn get rating => integer().nullable()();
  TextColumn get byName => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A photo of the problem, or of the work once done. Uploaded online only.
@DataClassName('LocalRepairPhoto')
class RepairPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get repairId => text()();
  TextColumn get stage => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get position => integer()();
  TextColumn get uploadedById => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Money paid out, such as what a repair cost. A reversal names the expense
/// it undoes ([reverses]), with the reason.
@DataClassName('LocalExpense')
class Expenses extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get buildingId => text().nullable()();
  TextColumn get unitId => text().nullable()();
  TextColumn get repairId => text().nullable()();
  TextColumn get category => text()();
  TextColumn get amount => text()();
  TextColumn get currency => text()();
  TextColumn get paidOn => text()();
  TextColumn get method => text()();
  TextColumn get paidTo => text().withDefault(const Constant(''))();
  TextColumn get note => text().withDefault(const Constant(''))();
  TextColumn get reverses => text().nullable()();
  TextColumn get reason => text().withDefault(const Constant(''))();
  IntColumn get madeAt => integer().nullable()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A photo of an expense's receipt. Uploaded online only, by owners and
/// managers.
@DataClassName('LocalExpensePhoto')
class ExpensePhotos extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get expenseId => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get position => integer()();
  TextColumn get uploadedById => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
