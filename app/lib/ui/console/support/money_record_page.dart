import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_support.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/support/reverse_action.dart';
import 'package:pms/ui/console/support/search_page.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';

typedef _MoneyQuery = ({ReversibleRecord record, String id});

final FutureProviderFamily<MoneyRecordSummary, _MoneyQuery>
_moneyRecordProvider = FutureProvider.autoDispose
    .family<MoneyRecordSummary, _MoneyQuery>((ref, query) {
      final api = ref.read(consoleRecordsApiProvider);
      return query.record == ReversibleRecord.payment
          ? api.payment(query.id)
          : api.charge(query.id);
    });

/// One payment or charge, for support: what it is, whose lease, and the
/// Reverse button owners of the platform team use after the owner's 7 days.
class MoneyRecordPage extends ConsumerWidget {
  const new({required this.record, required this.id, super.key});

  /// [ReversibleRecord.payment] or [ReversibleRecord.charge].
  final ReversibleRecord record;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final query = (record: record, id: id);
    final found = ref.watch(_moneyRecordProvider(query));
    void reload() => ref.invalidate(_moneyRecordProvider(query));
    final payment = record == ReversibleRecord.payment;
    return DetailTemplate(
      title:
          found.value?.label ??
          (payment ? texts.consolePayment : texts.consoleCharge),
      onRefresh: () => ref.refresh(_moneyRecordProvider(query).future),
      sections: asyncSections(
        context,
        found,
        onRetry: reload,
        data: (value) => [
          SectionCard(
            title: value.amount.format(consoleLocale),
            action: reverseButton(
              context,
              ref,
              record: record,
              id: id,
              reversal: value.reversal,
              onDone: reload,
            ),
            child: Column(
              children: [
                FactRow(
                  label: payment ? texts.consolePaidOn : texts.consoleDueOn,
                  value: dayLabel(value.day),
                ),
                FactRow(
                  label: texts.consoleOrganisation,
                  value: value.organisation.name,
                ),
                if (value.reversal case final reversal?)
                  FactRow(
                    label: texts.consoleReversed,
                    value: reversalText(texts, reversal),
                  ),
              ],
            ),
          ),
          SectionCard(
            title: texts.consoleLease,
            action: TextButton(
              onPressed: () =>
                  context.go(supportPath('leases', value.lease.id)),
              child: Text(texts.consoleOpen),
            ),
            child: Text(leaseText(texts, value.lease)),
          ),
        ],
      ),
    );
  }
}
