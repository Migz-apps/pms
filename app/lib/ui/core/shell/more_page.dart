import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';

/// The landlord portal's "More" page: the pages that do not fit in the
/// bottom bar.
class MorePage extends StatelessWidget {
  const new({required this.destinations, required this.onOpen, super.key});

  final List<Destination> destinations;
  final ValueChanged<Destination> onOpen;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageAppBar(title: texts.navMore),
      body: ListView(
        children: [
          for (final destination in destinations)
            ListTile(
              leading: Icon(destination.icon),
              title: Text(destination.label(texts)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => onOpen(destination),
            ),
        ],
      ),
    );
  }
}
