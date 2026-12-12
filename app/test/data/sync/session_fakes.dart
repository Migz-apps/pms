import 'dart:async';

import 'package:dio/dio.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/sync_api.dart';

import 'fakes.dart';

/// The cursor a signed-out pull returns: the server's latest position.
const publicCursor = '900';

/// A server that answers like the real one: the account's records when the
/// phone sends its token, public data only (and no organisations) when not.
class SessionAwareSyncApi implements SyncApi {
  new(this._session);

  final Session _session;

  /// What a signed-in pull sends back for a cursor.
  Json Function(String cursor) signedInPull = emptyPull;

  /// Results of a signed-in push, one per change.
  List<Json> Function(List<Json> changes) pushResults = (_) => [];

  /// While set, answers wait for it: the server has replied, but the reply
  /// is still on its way to the phone.
  Completer<void>? inTransit;

  /// Each pull's cursor, and the token it was sent with.
  final pulls = <(String, String?)>[];

  /// The connection is lost before pulls reach the server.
  bool pullFails = false;

  @override
  Future<Json> pull(String cursor) async {
    final token = _session.token;
    pulls.add((cursor, token));
    if (pullFails) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/v1/sync/pull'),
        type: DioExceptionType.connectionError,
      );
    }
    final body = token == null ? emptyPull(publicCursor) : signedInPull(cursor);
    await inTransit?.future;
    return body;
  }

  @override
  Future<List<Json>> push(int sentAt, List<Json> changes) async {
    if (_session.token == null) {
      final options = RequestOptions(path: '/api/v1/sync/push');
      throw DioException(
        requestOptions: options,
        response: Response(requestOptions: options, statusCode: 401),
      );
    }
    final results = pushResults(changes);
    await inTransit?.future;
    return results;
  }
}
