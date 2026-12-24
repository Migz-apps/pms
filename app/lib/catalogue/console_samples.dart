import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/code_block.dart';
import 'package:pms/ui/core/ui/monthly_bars.dart';

/// The components added for the platform console: a figure month by month,
/// and text kept as it is (an error's stack trace).
class ConsoleSamples extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: ConsoleSampleContent(),
  );
}

/// Shared with the screenshot test, so both show the same states.
class ConsoleSampleContent extends StatelessWidget {
  const new({super.key});

  static const List<MonthBar> _signUps = [
    (label: 'Feb', value: null),
    (label: 'Mar', value: 0),
    (label: 'Apr', value: 3),
    (label: 'May', value: 8),
    (label: 'Jun', value: 5),
    (label: 'Jul', value: 14),
    (label: 'Aug', value: 21),
    (label: 'Sep', value: 18),
    (label: 'Oct', value: 33),
    (label: 'Nov', value: 41),
    (label: 'Dec', value: 57),
    (label: 'Jan', value: 64),
  ];

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MonthlyBars(bars: _signUps),
      SizedBox(height: Spacing.lg),
      CodeBlock(
        'RangeError (index): Invalid value: Not in inclusive range 0..2: 3\n'
        '#0  List.[] (dart:core-patch/growable_array.dart:264:36)\n'
        '#1  HomePage.build (package:pms/ui/dashboard/home_page.dart:42:7)',
      ),
    ],
  );
}
