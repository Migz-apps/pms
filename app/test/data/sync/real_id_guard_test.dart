/// Guards against sync getting stuck: every record type the phone can create
/// offline gets its real ID even when a pull already saved the same record
/// under it (the server's answer to the creation was lost). A new record type
/// that can be created offline must be added here.
library;

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/local_records.dart';

import 'fakes.dart';
import 'property_fakes.dart';

// Records only ever received from the server: the phone never creates them.
const _readOnly = {
  'countries',
  'property_photos',
  'lease_documents',
  'receipts',
  'notifications',
  'repair_photos',
  'task_photos',
  'building_assignments',
  'expense_photos',
};

const _rent = Money(15000000, 'RWF');

/// One server record of each type, under the ID given.
final Map<String, Json Function(String id)> _records = {
  'organisations': (id) => organisation(id, 'Flats'),
  'memberships': (id) => member(id, 'org-1'),
  'buildings': (id) => building(id, 'org-1'),
  'floors': (id) => floor(id, 'b1', 'org-1'),
  'units': (id) => unit(id, 'b1', 'org-1'),
  'tenants': (id) => {
    'id': id,
    'organisation': 'org-1',
    'full_name': 'Aline Uwase',
  },
  'leases': (id) => {
    'id': id,
    'organisation': 'org-1',
    'unit': 'u1',
    'tenant': 't1',
    'start_date': '2027-01-01',
    'rent': _rent.toApi(),
    'rent_period_months': 1,
    'due_day': 5,
  },
  'deposit_entries': (id) => {
    'id': id,
    'organisation': 'org-1',
    'lease': 'l1',
    'kind': 'received',
    'amount': _rent.toApi(),
    'entry_date': '2027-01-01',
  },
  'invoices': (id) => {
    'id': id,
    'organisation': 'org-1',
    'lease': 'l1',
    'kind': 'utilities',
    'amount': _rent.toApi(),
    'issue_date': '2027-01-01',
    'due_date': '2027-01-10',
    'created_at': '2027-01-01T08:00:00Z',
  },
  'payments': (id) => {
    'id': id,
    'organisation': 'org-1',
    'lease': 'l1',
    'amount': _rent.toApi(),
    'paid_on': '2027-01-06',
    'method': 'cash',
    'created_at': '2027-01-06T08:00:00Z',
  },
  'reversals': (id) => {
    'id': id,
    'organisation': 'org-1',
    'payment': 'p1',
    'reason': 'Typed twice',
    'reversed_on': '2027-01-07',
  },
  'repair_requests': (id) => {
    'id': id,
    'organisation': 'org-1',
    'building': 'b1',
    'category': 'water',
    'urgency': 'urgent',
    'description': 'The tap leaks',
    'status': 'reported',
    'created_at': '2027-01-05T08:00:00Z',
  },
  'repair_updates': (id) => {
    'id': id,
    'organisation': 'org-1',
    'repair': 'r1',
    'kind': 'note',
    'note': 'After 5 pm',
    'created_at': '2027-01-05T09:00:00Z',
  },
  'tasks': (id) => {
    'id': id,
    'organisation': 'org-1',
    'building': 'b1',
    'title': 'Clean the stairs',
    'assignee': 'user-1',
    'status': 'open',
    'created_at': '2027-01-05T08:00:00Z',
  },
  'task_updates': (id) => {
    'id': id,
    'organisation': 'org-1',
    'task': 't1',
    'kind': 'done',
    'created_at': '2027-01-05T09:00:00Z',
  },
  'expenses': (id) => {
    'id': id,
    'organisation': 'org-1',
    'repair': 'r1',
    'category': 'repairs',
    'amount': _rent.toApi(),
    'paid_on': '2027-01-06',
    'method': 'cash',
    'created_at': '2027-01-06T08:00:00Z',
  },
};

/// The phone table of [entity]: sync entities are named like their tables.
TableInfo<Table, dynamic> _table(AppDatabase database, String entity) =>
    database.allTables.singleWhere((table) => table.actualTableName == entity);

void main() {
  test('every record type created offline is covered', () {
    final database = memoryDatabase();
    addTearDown(database.close);

    expect(
      _records.keys.toSet(),
      localRecords(database).keys.toSet().difference(_readOnly),
    );
  });

  for (final entity in _records.keys) {
    test('$entity: the real ID replaces a copy already pulled', () async {
      final database = memoryDatabase();
      addTearDown(database.close);
      final records = localRecords(database)[entity]!;
      await records.save(_records[entity]!('temporary'));
      await records.save(_records[entity]!('real'));

      await records.replaceId('temporary', 'real');

      final rows = await database.select(_table(database, entity)).get();
      expect(rows, hasLength(1));
      expect((rows.single as dynamic).id, 'real');
    });
  }
}
