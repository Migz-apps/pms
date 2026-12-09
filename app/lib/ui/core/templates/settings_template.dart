import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Settings: groups of choices (usually a SectionHeader followed by list
/// tiles) in one readable column.
class SettingsTemplate extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.actions = const [],
    super.key,
  });

  final String title;
  final List<Widget> children;

  /// Buttons in the top bar.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageAppBar(title: title, actions: actions),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: Spacing.lg),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxFormWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
