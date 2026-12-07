import 'package:material_ui/material_ui.dart';

/// The amber action next to a main (FilledButton) action, for example
/// "Send reminder" beside "Record payment". Always dark text on amber.
class SecondaryButton extends StatelessWidget {
  const new({required this.onPressed, required this.child, super.key});

  final VoidCallback? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: colors.secondary,
        foregroundColor: colors.onSecondary,
      ),
      child: child,
    );
  }
}
