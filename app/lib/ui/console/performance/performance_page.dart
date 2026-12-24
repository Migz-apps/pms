import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_monitoring.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/dashboard_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/stat_card.dart';

final FutureProviderFamily<Performance, int> consolePerformanceProvider =
    FutureProvider.autoDispose.family<Performance, int>(
      (ref, hours) =>
          ref.read(consoleRecordsApiProvider).performance(hours: hours),
    );

const int _day = 24;
const int _week = 7 * 24;

/// How the API answered over the last day or week: per endpoint, where the
/// most time went first, with the database's size.
class PerformancePage extends ConsumerStatefulWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  ConsumerState<PerformancePage> createState() => _PerformancePageState();
}

class _PerformancePageState extends ConsumerState<PerformancePage> {
  int _hours = _day;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final performance = ref.watch(consolePerformanceProvider(_hours));
    final value = performance.value;
    return DashboardTemplate(
      title: widget.title,
      onRefresh: () => ref.refresh(consolePerformanceProvider(_hours).future),
      actions: [
        TextButton(
          onPressed: () =>
              context.go('/${Destination.performance.segment}/slow-requests'),
          child: Text(texts.consoleSlowRequests),
        ),
      ],
      cards: [
        if (value != null) ...[
          StatCard(
            label: texts.consoleRequests,
            value: countText(value.requests),
          ),
          StatCard(
            label: texts.consoleServerErrors,
            value: countText(value.serverErrors),
          ),
          StatCard(
            label: texts.consoleDatabaseSize,
            value: bytesText(value.database.sizeBytes),
          ),
          StatCard(
            label: texts.consoleDatabaseConnections,
            value: countText(value.database.connections),
          ),
        ],
      ],
      sections: [
        ChoiceChipsField<int>(
          label: texts.consolePeriod,
          options: [
            ChipOption(value: _day, label: texts.consoleLastDay),
            ChipOption(value: _week, label: texts.consoleLastWeek),
          ],
          selected: _hours,
          onSelected: (hours) => setState(() => _hours = hours),
        ),
        ...asyncSections(
          context,
          performance,
          onRetry: () => ref.invalidate(consolePerformanceProvider(_hours)),
          data: (value) => [
            _endpoints(texts, value.endpoints),
            SectionCard(
              title: texts.consoleLargestTables,
              child: Column(
                children: [
                  for (final table in value.database.largestTables)
                    FactRow(
                      label: table.name,
                      value: bytesText(table.sizeBytes),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _endpoints(AppLocalizations texts, List<EndpointFigures> endpoints) {
    String ms(int? value) =>
        msText(value, slower: texts.consoleOverFiveSeconds);
    return SectionCard(
      title: texts.consoleEndpoints,
      padded: false,
      child: endpoints.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Text(texts.consoleNoRequests),
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text(texts.consoleEndpoint)),
                  DataColumn(label: Text(texts.consoleRequests), numeric: true),
                  DataColumn(label: Text(texts.consoleAverage), numeric: true),
                  DataColumn(label: Text(texts.consoleMedian), numeric: true),
                  DataColumn(label: Text(texts.consoleP95), numeric: true),
                  DataColumn(label: Text(texts.consoleSlowest), numeric: true),
                  DataColumn(
                    label: Text(texts.consoleServerErrors),
                    numeric: true,
                  ),
                ],
                rows: [
                  for (final row in endpoints)
                    DataRow(
                      cells: [
                        DataCell(Text('${row.method} ${row.route}')),
                        DataCell(Text(countText(row.requests))),
                        DataCell(Text(ms(row.averageMs))),
                        DataCell(Text(ms(row.p50Ms))),
                        DataCell(Text(ms(row.p95Ms))),
                        DataCell(Text(ms(row.maxMs))),
                        DataCell(Text(countText(row.serverErrors))),
                      ],
                    ),
                ],
              ),
            ),
    );
  }
}

/// Requests that took a second or more, newest first, each with the request
/// ID that finds it in the server's log.
class SlowRequestsPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SlowRequestsPage> createState() => _SlowRequestsPageState();
}

class _SlowRequestsPageState extends ConsumerState<SlowRequestsPage> {
  late final CursorPager<SlowRequestRow> _pager = startPager(
    (next) => ref.read(consoleRecordsApiProvider).slowRequests(next: next),
  );

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _pager,
      builder: (context, _) => pagedList(
        context,
        title: texts.consoleSlowRequests,
        pager: _pager,
        empty: EmptyState(
          icon: Icons.speed,
          title: texts.consoleNoSlowRequests,
        ),
        row: (slow) => ListTile(
          title: Text('${slow.method} ${slow.route}'),
          subtitle: Text(
            [
              atText(context, slow.occurredAt),
              '${slow.status}',
              if (slow.requestId.isNotEmpty)
                texts.consoleRequestId(slow.requestId),
            ].join(' · '),
          ),
          trailing: Text(
            msText(slow.durationMs, slower: texts.consoleOverFiveSeconds),
          ),
        ),
      ),
    );
  }
}
