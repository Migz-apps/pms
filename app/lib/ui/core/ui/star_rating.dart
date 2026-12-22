import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// Stars a rating is given in.
const maxStars = 5;
const _shownSize = 18.0;

/// A rating out of [maxStars]: shown, or chosen when [onChanged] is given.
/// Choosing the same star again clears it, so a rating can stay optional.
class StarRating extends StatelessWidget {
  const new({required this.value, this.onChanged, super.key});

  final int? value;
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final color = Theme.of(context).colorScheme.secondary;
    final choose = onChanged;
    IconData star(int number) =>
        number <= (value ?? 0) ? Icons.star : Icons.star_border;
    if (choose == null) {
      return Semantics(
        label: texts.repairStars(value ?? 0),
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var number = 1; number <= maxStars; number++)
                Icon(star(number), size: _shownSize, color: color),
            ],
          ),
        ),
      );
    }
    return Wrap(
      children: [
        for (var number = 1; number <= maxStars; number++)
          IconButton(
            icon: Icon(star(number), color: color),
            tooltip: texts.repairStars(number),
            isSelected: number == value,
            constraints: const BoxConstraints(
              minWidth: minTouchTarget,
              minHeight: minTouchTarget,
            ),
            onPressed: () => choose(number == value ? null : number),
          ),
      ],
    );
  }
}
