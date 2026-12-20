import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/templates/page_frame.dart';
import 'package:pms/ui/core/templates/refreshable.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// One record (a unit, a tenant, a payment): a [header] with its key facts,
/// then [sections] (usually cards). Sections sit in two columns on wide
/// screens and in one column on phones.
class DetailTemplate extends StatelessWidget {
  const new({
    required this.title,
    required this.sections,
    this.header,
    this.actions = const [],
    this.onRefresh,
    super.key,
  });

  final String title;
  final List<Widget> sections;
  final Widget? header;
  final List<Widget> actions;

  /// Pull down to reload (pages showing online data); none when null.
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageAppBar(title: title, actions: actions),
      body: refreshable(
        onRefresh,
        (physics) => SingleChildScrollView(
          physics: physics,
          child: PageFrame(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = windowSizeFor(constraints.maxWidth).isWide;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (header != null) ...[
                      header!,
                      const SizedBox(height: Spacing.xl),
                    ],
                    if (wide) _twoColumns() else ..._spaced(sections),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _twoColumns() {
    final left = [for (var i = 0; i < sections.length; i += 2) sections[i]];
    final right = [for (var i = 1; i < sections.length; i += 2) sections[i]];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Column(children: _spaced(left))),
        const SizedBox(width: Spacing.lg),
        Expanded(child: Column(children: _spaced(right))),
      ],
    );
  }

  static List<Widget> _spaced(List<Widget> widgets) => [
    for (var i = 0; i < widgets.length; i++) ...[
      if (i > 0) const SizedBox(height: Spacing.lg),
      widgets[i],
    ],
  ];
}
