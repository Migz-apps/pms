import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_monitoring.dart';

/// One scheduled job and its latest run (backend monitoring.jobs).
class JobRow {
  const new({
    required this.name,
    required this.label,
    required this.every,
    required this.late,
    required this.lastStartedAt,
    required this.lastFinishedAt,
    required this.lastStatus,
    required this.lastSummary,
    required this.lastError,
    required this.failuresInARow,
  });

  factory fromJson(Json json) => JobRow(
    name: json['name'] as String,
    label: json['label'] as String,
    every: Duration(seconds: json['every_seconds'] as int),
    late: json['late'] as bool,
    lastStartedAt: momentOf(json['last_started_at']),
    lastFinishedAt: momentOf(json['last_finished_at']),
    lastStatus: json['last_status'] as String,
    lastSummary: json['last_summary'] as String,
    lastError: json['last_error'] as String,
    failuresInARow: json['failures_in_a_row'] as int,
  );

  final String name;
  final String label;
  final Duration every;

  /// It has not started within its interval and leeway.
  final bool late;
  final DateTime? lastStartedAt;
  final DateTime? lastFinishedAt;

  /// "running", "ok", "failed", or empty when it never ran.
  final String lastStatus;
  final String lastSummary;
  final String lastError;
  final int failuresInARow;
}

class BackupStatus {
  const new({
    required this.finishedAt,
    required this.succeeded,
    required this.sizeBytes,
    required this.note,
    required this.late,
  });

  factory fromJson(Json json) {
    final last = json['last'] as Json?;
    return BackupStatus(
      finishedAt: momentOf(last?['finished_at']),
      succeeded: last?['succeeded'] as bool?,
      sizeBytes: last?['size_bytes'] as int?,
      note: last?['note'] as String? ?? '',
      late: json['late'] as bool,
    );
  }

  /// Null when no backup was ever recorded.
  final DateTime? finishedAt;
  final bool? succeeded;
  final int? sizeBytes;
  final String note;
  final bool late;
}

class FailedDelivery {
  const new({
    required this.kind,
    required this.channel,
    required this.state,
    required this.attempts,
    required this.lastError,
    required this.createdAt,
  });

  factory fromJson(Json json) => FailedDelivery(
    kind: json['kind'] as String,
    channel: json['channel'] as String,
    state: json['state'] as String,
    attempts: json['attempts'] as int,
    lastError: json['last_error'] as String,
    createdAt: momentOf(json['created_at'])!,
  );

  final String kind;
  final String channel;

  /// "failed", "expired" or "no_device".
  final String state;
  final int attempts;
  final String lastError;
  final DateTime createdAt;
}

/// Readings the server's system offers; null where it offers none.
class ServerHealth {
  const new({
    required this.diskTotalBytes,
    required this.diskFreeBytes,
    required this.memoryTotalBytes,
    required this.memoryAvailableBytes,
    required this.load,
    required this.uptime,
  });

  factory fromJson(Json json) {
    final disk = json['disk'] as Json;
    final memory = json['memory'] as Json?;
    final uptime = json['uptime_seconds'] as int?;
    return ServerHealth(
      diskTotalBytes: disk['total_bytes'] as int,
      diskFreeBytes: disk['free_bytes'] as int,
      memoryTotalBytes: memory?['total_bytes'] as int?,
      memoryAvailableBytes: memory?['available_bytes'] as int?,
      load: (json['load'] as List<dynamic>?)?.cast<num>(),
      uptime: uptime == null ? null : Duration(seconds: uptime),
    );
  }

  final int diskTotalBytes;
  final int diskFreeBytes;
  final int? memoryTotalBytes;
  final int? memoryAvailableBytes;

  /// Average load over 1, 5 and 15 minutes.
  final List<num>? load;
  final Duration? uptime;
}

class Failures {
  const new({
    required this.jobs,
    required this.backup,
    required this.deliveryDays,
    required this.deliveryCounts,
    required this.failedDeliveries,
    required this.refusedChanges,
    required this.server,
    required this.database,
  });

  factory fromJson(Json json) {
    final deliveries = json['deliveries'] as Json;
    return Failures(
      jobs: [
        for (final job in (json['jobs'] as List<dynamic>).cast<Json>())
          JobRow.fromJson(job),
      ],
      backup: BackupStatus.fromJson(json['backup'] as Json),
      deliveryDays: deliveries['days'] as int,
      deliveryCounts: (deliveries['counts'] as Json).cast<String, int>(),
      failedDeliveries: [
        for (final row in (deliveries['latest'] as List<dynamic>).cast<Json>())
          FailedDelivery.fromJson(row),
      ],
      refusedChanges: json['refused_changes'] as int,
      server: ServerHealth.fromJson(json['server'] as Json),
      database: DatabaseFigures.fromJson(json['database'] as Json),
    );
  }

  final List<JobRow> jobs;
  final BackupStatus backup;
  final int deliveryDays;

  /// Undelivered notifications per state over [deliveryDays].
  final Map<String, int> deliveryCounts;
  final List<FailedDelivery> failedDeliveries;

  /// Offline changes refused in the last 30 days.
  final int refusedChanges;
  final ServerHealth server;
  final DatabaseFigures database;
}

/// What the author of a refused change typed, and what the server had then.
class RefusedChangeValues {
  const new({required this.row, required this.typed, required this.server});

  factory fromJson(Json json) => RefusedChangeValues(
    row: RefusedChangeRow.fromJson(json),
    typed: json['typed'] as Json,
    server: json['server'] as Json,
  );

  final RefusedChangeRow row;
  final Json typed;
  final Json server;
}
