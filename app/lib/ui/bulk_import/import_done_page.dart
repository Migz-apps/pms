import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/ui/empty_state.dart';

/// What the import made. The records reach the phone through sync, which
/// the import asked for.
class ImportDonePage extends StatelessWidget {
  const new({required this.counts, super.key});

  /// Records made, by kind (backend/imports COUNTED).
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    int count(String kind) => counts[kind] ?? 0;
    return Scaffold(
      appBar: PageAppBar(title: texts.importDoneTitle),
      body: EmptyState(
        icon: Icons.check_circle_outline,
        title: texts.importDoneTitle,
        message: texts.importDoneText(
          count('tenants'),
          count('leases'),
          count('units'),
          count('buildings'),
        ),
        action: FilledButton(
          onPressed: () => context.go('/${Destination.tenants.segment}'),
          child: Text(texts.done),
        ),
      ),
    );
  }
}
