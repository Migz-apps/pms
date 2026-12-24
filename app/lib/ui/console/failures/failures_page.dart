import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_failures.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

final FutureProvider<Failures> consoleFailuresProvider =
    FutureProvider.autoDispose<Failures>(
      (ref) => ref.read(consoleRecordsApiProvider).failures(),
    );

/// What went wrong or is late: scheduled jobs, backups, notifications that
/// could not be delivered, offline changes the server refused, and the
/// server's health.
class FailuresPage extends ConsumerWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return DetailTemplate(
      title: title,
      onRefresh: () => ref.refresh(consoleFailuresProvider.future),
      sections: asyncSections(
        context,
        ref.watch(consoleFailuresProvider),
        onRetry: () => ref.invalidate(consoleFailuresProvider),
        data: (failures) => [
          SectionCard(
            title: texts.consoleJobs,
            padded: false,
            child: Column(
              children: [
                for (final job in failures.jobs) _job(context, texts, job),
              ],
            ),
          ),
          _backup(context, texts, failures.backup),
          _deliveries(context, texts, failures),
          SectionCard(
            title: texts.consoleRefusedChanges,
            action: TextButton(
              onPressed: () => context.go(
                '/${Destination.failures.segment}/refused-changes',
              ),
              child: Text(texts.consoleSeeAll),
            ),
            child: FactRow(
              label: texts.consoleLast30Days,
              value: countText(failures.refusedChanges),
            ),
          ),
          _server(texts, failures),
        ],
      ),
    );
  }

  Widget _job(BuildContext context, AppLocalizations texts, JobRow job) {
    final (label, tone) = switch (job) {
      JobRow(late: true) => (texts.consoleLate, StatusTone.warning),
      JobRow(lastStatus: 'failed') => (texts.consoleFailed, StatusTone.error),
      JobRow(lastStatus: 'running') => (texts.consoleRunning, StatusTone.info),
      JobRow(lastStatus: 'ok') => (texts.consoleOk, StatusTone.success),
      _ => (texts.consoleNeverRan, StatusTone.neutral),
    };
    return ListTile(
      title: Text(job.label),
      subtitle: Text(
        [
          if (job.lastStartedAt case final started?)
            texts.consoleLastStarted(atText(context, started)),
          if (job.failuresInARow > 0)
            texts.consoleFailuresInARow(job.failuresInARow),
          job.lastError,
          job.lastSummary,
        ].where((line) => line.isNotEmpty).join('\n'),
      ),
      trailing: StatusBadge(label: label, tone: tone),
    );
  }

  Widget _backup(
    BuildContext context,
    AppLocalizations texts,
    BackupStatus backup,
  ) => SectionCard(
    title: texts.consoleBackups,
    action: backup.late
        ? StatusBadge(label: texts.consoleLate, tone: StatusTone.warning)
        : null,
    child: switch (backup.finishedAt) {
      null => Text(texts.consoleNoBackupRecorded),
      final finished => Column(
        children: [
          FactRow(
            label: texts.consoleLastBackup,
            value: atText(context, finished),
          ),
          FactRow(
            label: texts.consoleBackupResult,
            value: backup.succeeded ?? false
                ? texts.consoleOk
                : texts.consoleFailed,
          ),
          if (backup.sizeBytes case final size?)
            FactRow(label: texts.consoleSize, value: bytesText(size)),
          if (backup.note.isNotEmpty)
            FactRow(label: texts.consoleNote, value: backup.note),
        ],
      ),
    },
  );

  Widget _deliveries(
    BuildContext context,
    AppLocalizations texts,
    Failures failures,
  ) => SectionCard(
    title: texts.consoleUndeliveredNotifications(failures.deliveryDays),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(:key, :value) in failures.deliveryCounts.entries)
          FactRow(label: _deliveryState(texts, key), value: countText(value)),
        for (final delivery in failures.failedDeliveries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${delivery.kind} · ${delivery.channel}'),
            subtitle: Text(
              [
                atText(context, delivery.createdAt),
                _deliveryState(texts, delivery.state),
                delivery.lastError,
              ].where((part) => part.isNotEmpty).join(' · '),
            ),
          ),
      ],
    ),
  );

  String _deliveryState(AppLocalizations texts, String state) =>
      switch (state) {
        'failed' => texts.consoleFailed,
        'expired' => texts.consoleTooOldToSend,
        _ => texts.consoleNoDevice,
      };

  Widget _server(AppLocalizations texts, Failures failures) {
    final server = failures.server;
    final unavailable = texts.consoleNotOnThisSystem;
    return SectionCard(
      title: texts.consoleServer,
      child: Column(
        children: [
          FactRow(
            label: texts.consoleDiskFree,
            value:
                '${bytesText(server.diskFreeBytes)} / '
                '${bytesText(server.diskTotalBytes)}',
          ),
          FactRow(
            label: texts.consoleMemoryAvailable,
            value: switch ((
              server.memoryAvailableBytes,
              server.memoryTotalBytes,
            )) {
              (final free?, final total?) =>
                '${bytesText(free)} / ${bytesText(total)}',
              _ => unavailable,
            },
          ),
          FactRow(
            label: texts.consoleLoad,
            value: server.load?.join(' · ') ?? unavailable,
          ),
          FactRow(
            label: texts.consoleUptime,
            value: switch (server.uptime) {
              final uptime? => texts.consoleDaysHours(
                uptime.inDays,
                uptime.inHours % Duration.hoursPerDay,
              ),
              null => unavailable,
            },
          ),
          FactRow(
            label: texts.consoleDatabaseSize,
            value: bytesText(failures.database.sizeBytes),
          ),
        ],
      ),
    );
  }
}
