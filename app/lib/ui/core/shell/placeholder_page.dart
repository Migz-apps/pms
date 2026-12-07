import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/ui/empty_state.dart';

/// Stands in for a page until its roadmap step builds it.
class PlaceholderPage extends StatelessWidget {
  const new({required this.title, this.icon = Icons.construction, super.key});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageAppBar(title: title),
      body: EmptyState(icon: icon, title: texts.comingSoon),
    );
  }
}
