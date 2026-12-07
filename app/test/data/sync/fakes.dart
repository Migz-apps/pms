import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';

/// A fresh phone database in memory (real SQLite).
AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// A server that answers from scripted responses and records what it got.
class FakeSyncApi implements SyncApi {
  final pulls = <Json>[];
  final pushes = <List<Json>>[];
  final pushedBatches = <List<Json>>[];
  final pulledCursors = <String>[];
  bool pushFails = false;
  bool pullFails = false;

  @override
  Future<Json> pull(String cursor) async {
    pulledCursors.add(cursor);
    if (pullFails) throw _offline();
    return pulls.isEmpty ? emptyPull(cursor) : pulls.removeAt(0);
  }

  @override
  Future<List<Json>> push(int sentAt, List<Json> changes) async {
    pushedBatches.add(changes);
    if (pushFails) throw _offline();
    return pushes.removeAt(0);
  }

  DioException _offline() => DioException(
    requestOptions: RequestOptions(path: '/sync'),
    type: DioExceptionType.connectionError,
  );
}

Json emptyPull(String cursor, {List<String> organisations = const []}) => {
  'cursor': cursor,
  'has_more': false,
  'changes': <String, dynamic>{},
  'deleted': <String, dynamic>{},
  'access': {'organisation_ids': organisations},
};

const rwanda = <String, dynamic>{
  'code': 'RW',
  'name': 'Rwanda',
  'currency': 'RWF',
  'calling_code': '250',
  'trunk_prefix': '0',
  'national_number_length': 9,
  'mobile_prefixes': ['72', '73', '78', '79'],
  'languages': ['rw', 'en', 'fr'],
  'default_language': 'rw',
  'timezone': 'Africa/Kigali',
  'date_format': 'DD/MM/YYYY',
};

Json organisation(String id, String name, {String role = 'owner'}) => {
  'id': id,
  'name': name,
  'country': 'RW',
  'role': role,
};

Json member(String id, String organisationId, {String role = 'staff'}) => {
  'id': id,
  'organisation': organisationId,
  'user': 'user-$id',
  'phone': '+250788000000',
  'email': null,
  'full_name': 'Member $id',
  'role': role,
};
