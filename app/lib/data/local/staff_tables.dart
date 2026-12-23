import 'package:drift/drift.dart';

// Tasks and the buildings staff work in. Owners and managers keep every task
// and assignment of their organisation; staff the tasks given to them and
// their own assignments. A task's history is never changed once made, as on
// the server. Names come with the records: staff may not have the building.

/// A job in a building, or in one of its units, given to a member.
@DataClassName('LocalTask')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get buildingId => text()();
  TextColumn get buildingName => text().withDefault(const Constant(''))();
  TextColumn get unitId => text().nullable()();
  TextColumn get unitName => text().withDefault(const Constant(''))();
  TextColumn get title => text()();
  TextColumn get details => text().withDefault(const Constant(''))();
  TextColumn get assigneeId => text()();
  TextColumn get assigneeName => text().withDefault(const Constant(''))();

  /// The day it is due (YYYY-MM-DD), if any.
  TextColumn get dueOn => text().nullable()();
  BoolColumn get photoNeeded => boolean().withDefault(const Constant(true))();
  TextColumn get status => text()();
  TextColumn get createdById => text().nullable()();
  TextColumn get createdByName => text().withDefault(const Constant(''))();

  /// When it was given (ms).
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// One step of a task's history: who did what and when.
@DataClassName('LocalTaskUpdate')
class TaskUpdates extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get taskId => text()();
  TextColumn get kind => text()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// For "changed": {"field": [before, after]}, as JSON.
  TextColumn get changes => text().withDefault(const Constant('{}'))();
  TextColumn get assigneeName => text().withDefault(const Constant(''))();
  TextColumn get byName => text().withDefault(const Constant(''))();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A photo of the work. Uploaded online only.
@DataClassName('LocalTaskPhoto')
class TaskPhotos extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get taskId => text()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  IntColumn get position => integer()();
  TextColumn get uploadedById => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A building a staff member works in. Changed online only.
@DataClassName('LocalBuildingAssignment')
class BuildingAssignments extends Table {
  TextColumn get id => text()();
  TextColumn get organisationId => text()();
  TextColumn get membershipId => text()();
  TextColumn get buildingId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
