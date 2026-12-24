import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/repositories/version_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shown instead of everything else while the server refuses this version of
/// the app. What was changed offline stays on the phone and is sent once the
/// app is updated.
class UpdateAppScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<UpdateAppScreen> createState() => _UpdateAppScreenState();
}

class _UpdateAppScreenState extends ConsumerState<UpdateAppScreen> {
  var _checking = false;

  Future<void> _checkAgain() async {
    setState(() => _checking = true);
    try {
      await ref.read(versionReporterProvider).reportIfNeeded(force: true);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: EmptyState(
          icon: Icons.system_update,
          title: texts.updateAppTitle,
          message: texts.updateAppMessage,
          action: Wrap(
            alignment: WrapAlignment.center,
            spacing: Spacing.md,
            runSpacing: Spacing.sm,
            children: [
              FilledButton(
                onPressed: () => unawaited(
                  launchUrl(
                    Uri.parse(storeUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                child: Text(texts.updateAppOpenStore),
              ),
              TextButton(
                onPressed: _checking ? null : () => unawaited(_checkAgain()),
                child: Text(texts.updateAppCheckAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
