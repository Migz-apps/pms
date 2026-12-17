import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// One choice of a [ChoiceChipsField].
class ChipOption<T> {
  const new({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A short list of choices shown at once, such as how a payment was made
/// (cash, bank, mobile money). The chips wrap onto more lines when the text
/// is large; [errorText] shows under them, as under a text field.
class ChoiceChipsField<T> extends StatelessWidget {
  const new({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.errorText,
    super.key,
  });

  final String label;
  final List<ChipOption<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: label,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelLarge),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final option in options)
                ChoiceChip(
                  avatar: option.icon == null ? null : Icon(option.icon),
                  label: Text(option.label),
                  selected: option.value == selected,
                  onSelected: (_) => onSelected(option.value),
                ),
            ],
          ),
          if (errorText != null) ...[
            const SizedBox(height: Spacing.xs),
            Text(
              errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
