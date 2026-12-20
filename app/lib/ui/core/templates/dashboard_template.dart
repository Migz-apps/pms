import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/templates/page_frame.dart';
import 'package:pms/ui/core/templates/refreshable.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Key figures ([cards], usually StatCards) in a grid that gains columns as
/// the screen widens, from one on phones to four on large screens, then
/// wider [sections] below.
class DashboardTemplate extends StatelessWidget {
  const new({
    required this.title,
    required this.cards,
    this.sections = const [],
    this.actions = const [],
    this.onRefresh,
    super.key,
  });

  final String title;
  final List<Widget> cards;
  final List<Widget> sections;
  final List<Widget> actions;

  /// Pull down to reload (pages showing online data); none when null.
  final RefreshCallback? onRefresh;

  static int columnsFor(WindowSize size) => switch (size) {
    WindowSize.compact => 1,
    WindowSize.medium => 2,
    WindowSize.expanded => 3,
    WindowSize.large => 4,
  };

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
                final columns = columnsFor(windowSizeFor(constraints.maxWidth));
                // Rounded down so rounding never pushes the last card of a row
                // onto the next one.
                final cardWidth =
                    ((constraints.maxWidth - Spacing.lg * (columns - 1)) /
                            columns)
                        .floorToDouble();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: Spacing.lg,
                      runSpacing: Spacing.lg,
                      children: [
                        for (final card in cards)
                          SizedBox(width: cardWidth, child: card),
                      ],
                    ),
                    for (final section in sections) ...[
                      const SizedBox(height: Spacing.xl),
                      section,
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
