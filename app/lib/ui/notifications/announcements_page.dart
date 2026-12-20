import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/notification_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The announcements an organisation sent, newest first (online).
final FutureProviderFamily<List<Announcement>, String>
sentAnnouncementsProvider = FutureProvider.autoDispose
    .family<List<Announcement>, String>(
      (ref, organisationId) =>
          ref.read(notificationApiProvider).sent(organisationId),
    );

/// What was sent, to whom and when, with "New announcement".
class AnnouncementsPage extends ConsumerWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final sent = ref.watch(sentAnnouncementsProvider(organisationId));
    final items = sent.value ?? const <Announcement>[];
    return ListTemplate(
      title: texts.announceSentList,
      isLoading: sent.isLoading && !sent.hasValue,
      errorMessage: sent.hasError && !sent.hasValue
          ? apiErrorMessage(sent.error!, texts)
          : null,
      onRetry: () => ref.invalidate(sentAnnouncementsProvider(organisationId)),
      empty: EmptyState(
        icon: Icons.campaign_outlined,
        title: texts.announceNoneSent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(context.push('/inbox/announcements/new')),
        icon: const Icon(Icons.add),
        label: Text(texts.announceNew),
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final announcement = items[index];
        final where = announcement.buildingName.isEmpty
            ? texts.announceAllBuildings
            : announcement.buildingName;
        return ListTile(
          isThreeLine: true,
          leading: const Icon(Icons.campaign_outlined),
          title: Text(announcement.title),
          subtitle: Text(
            '${announcement.body}\n$where · '
            '${texts.announceSentTo(announcement.recipientCount)} · '
            '${dayText(announcement.sentAt.toLocal())}',
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}
