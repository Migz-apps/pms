import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/account.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/l10n/date_input_format.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/section_header.dart';

/// The account's signed-in devices, fetched when the profile opens.
final FutureProvider<List<Device>> devicesProvider =
    FutureProvider.autoDispose<List<Device>>(
      (ref) => ref.read(accountApiProvider).devices(),
    );

/// Devices signed in to the account; any other one can be signed out here,
/// for example a lost phone.
class DevicesSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final devices = ref.watch(devicesProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(texts.devicesTitle),
        for (final device in devices)
          ListTile(
            leading: const Icon(Icons.smartphone),
            title: Text(device.current ? texts.thisDevice : device.name),
            subtitle: device.lastActiveAt == null
                ? null
                : Text(
                    texts.lastActive(
                      DateInputFormat.rwanda.format(
                        device.lastActiveAt!.toLocal(),
                      ),
                    ),
                  ),
            trailing: device.current
                ? null
                : TextButton(
                    onPressed: () async {
                      await ref
                          .read(accountApiProvider)
                          .signOutDevice(device.id);
                      ref.invalidate(devicesProvider);
                    },
                    child: Text(texts.signOut),
                  ),
          ),
      ],
    );
  }
}
