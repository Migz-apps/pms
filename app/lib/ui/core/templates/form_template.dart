import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/templates/page_frame.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// A form in one readable column. On phones the actions stay at the bottom of
/// the screen, always in reach; on wider screens they follow the last field.
class FormTemplate extends StatelessWidget {
  const new({
    required this.title,
    required this.fields,
    required this.primaryAction,
    this.secondaryAction,
    this.formKey,
    this.appBarActions = const [],
    super.key,
  });

  final String title;
  final List<Widget> fields;

  /// Usually a FilledButton, such as Save.
  final Widget primaryAction;

  /// Usually an OutlinedButton, such as Cancel.
  final Widget? secondaryAction;
  final GlobalKey<FormState>? formKey;

  /// Buttons in the top bar, such as Settings before signing in.
  final List<Widget> appBarActions;

  @override
  Widget build(BuildContext context) {
    final compact = windowSizeOf(context).isCompact;
    final actions = _Actions(
      primary: primaryAction,
      secondary: secondaryAction,
      fill: compact,
    );
    return Scaffold(
      appBar: PageAppBar(title: title, actions: appBarActions),
      body: SingleChildScrollView(
        child: PageFrame(
          maxWidth: maxFormWidth,
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < fields.length; i++) ...[
                  if (i > 0) const SizedBox(height: Spacing.lg),
                  fields[i],
                ],
                if (!compact) ...[const SizedBox(height: Spacing.xl), actions],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: compact
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: actions,
              ),
            )
          : null,
    );
  }
}

class _Actions extends StatelessWidget {
  const new({required this.primary, required this.fill, this.secondary});

  final Widget primary;
  final Widget? secondary;

  /// Buttons share the whole width (phones) instead of sitting at the end.
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final buttons = [?secondary, primary];
    if (!fill) {
      return Wrap(
        alignment: WrapAlignment.end,
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: buttons,
      );
    }
    return Row(
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: Spacing.sm),
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }
}
