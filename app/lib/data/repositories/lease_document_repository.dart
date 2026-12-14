import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/data/sync/local_records.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/tenancy_records.dart';

/// A lease's documents: always optional. Adding or removing one needs a
/// connection; the list is kept offline and arrives with sync.
class LeaseDocumentRepository {
  new(this._database, this._api) : _records = tenancyRecords(_database);

  final AppDatabase _database;
  final TenancyApi _api;
  final Map<String, LocalRecords> _records;

  Stream<List<LocalLeaseDocument>> watchDocuments(String leaseId) {
    final query = _database.select(_database.leaseDocuments)
      ..where((row) => row.leaseId.equals(leaseId))
      ..orderBy([(row) => OrderingTerm(expression: row.position)]);
    return query.watch();
  }

  /// Uploads a PDF or a photo of the lease, then lists it straight away.
  /// Throws when offline or refused; nothing is kept for later.
  Future<void> add(
    LocalLease lease,
    List<int> bytes, {
    required String filename,
  }) async {
    final record = await _api.uploadDocument(
      lease.organisationId,
      leaseId: lease.id,
      bytes: bytes,
      filename: filename,
      // One key per upload: a retry after a lost answer stores it once.
      idempotencyKey: OutboxRepository.temporaryId(),
    );
    await _records['lease_documents']!.save(record);
  }

  Future<void> delete(LocalLeaseDocument document) async {
    await _api.deleteDocument(document.organisationId, document.id);
    await _records['lease_documents']!.remove(document.id);
  }
}

final Provider<LeaseDocumentRepository> leaseDocumentRepositoryProvider =
    Provider<LeaseDocumentRepository>(
      (ref) => LeaseDocumentRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(tenancyApiProvider),
      ),
    );
