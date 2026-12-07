import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/empty_state.dart';

/// Shown while a page's data is loading.
class LoadingState extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Shown when a page's data could not be loaded, with a Retry button.
class ErrorState extends StatelessWidget {
  const new({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return EmptyState(
      icon: Icons.cloud_off,
      title: message,
      action: onRetry == null
          ? null
          : FilledButton(onPressed: onRetry, child: Text(texts.retry)),
    );
  }
}
