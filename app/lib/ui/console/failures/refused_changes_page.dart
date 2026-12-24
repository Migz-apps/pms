import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_monitoring.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/code_block.dart';
import 'package:pms/ui/core/ui/empty_state.dart';

/// Offline changes the server refused (someone changed the same fields
/// later), kept 50 days. Owners open one to see what its author typed; each
/// opening is in the audit log.
class RefusedChangesPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<RefusedChangesPage> createState() => _RefusedChangesPageState();
}

class _RefusedChangesPageState extends ConsumerState<RefusedChangesPage> {
  late final CursorPager<RefusedChangeRow> _pager = startPager(
    (next) => ref.read(consoleRecordsApiProvider).refusedChanges(next: next),
  );

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _open(RefusedChangeRow row) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final values = await ref
          .read(consoleRecordsApiProvider)
          .refusedChange(row.id);
      if (!mounted) return;
      const json = JsonEncoder.withIndent('  ');
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('${row.entity} · ${row.fields.join(', ')}'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(texts.consoleTyped(row.author.fullName)),
                const SizedBox(height: Spacing.sm),
                CodeBlock(json.convert(values.typed)),
                const SizedBox(height: Spacing.lg),
                Text(texts.consoleServerHad),
                const SizedBox(height: Spacing.sm),
                CodeBlock(json.convert(values.server)),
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
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(consoleErrorMessage(error, texts))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final canOpen = ref.watch(
      consoleCanProvider(ConsolePermission.seeRefusedValues),
    );
    return ListenableBuilder(
      listenable: _pager,
      builder: (context, _) => pagedList(
        context,
        title: texts.consoleRefusedChanges,
        pager: _pager,
        empty: EmptyState(
          icon: Icons.sync_problem_outlined,
          title: texts.consoleNoRefusedChanges,
        ),
        row: (row) => ListTile(
          title: Text('${row.entity} · ${row.fields.join(', ')}'),
          subtitle: Text(
            '${row.author.fullName} · ${atText(context, row.createdAt)}',
          ),
          trailing: canOpen ? const Icon(Icons.chevron_right) : null,
          onTap: canOpen ? () => unawaited(_open(row)) : null,
        ),
      ),
    );
  }
}
