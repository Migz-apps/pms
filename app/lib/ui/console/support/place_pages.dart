import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_places.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/support/person_page.dart';
import 'package:pms/ui/console/support/reverse_action.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';

final FutureProviderFamily<BuildingPage, String> consoleBuildingProvider =
    FutureProvider.autoDispose.family<BuildingPage, String>(
      (ref, id) => ref.read(consoleRecordsApiProvider).building(id),
    );

final FutureProviderFamily<LeasePage, String> consoleLeaseProvider =
    FutureProvider.autoDispose.family<LeasePage, String>(
      (ref, id) => ref.read(consoleRecordsApiProvider).lease(id),
    );

/// Records an owner may undo, each with its Reverse button or the reason it
/// was reversed.
Widget _reversible(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations texts, {
  required String title,
  required List<ReversibleRow> rows,
  required ReversibleRecord record,
  required VoidCallback reload,
}) => SectionCard(
  title: title,
  padded: false,
  child: Column(
    children: [
      for (final row in rows)
        ListTile(
          title: Text('${row.label} · ${row.amount.format(consoleLocale)}'),
          subtitle: Text(
            [
              dayLabel(row.day),
              if (row.reversal case final reversal?)
                reversalText(texts, reversal),
            ].join('\n'),
          ),
          trailing: reverseButton(
            context,
            ref,
            record: record,
            id: row.id,
            reversal: row.reversal,
            onDone: reload,
          ),
        ),
      if (rows.isEmpty) ListTile(title: Text(texts.consoleNoneYet)),
    ],
  ),
);

/// One building, for support: where it is, who runs it, and its latest
/// expenses (which owners of the platform team may reverse).
class BuildingSupportPage extends ConsumerWidget {
  const new({required this.buildingId, super.key});

  final String buildingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final building = ref.watch(consoleBuildingProvider(buildingId));
    void reload() => ref.invalidate(consoleBuildingProvider(buildingId));
    return DetailTemplate(
      title: building.value?.summary.name ?? texts.consoleBuilding,
      onRefresh: () => ref.refresh(consoleBuildingProvider(buildingId).future),
      sections: asyncSections(
        context,
        building,
        onRetry: reload,
        data: (page) => [
          SectionCard(
            title: page.summary.organisation.name,
            child: Column(
              children: [
                FactRow(
                  label: texts.consoleAddress,
                  value: page.summary.address,
                ),
                if (page.landmark.isNotEmpty)
                  FactRow(label: texts.consoleLandmark, value: page.landmark),
                FactRow(
                  label: texts.consoleUnitsLet,
                  value: '${page.unitsLet} / ${page.units}',
                ),
                for (final manager in page.managers)
                  FactRow(
                    label: manager.person.fullName,
                    value: placeRoleLabel(texts, manager.role),
                  ),
              ],
            ),
          ),
          _reversible(
            context,
            ref,
            texts,
            title: texts.consoleExpenses,
            rows: page.expenses,
            record: ReversibleRecord.expense,
            reload: reload,
          ),
        ],
      ),
    );
  }
}

/// One lease, for support: its terms and its deposit entries (which owners
/// of the platform team may reverse).
class LeaseSupportPage extends ConsumerWidget {
  const new({required this.leaseId, super.key});

  final String leaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final lease = ref.watch(consoleLeaseProvider(leaseId));
    void reload() => ref.invalidate(consoleLeaseProvider(leaseId));
    return DetailTemplate(
      title: lease.value?.summary.tenant ?? texts.consoleLease,
      onRefresh: () => ref.refresh(consoleLeaseProvider(leaseId).future),
      sections: asyncSections(
        context,
        lease,
        onRetry: reload,
        data: (page) => [
          SectionCard(
            title: page.summary.place,
            child: Column(
              children: [
                FactRow(
                  label: texts.consoleOrganisation,
                  value: page.organisation.name,
                ),
                FactRow(
                  label: texts.consoleRent,
                  value: texts.consoleRentEvery(
                    page.rent.format(consoleLocale),
                    page.rentPeriodMonths,
                  ),
                ),
                FactRow(
                  label: texts.consoleStarts,
                  value: dayLabel(page.summary.startDate),
                ),
                if (page.summary.endedOn ?? page.endDate case final end?)
                  FactRow(label: texts.consoleEnds, value: dayLabel(end)),
              ],
            ),
          ),
          _reversible(
            context,
            ref,
            texts,
            title: texts.consoleDepositEntries,
            rows: page.depositEntries,
            record: ReversibleRecord.depositEntry,
            reload: reload,
          ),
        ],
      ),
    );
  }
}
