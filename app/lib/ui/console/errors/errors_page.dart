import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_monitoring.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

/// Where errors come from (backend monitoring Source).
const errorSources = ['server', 'android', 'ios', 'web'];

String sourceLabel(AppLocalizations texts, String source) => switch (source) {
  'server' => texts.consoleSourceServer,
  'android' => texts.consoleSourceAndroid,
  'ios' => texts.consoleSourceIos,
  _ => texts.consoleSourceWeb,
};

/// Errors and crashes of the server and the apps, grouped by kind and place
/// in the code; open ones first, last seen first.
class ErrorsPage extends ConsumerStatefulWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  ConsumerState<ErrorsPage> createState() => _ErrorsPageState();
}

class _ErrorsPageState extends ConsumerState<ErrorsPage> {
  var _open = true;
  String? _source;
  late CursorPager<ErrorGroupSummary> _pager = startPager(_fetch());

  Future<CursorPage<ErrorGroupSummary>> Function(String? next) _fetch() {
    final api = ref.read(consoleRecordsApiProvider);
    final open = _open;
    final source = _source;
    return (next) => api.errors(open: open, source: source, next: next);
  }

  void _filter({bool? open, String? source, bool allSources = false}) {
    setState(() {
      _open = open ?? _open;
      _source = allSources ? null : source ?? _source;
      _pager = replacePager(_pager, _fetch());
    });
  }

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
        title: widget.title,
        pager: _pager,
        header: Wrap(
          spacing: Spacing.lg,
          runSpacing: Spacing.md,
          children: [
            ChoiceChipsField<bool>(
              label: texts.consoleErrorStatus,
              options: [
                ChipOption(value: true, label: texts.consoleErrorsOpen),
                ChipOption(value: false, label: texts.consoleErrorsResolved),
              ],
              selected: _open,
              onSelected: (open) => _filter(open: open),
            ),
            ChoiceChipsField<String?>(
              label: texts.consoleErrorSource,
              options: [
                ChipOption(value: null, label: texts.consoleAllSources),
                for (final source in errorSources)
                  ChipOption(value: source, label: sourceLabel(texts, source)),
              ],
              selected: _source,
              onSelected: (source) =>
                  _filter(source: source, allSources: source == null),
            ),
          ],
        ),
        empty: EmptyState(
          icon: Icons.check_circle_outline,
          title: _open ? texts.consoleNoOpenErrors : texts.consoleNoErrors,
        ),
        row: (error) => ListTile(
          title: Text(error.kind),
          subtitle: Text(
            [
              error.title,
              error.location,
              texts.consoleLastSeen(atText(context, error.lastSeenAt)),
            ].where((line) => line.isNotEmpty).join('\n'),
          ),
          isThreeLine: true,
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('× ${countText(error.occurrences)}'),
              if (error.open && error.cameBackAt != null)
                StatusBadge(
                  label: texts.consoleCameBack,
                  tone: StatusTone.warning,
                ),
            ],
          ),
          onTap: () => context.go('/${Destination.errors.segment}/${error.id}'),
        ),
      ),
    );
  }
}
