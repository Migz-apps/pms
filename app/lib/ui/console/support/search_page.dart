import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_support.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/support/reverse_action.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

final FutureProviderFamily<SearchResults, String> consoleSearchProvider =
    FutureProvider.autoDispose.family<SearchResults, String>(
      (ref, term) => ref.read(consoleRecordsApiProvider).search(term),
    );

/// Where a support page is, under Support search.
String supportPath(String kind, String id) =>
    '/${Destination.supportSearch.segment}/$kind/$id';

/// One search box for support: people by name or by their full phone number
/// or email, buildings by name or address, payments by receipt number or
/// reference, charges by number. Each search is in the audit log.
class SupportSearchPage extends ConsumerStatefulWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  ConsumerState<SupportSearchPage> createState() => _SupportSearchPageState();
}

class _SupportSearchPageState extends ConsumerState<SupportSearchPage> {
  final _query = TextEditingController();
  String? _term;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _search() {
    final term = _query.text.trim();
    setState(() => _term = term.length < 2 ? null : term);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final term = _term;
    return DetailTemplate(
      title: widget.title,
      header: TextField(
        controller: _query,
        autofocus: true,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          labelText: texts.consoleSearchLabel,
          helperText: texts.consoleSearchHelp,
          helperMaxLines: 3,
          prefixIcon: const Icon(Icons.search),
        ),
        onSubmitted: (_) => _search(),
      ),
      sections: term == null
          ? const []
          : asyncSections(
              context,
              ref.watch(consoleSearchProvider(term)),
              onRetry: () => ref.invalidate(consoleSearchProvider(term)),
              data: (results) => results.isEmpty
                  ? [
                      EmptyState(
                        icon: Icons.search_off,
                        title: texts.consoleNothingFound,
                      ),
                    ]
                  : _groups(context, texts, results),
            ),
    );
  }

  List<Widget> _groups(
    BuildContext context,
    AppLocalizations texts,
    SearchResults results,
  ) => [
    if (results.people.isNotEmpty)
      _group(texts.consolePeople, [
        for (final found in results.people)
          ListTile(
            title: Text(found.person.fullName),
            subtitle: Text(
              [
                found.person.contact,
                texts.consoleJoined(dayLabel(found.createdAt)),
              ].join(' · '),
            ),
            trailing: _personBadge(texts, found),
            onTap: () => context.go(supportPath('people', found.person.id)),
          ),
      ]),
    if (results.buildings.isNotEmpty)
      _group(texts.consoleBuildings, [
        for (final building in results.buildings)
          ListTile(
            title: Text(building.name),
            subtitle: Text(
              [
                building.organisation.name,
                building.address,
              ].where((part) => part.isNotEmpty).join(' · '),
            ),
            onTap: () => context.go(supportPath('buildings', building.id)),
          ),
      ]),
    if (results.payments.isNotEmpty)
      _group(texts.consolePayments, [
        for (final payment in results.payments)
          _moneyTile(context, texts, payment, 'payments'),
      ]),
    if (results.charges.isNotEmpty)
      _group(texts.consoleCharges, [
        for (final charge in results.charges)
          _moneyTile(context, texts, charge, 'charges'),
      ]),
  ];

  Widget _group(String title, List<Widget> tiles) => SectionCard(
    title: title,
    padded: false,
    child: Column(children: tiles),
  );

  Widget? _personBadge(AppLocalizations texts, PersonSummary found) =>
      switch (found) {
        PersonSummary(deleted: true) => StatusBadge(
          label: texts.consoleDeleted,
          tone: StatusTone.neutral,
        ),
        PersonSummary(isActive: false) => StatusBadge(
          label: texts.consoleSuspended,
          tone: StatusTone.error,
        ),
        PersonSummary(platformTeam: true) => StatusBadge(
          label: texts.consolePlatformTeam,
          tone: StatusTone.info,
        ),
        _ => null,
      };

  Widget _moneyTile(
    BuildContext context,
    AppLocalizations texts,
    MoneyRecordSummary record,
    String kind,
  ) => ListTile(
    title: Text('${record.label} · ${record.amount.format(consoleLocale)}'),
    subtitle: Text(
      '${leaseText(texts, record.lease)}\n${record.organisation.name} · '
      '${dayLabel(record.day)}',
    ),
    isThreeLine: true,
    trailing: record.reversal == null
        ? null
        : StatusBadge(
            label: texts.consoleReversed,
            tone: StatusTone.neutral,
            icon: Icons.undo,
          ),
    onTap: () => context.go(supportPath(kind, record.id)),
  );
}
