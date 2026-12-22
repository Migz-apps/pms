import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/repair_tile.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';
import 'package:pms/ui/tenant_portal/my_repair_form_screen.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The tenant portal's Repairs: problems in their home, newest first, with
/// the ones that have news marked. Reporting one needs a connection, like the
/// rest of the tenant side.
class MyRepairsPage extends ConsumerWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(myRepairsProvider(organisationId));
    final news = ref.watch(repairsWithNewsProvider);
    final repairs = found.value ?? const [];
    void show(String id) =>
        unawaited(context.push('/${Destination.repairs.segment}/$id'));
    return ListTemplate(
      title: texts.navRepairs,
      itemCount: repairs.length,
      isLoading: found.isLoading && !found.hasValue,
      errorMessage: found.hasError && !found.hasValue
          ? apiErrorMessage(found.error!, texts)
          : null,
      onRetry: () => ref.invalidate(myRepairsProvider(organisationId)),
      onRefresh: () => reloadMyRepairs(ref, organisationId),
      empty: EmptyState(
        icon: Icons.build_outlined,
        title: texts.repairsEmptyTitle,
        message: texts.myRepairsEmptyText,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final id = await openMyRepairForm(context, organisationId);
          if (id == null) return;
          ref.invalidate(myRepairsProvider(organisationId));
          show(id);
        },
        icon: const Icon(Icons.add),
        label: Text(texts.repairReport),
      ),
      itemBuilder: (context, index) {
        final repair = repairs[index];
        return RepairTile(
          title: repairCategoryLabel(texts, repair.category),
          detail: [repair.place, dayText(repair.createdAt)].join(' · '),
          status: repair.status,
          urgency: repair.urgency,
          unread: news.contains(repair.id),
          onTap: () => show(repair.id),
        );
      },
    );
  }
}
