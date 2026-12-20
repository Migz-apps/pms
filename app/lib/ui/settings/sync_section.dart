import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/data/sync/sync_service.dart';
import 'package:pms/l10n/date_input_format.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

/// When the phone last exchanged data with the server; null if never.
final FutureProvider<DateTime?> lastSyncedAtProvider =
    FutureProvider.autoDispose<DateTime?>((ref) async {
      final saved = await ref.watch(settingsStoreProvider).read(lastSyncedKey);
      return saved == null ? null : DateTime.parse(saved).toLocal();
    });

String _shownTime(DateTime moment) {
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${DateInputFormat.rwanda.format(moment)} '
      '${twoDigits(moment.hour)}:${twoDigits(moment.minute)}';
}

class SyncSection extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SyncSection> createState() => _SyncSectionState();
}

class _SyncSectionState extends ConsumerState<SyncSection> {
  var _syncing = false;

  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    final synced = await ref.read(syncServiceProvider).syncNow();
    if (!mounted) return;
    setState(() => _syncing = false);
    ref.invalidate(lastSyncedAtProvider);
    if (!synced) {
      final texts = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texts.syncFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final lastSynced = ref.watch(lastSyncedAtProvider).value;
    // The button sits under the text: at large text sizes it would not fit
    // beside it.
    return ListTile(
      title: Text(texts.syncTitle),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            lastSynced == null
                ? texts.syncNever
                : texts.syncLastSynced(_shownTime(lastSynced)),
          ),
          TextButton(
            onPressed: _syncing ? null : _syncNow,
            child: Text(texts.syncNow),
          ),
        ],
      ),
    );
  }
}
