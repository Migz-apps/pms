import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_me.dart';

/// Errors of one kind at one place in the code (backend ErrorGroup).
class ErrorGroupSummary {
  const new({
    required this.id,
    required this.source,
    required this.kind,
    required this.title,
    required this.location,
    required this.lastSeenAt,
    required this.firstSeenAt,
    required this.occurrences,
    required this.open,
    required this.resolvedAt,
    required this.resolvedBy,
    required this.cameBackAt,
  });

  factory fromJson(Json json) => ErrorGroupSummary(
    id: json['id'] as String,
    source: json['source'] as String,
    kind: json['kind'] as String,
    title: json['title'] as String,
    location: json['location'] as String,
    firstSeenAt: momentOf(json['first_seen_at'])!,
    lastSeenAt: momentOf(json['last_seen_at'])!,
    occurrences: json['occurrences'] as int,
    open: json['status'] == 'open',
    resolvedAt: momentOf(json['resolved_at']),
    resolvedBy: json['resolved_by'] as String?,
    cameBackAt: momentOf(json['came_back_at']),
  );

  final String id;

  /// "server", "android", "ios" or "web".
  final String source;
  final String kind;
  final String title;
  final String location;
  final DateTime firstSeenAt;
  final DateTime lastSeenAt;
  final int occurrences;
  final bool open;
  final DateTime? resolvedAt;
  final String? resolvedBy;

  /// When it happened again after being resolved.
  final DateTime? cameBackAt;
}

class ErrorOccurrence {
  const new({
    required this.occurredAt,
    required this.message,
    required this.stack,
    required this.requestId,
    required this.endpoint,
    required this.appVersion,
  });

  factory fromJson(Json json) => ErrorOccurrence(
    occurredAt: momentOf(json['occurred_at'])!,
    message: json['message'] as String,
    stack: json['stack'] as String,
    requestId: json['request_id'] as String,
    endpoint: json['endpoint'] as String,
    appVersion: [
      if ((json['app_version'] as String).isNotEmpty) json['app_version'],
      if (json['app_build'] != null) '(${json['app_build']})',
    ].join(' '),
  );

  final DateTime occurredAt;
  final String message;
  final String stack;
  final String requestId;
  final String endpoint;

  /// "0.2.0 (7)" for app errors; empty for the server's.
  final String appVersion;
}

class ErrorDetail {
  const new({required this.group, required this.occurrences});

  factory fromJson(Json json) => ErrorDetail(
    group: ErrorGroupSummary.fromJson(json),
    occurrences: [
      for (final event
          in (json['occurrences_shown'] as List<dynamic>).cast<Json>())
        ErrorOccurrence.fromJson(event),
    ],
  );

  final ErrorGroupSummary group;

  /// The latest ones, newest first.
  final List<ErrorOccurrence> occurrences;
}

/// How one API endpoint answered over the period. Times are in milliseconds;
/// a percentile is null when it is slower than the last time band.
class EndpointFigures {
  const new({
    required this.method,
    required this.route,
    required this.requests,
    required this.averageMs,
    required this.p50Ms,
    required this.p95Ms,
    required this.maxMs,
    required this.serverErrors,
  });

  factory fromJson(Json json) => EndpointFigures(
    method: json['method'] as String,
    route: json['route'] as String,
    requests: json['requests'] as int,
    averageMs: json['average_ms'] as int?,
    p50Ms: json['p50_ms'] as int?,
    p95Ms: json['p95_ms'] as int?,
    maxMs: json['max_ms'] as int,
    serverErrors: json['server_errors'] as int,
  );

  final String method;
  final String route;
  final int requests;
  final int? averageMs;
  final int? p50Ms;
  final int? p95Ms;
  final int maxMs;
  final int serverErrors;
}

class TableSize {
  const new({required this.name, required this.sizeBytes});

  final String name;
  final int sizeBytes;
}

class DatabaseFigures {
  const new({
    required this.sizeBytes,
    required this.connections,
    required this.largestTables,
  });

  factory fromJson(Json json) => DatabaseFigures(
    sizeBytes: json['size_bytes'] as int,
    connections: json['connections'] as int,
    largestTables: [
      for (final table
          in (json['largest_tables'] as List<dynamic>).cast<Json>())
        TableSize(
          name: table['name'] as String,
          sizeBytes: table['size_bytes'] as int,
        ),
    ],
  );

  final int sizeBytes;
  final int connections;
  final List<TableSize> largestTables;
}

class Performance {
  const new({
    required this.requests,
    required this.serverErrors,
    required this.endpoints,
    required this.database,
  });

  factory fromJson(Json json) => Performance(
    requests: json['requests'] as int,
    serverErrors: json['server_errors'] as int,
    endpoints: [
      for (final row in (json['endpoints'] as List<dynamic>).cast<Json>())
        EndpointFigures.fromJson(row),
    ],
    database: DatabaseFigures.fromJson(json['database'] as Json),
  );

  final int requests;
  final int serverErrors;

  /// Where the most time went first.
  final List<EndpointFigures> endpoints;
  final DatabaseFigures database;
}

class SlowRequestRow {
  const new({
    required this.occurredAt,
    required this.method,
    required this.route,
    required this.status,
    required this.durationMs,
    required this.requestId,
  });

  factory fromJson(Json json) => SlowRequestRow(
    occurredAt: momentOf(json['occurred_at'])!,
    method: json['method'] as String,
    route: json['route'] as String,
    status: json['status'] as int,
    durationMs: json['duration_ms'] as int,
    requestId: json['request_id'] as String,
  );

  final DateTime occurredAt;
  final String method;
  final String route;
  final int status;
  final int durationMs;
  final String requestId;
}

/// An offline change the server refused: who made it and which fields.
class RefusedChangeRow {
  const new({
    required this.id,
    required this.createdAt,
    required this.entity,
    required this.recordId,
    required this.fields,
    required this.author,
  });

  factory fromJson(Json json) => RefusedChangeRow(
    id: json['id'] as String,
    createdAt: momentOf(json['created_at'])!,
    entity: json['entity'] as String,
    recordId: json['record_id'] as String,
    fields: (json['fields'] as List<dynamic>).cast<String>(),
    author: PersonRef.fromJson(json['author'] as Json),
  );

  final String id;
  final DateTime createdAt;
  final String entity;
  final String recordId;
  final List<String> fields;
  final PersonRef author;
}
