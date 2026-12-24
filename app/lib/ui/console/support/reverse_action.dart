import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_support.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/maintenance/repair_dialogs.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Undoes a money record after the owner's 7 days (owners of the platform
/// team only), for its whole amount, dated today, with the reason; the
/// server audits it and tells the people involved. [onDone] reloads.
Future<void> reverseRecord(
  BuildContext context,
  WidgetRef ref, {
  required ReversibleRecord record,
  required String id,
  required VoidCallback onDone,
}) async {
  final texts = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final reason = await askNote(
    context,
    title: texts.consoleReverseTitle,
    label: texts.consoleReverseReason,
    confirmLabel: texts.consoleReverse,
    required: true,
  );
  if (reason == null) return;
  try {
    await ref.read(consoleRecordsApiProvider).reverse(record, id, reason);
    onDone();
  } on Object catch (error) {
    messenger.showSnackBar(
      SnackBar(content: Text(consoleErrorMessage(error, texts))),
    );
  }
}

/// The Reverse button of a record that is not reversed, for owners only;
/// otherwise nothing.
Widget? reverseButton(
  BuildContext context,
  WidgetRef ref, {
  required ReversibleRecord record,
  required String id,
  required ReversalInfo? reversal,
  required VoidCallback onDone,
}) {
  if (reversal != null) return null;
  if (!ref.watch(consoleCanProvider(ConsolePermission.reverseMoney))) {
    return null;
  }
  return TextButton(
    onPressed: () =>
        reverseRecord(context, ref, record: record, id: id, onDone: onDone),
    child: Text(AppLocalizations.of(context).consoleReverse),
  );
}

/// "Reversed on 05/01/2027: Recorded on the wrong lease".
String reversalText(AppLocalizations texts, ReversalInfo reversal) =>
    texts.consoleReversedOn(dayLabel(reversal.reversedOn), reversal.reason);

/// "Aline Uwase · Kacyiru Flats · A1, since 05/01/2027".
String leaseText(AppLocalizations texts, LeaseSummary lease) =>
    '${lease.tenant} · ${lease.place}, '
    '${texts.consoleSince(dayText(lease.startDate))}';
