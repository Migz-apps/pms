import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/console/console_figures.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/money/billing_providers.dart';

final FutureProvider<Earnings> consoleEarningsProvider =
    FutureProvider.autoDispose<Earnings>(
      (ref) => ref.read(consoleRecordsApiProvider).earnings(),
    );

/// Platform fees and subscriptions start with online payments; until then,
/// the rent landlords record through the platform, month by month.
class EarningsPage extends ConsumerWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return DetailTemplate(
      title: title,
      onRefresh: () => ref.refresh(consoleEarningsProvider.future),
      sections: asyncSections(
        context,
        ref.watch(consoleEarningsProvider),
        onRetry: () => ref.invalidate(consoleEarningsProvider),
        data: (earnings) => [
          SectionCard(
            title: texts.consolePlatformEarnings,
            child: Column(
              children: [
                FactRow(
                  label: texts.consolePlatformFees,
                  value: texts.consoleStartsWithPayments,
                ),
                FactRow(
                  label: texts.consoleSubscriptions,
                  value: texts.consoleStartsWithPayments,
                ),
                FactRow(
                  label: texts.consoleInAppPayments,
                  value: countText(earnings.inAppPayments),
                ),
              ],
            ),
          ),
          SectionCard(
            title: texts.consoleRentRecorded,
            padded: false,
            child: Column(
              children: [
                for (final month in earnings.months.reversed)
                  _month(texts, month),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _month(AppLocalizations texts, EarningsMonth month) => ListTile(
    title: Text(monthLabel(month.month)),
    subtitle: Text(
      month.currencies.isEmpty
          ? texts.consoleNothingRecorded
          : [
              texts.consoleLandlordsRecording(month.landlordsRecording),
              for (final currency in month.currencies)
                for (final MapEntry(:key, :value) in currency.byMethod.entries)
                  _methodLine(texts, key, value),
            ].join('\n'),
    ),
    trailing: Text(
      [
        for (final currency in month.currencies)
          currency.total.format(consoleLocale),
      ].join('\n'),
    ),
  );

  /// "Cash: RWF 150,000".
  String _methodLine(AppLocalizations texts, String method, Money total) {
    final name = paymentMethodLabel(texts, PaymentMethod.fromValue(method));
    return '$name: ${total.format(consoleLocale)}';
  }
}
