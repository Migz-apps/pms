import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_monitoring.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/errors/errors_page.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/code_block.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';

final FutureProviderFamily<ErrorDetail, String> consoleErrorProvider =
    FutureProvider.autoDispose.family<ErrorDetail, String>(
      (ref, id) => ref.read(consoleRecordsApiProvider).error(id),
    );

/// One error: where and how often it happened, its latest occurrences with
/// their stack traces, and marking it resolved (or open again).
class ErrorPage extends ConsumerWidget {
  const new({required this.errorId, super.key});

  final String errorId;

  Future<void> _setResolved(
    BuildContext context,
    WidgetRef ref, {
    required bool resolved,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final texts = AppLocalizations.of(context);
    try {
      await ref
          .read(consoleRecordsApiProvider)
          .setResolved(errorId, resolved: resolved);
      ref.invalidate(consoleErrorProvider(errorId));
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(consoleErrorMessage(error, texts))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final detail = ref.watch(consoleErrorProvider(errorId));
    final canResolve = ref.watch(
      consoleCanProvider(ConsolePermission.resolveErrors),
    );
    return DetailTemplate(
      title: detail.value?.group.kind ?? texts.navErrors,
      onRefresh: () => ref.refresh(consoleErrorProvider(errorId).future),
      sections: asyncSections(
        context,
        detail,
        onRetry: () => ref.invalidate(consoleErrorProvider(errorId)),
        data: (value) => [
          _facts(context, texts, value.group, canResolve, ref),
          SectionCard(
            title: texts.consoleLatestOccurrences,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final occurrence in value.occurrences)
                  _occurrence(context, texts, occurrence),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _facts(
    BuildContext context,
    AppLocalizations texts,
    ErrorGroupSummary group,
    bool canResolve,
    WidgetRef ref,
  ) => SectionCard(
    title: group.title.isEmpty ? group.kind : group.title,
    action: canResolve
        ? FilledButton.tonal(
            onPressed: () =>
                unawaited(_setResolved(context, ref, resolved: group.open)),
            child: Text(
              group.open ? texts.consoleMarkResolved : texts.consoleReopen,
            ),
          )
        : null,
    child: Column(
      children: [
        FactRow(
          label: texts.consoleErrorSource,
          value: sourceLabel(texts, group.source),
        ),
        FactRow(label: texts.consoleWhere, value: group.location),
        FactRow(
          label: texts.consoleOccurrences,
          value: countText(group.occurrences),
        ),
        FactRow(
          label: texts.consoleFirstSeen,
          value: atText(context, group.firstSeenAt),
        ),
        FactRow(
          label: texts.consoleLastSeenLabel,
          value: atText(context, group.lastSeenAt),
        ),
        if (group.resolvedAt case final resolvedAt?)
          FactRow(
            label: texts.consoleResolved,
            value: [atText(context, resolvedAt), ?group.resolvedBy].join(' · '),
          ),
        if (group.cameBackAt case final cameBack?)
          FactRow(
            label: texts.consoleCameBack,
            value: atText(context, cameBack),
          ),
      ],
    ),
  );

  Widget _occurrence(
    BuildContext context,
    AppLocalizations texts,
    ErrorOccurrence occurrence,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: Spacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          [
            atText(context, occurrence.occurredAt),
            occurrence.endpoint,
            occurrence.appVersion,
            if (occurrence.requestId.isNotEmpty)
              texts.consoleRequestId(occurrence.requestId),
          ].where((part) => part.isNotEmpty).join(' · '),
        ),
        const SizedBox(height: Spacing.sm),
        CodeBlock(
          [
            occurrence.message,
            occurrence.stack,
          ].where((part) => part.isNotEmpty).join('\n\n'),
        ),
      ],
    ),
  );
}
