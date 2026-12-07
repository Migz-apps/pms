import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/health_status.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/health/health_view_model.dart';
import 'package:pms/ui/settings/settings_screen.dart';

const _spacing = 16.0;

class HealthScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final health = ref.watch(healthStatusProvider);
    final texts = AppLocalizations.of(context);
    void reload() => ref.invalidate(healthStatusProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(texts.systemStatusTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: texts.settingsTitle,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(_spacing * 1.5),
          child: health.when(
            skipLoadingOnRefresh: false,
            loading: () => const CircularProgressIndicator(),
            error: (_, _) => _ServerUnreachable(onRetry: reload),
            data: (status) => _StatusList(status: status, onRefresh: reload),
          ),
        ),
      ),
    );
  }
}

class _StatusList extends StatelessWidget {
  const new({required this.status, required this.onRefresh});

  final HealthStatus status;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StatusRow(label: texts.statusApi, ok: true),
        _StatusRow(label: texts.statusDatabase, ok: status.databaseOk),
        _StatusRow(label: texts.statusPostgis, ok: status.postgisOk),
        const SizedBox(height: _spacing),
        OutlinedButton(onPressed: onRefresh, child: Text(texts.refresh)),
      ],
    );
  }
}

class _StatusRow extends StatelessWidget {
  const new({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final texts = AppLocalizations.of(context);
    return ListTile(
      leading: Icon(
        ok ? Icons.check_circle : Icons.error,
        color: ok ? colors.primary : colors.error,
      ),
      title: Text(label),
      trailing: Text(ok ? texts.statusOk : texts.statusUnavailable),
    );
  }
}

class _ServerUnreachable extends StatelessWidget {
  const new({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off, size: _spacing * 3),
        const SizedBox(height: _spacing),
        Text(texts.serverUnreachable),
        const SizedBox(height: _spacing),
        FilledButton(onPressed: onRetry, child: Text(texts.retry)),
      ],
    );
  }
}
