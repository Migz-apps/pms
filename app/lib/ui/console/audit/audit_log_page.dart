import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_admin.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/code_block.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';

final FutureProvider<List<String>> consoleAuditActionsProvider =
    FutureProvider.autoDispose<List<String>>(
      (ref) => ref.read(consoleApiProvider).auditActions(),
    );

/// Every sensitive action, newest first: who did what, in which
/// organisation, to which record, with the changes and any amount. Kept for
/// ever; nobody can change it.
class AuditLogPage extends ConsumerStatefulWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  ConsumerState<AuditLogPage> createState() => _AuditLogPageState();
}

class _AuditLogPageState extends ConsumerState<AuditLogPage> {
  String? _action;
  DateTime? _from;
  DateTime? _to;
  late CursorPager<AuditEventRow> _pager = startPager(_fetch());

  Future<CursorPage<AuditEventRow>> Function(String? next) _fetch() {
    final api = ref.read(consoleApiProvider);
    final filters = {
      'action': ?_action,
      if (_from case final from?) 'on_or_after': dateText(from),
      if (_to case final to?) 'on_or_before': dateText(to),
    };
    return (next) => api.auditEvents(filters, next: next);
  }

  void _filter(VoidCallback change) => setState(() {
    change();
    _pager = replacePager(_pager, _fetch());
  });

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _open(AuditEventRow event) {
    final texts = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(event.action),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(
                label: texts.consoleWhen,
                value: atText(context, event.occurredAt),
              ),
              FactRow(
                label: texts.consoleWho,
                value: event.actor?.fullName ?? texts.consoleThePlatform,
              ),
              if (event.organisation case final organisation?)
                FactRow(
                  label: texts.consoleOrganisation,
                  value: organisation.name,
                ),
              FactRow(label: texts.consoleRecord, value: event.target),
              if (event.amount case final amount?)
                FactRow(
                  label: texts.consoleAmount,
                  value: [
                    amount.format(consoleLocale),
                    event.paymentStatus,
                  ].where((part) => part.isNotEmpty).join(' · '),
                ),
              if (event.requestId.isNotEmpty)
                FactRow(
                  label: texts.consoleRequestIdLabel,
                  value: event.requestId,
                ),
              if (event.ipAddress case final address?)
                FactRow(label: texts.consoleAddressIp, value: address),
              if (event.changes.isNotEmpty) ...[
                const SizedBox(height: Spacing.md),
                CodeBlock(event.changesText),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final actions = ref.watch(consoleAuditActionsProvider).value ?? const [];
    return ListenableBuilder(
      listenable: _pager,
      builder: (context, _) => pagedList(
        context,
        title: widget.title,
        pager: _pager,
        header: Wrap(
          spacing: Spacing.lg,
          runSpacing: Spacing.md,
          children: [
            SizedBox(
              width: maxFormWidth / 2,
              child: DropdownButtonFormField<String?>(
                initialValue: _action,
                isExpanded: true,
                decoration: InputDecoration(labelText: texts.consoleAction),
                items: [
                  DropdownMenuItem(child: Text(texts.consoleAllActions)),
                  for (final action in actions)
                    DropdownMenuItem(value: action, child: Text(action)),
                ],
                onChanged: (action) => _filter(() => _action = action),
              ),
            ),
            for (final (label, initial, set) in [
              (texts.consoleOnOrAfter, _from, (DateTime? day) => _from = day),
              (texts.consoleOnOrBefore, _to, (DateTime? day) => _to = day),
            ])
              SizedBox(
                width: maxFormWidth / 3,
                child: DateField(
                  label: label,
                  initialDate: initial,
                  onChanged: (day) => _filter(() => set(day)),
                ),
              ),
          ],
        ),
        empty: EmptyState(
          icon: Icons.history,
          title: texts.consoleNothingLogged,
        ),
        row: (event) => ListTile(
          title: Text(event.action),
          subtitle: Text(
            [
              event.actor?.fullName ?? texts.consoleThePlatform,
              ?event.organisation?.name,
              atText(context, event.occurredAt),
            ].join(' · '),
          ),
          onTap: () => unawaited(_open(event)),
        ),
      ),
    );
  }
}
