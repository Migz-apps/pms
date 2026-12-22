import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/repositories/repair_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/history_list.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/repair_badges.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/maintenance/assign_dialog.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/maintenance/repair_costs.dart';
import 'package:pms/ui/maintenance/repair_dialogs.dart';
import 'package:pms/ui/maintenance/repair_form_screen.dart';
import 'package:pms/ui/maintenance/repair_history.dart';
import 'package:pms/ui/maintenance/repair_photos.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';
import 'package:pms/ui/properties/property_providers.dart';

/// A repair as members see it: where and what, who fixes it, what can be done
/// now, its photos, its costs (owners and managers) and its history. Opening
/// it marks its news read. [canManage] for owners and managers.
class RepairScreen extends ConsumerStatefulWidget {
  const new({required this.repairId, required this.canManage, super.key});

  final String repairId;
  final bool canManage;

  @override
  ConsumerState<RepairScreen> createState() => _RepairScreenState();
}

class _RepairScreenState extends ConsumerState<RepairScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _markRead());
  }

  void _markRead() => unawaited(
    ref
        .read(notificationRepositoryProvider)
        .markReadAbout('repair_requests', widget.repairId),
  );

  Future<void> _take(
    LocalRepair repair,
    RepairAction action,
    Set<RepairRole> roles,
  ) async {
    final repository = ref.read(repairRepositoryProvider);
    final by = (await ref.read(authProvider.future))!;
    if (action == RepairAction.assigned) {
      final members = await repository.members(repair.organisationId);
      if (!mounted) return;
      final assignee = await askRepairAssignee(context, members);
      if (assignee == null) return;
      await repository.act(
        repair,
        action,
        roles: roles,
        by: by,
        assigneeId: assignee.memberId,
        assigneeName: assignee.name,
        workerPhone: assignee.phone,
      );
      return;
    }
    var note = '';
    if (action != RepairAction.started) {
      if (!mounted) return;
      final typed = await askRepairNote(context, action);
      if (typed == null) return;
      note = typed;
    }
    await repository.act(repair, action, roles: roles, by: by, note: note);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    ref.listen(repairsWithNewsProvider, (_, news) {
      if (news.contains(widget.repairId)) _markRead();
    });
    final found = ref.watch(repairProvider(widget.repairId));
    final repair = found.value;
    if (repair == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navRepairs),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(icon: Icons.build_outlined, title: texts.repairGone),
      );
    }
    final organisationId = repair.organisationId;
    final place = repairPlace(
      texts,
      repair,
      ref.watch(buildingsProvider(organisationId)).value ?? const [],
      ref.watch(organisationUnitsProvider(organisationId)).value ?? const [],
    );
    final userId = ref.watch(authProvider).value?.id;
    final roles = repairRoles(
      repair,
      userId: userId,
      manages: widget.canManage,
    );
    final status = RepairStatus.fromValue(repair.status);
    final actions = [
      for (final action in repairActions(status, roles))
        if (action != RepairAction.changed) action,
    ];
    final updates = ref.watch(repairUpdatesProvider(repair.id)).value ?? [];
    final canEdit =
        nextRepairStatus(RepairAction.changed, status, roles) != null;
    return DetailTemplate(
      title: repairCategoryText(texts, repair.category),
      actions: [
        if (canEdit)
          IconButton(
            tooltip: texts.repairEditTitle,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => unawaited(
              openRepairForm(context, organisationId, repair: repair),
            ),
          ),
      ],
      header: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          RepairStatusBadge(status: status),
          UrgencyBadge(urgency: RepairUrgency.fromValue(repair.urgency)),
        ],
      ),
      sections: [
        SectionCard(
          title: texts.repairDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(label: texts.repairFieldWhere, value: place),
              FactRow(
                label: texts.repairAccess,
                value: repair.mayEnter ?? false
                    ? texts.repairFieldMayEnter
                    : texts.repairMayEnterNo,
              ),
              if (repair.visitTimes.isNotEmpty)
                FactRow(
                  label: texts.repairFieldVisitTimes,
                  value: repair.visitTimes,
                ),
              const SizedBox(height: Spacing.sm),
              Text(repair.description),
            ],
          ),
        ),
        SectionCard(
          title: texts.repairAssignedTo,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                repair.assigneeName.isEmpty
                    ? texts.repairNotAssigned
                    : repair.assigneeName,
              ),
              if (repair.workerPhone case final phone?)
                FactRow(label: texts.repairWorkerPhone, value: phone),
            ],
          ),
        ),
        if (actions.isNotEmpty)
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final (index, action) in actions.indexed)
                _actionButton(
                  repairActionLabel(texts, action),
                  primary: index == 0,
                  onPressed: () => unawaited(_take(repair, action, roles)),
                ),
            ],
          ),
        SectionCard(
          title: texts.photosTitle,
          child: RepairPhotoSection(
            repair: repair,
            canManage: widget.canManage,
            userId: userId,
            canAdd: {
              if (!status.finished && roles.isNotEmpty)
                RepairPhotoStage.reported,
              if (!status.finished &&
                  roles.intersection({
                    RepairRole.manager,
                    RepairRole.assignee,
                  }).isNotEmpty)
                RepairPhotoStage.done,
            },
          ),
        ),
        if (widget.canManage) RepairCostsSection(repair: repair),
        SectionCard(
          title: texts.repairHistory,
          child: HistoryList(
            entries: [
              repairHistoryEntry(
                texts,
                action: RepairAction.reported,
                byName: repair.reportedByName,
                when: momentText(context, repair.createdAt),
              ),
              for (final update in updates)
                if (update.kind != RepairAction.reported.value)
                  repairHistoryEntry(
                    texts,
                    action: RepairAction.fromValue(update.kind),
                    byName: update.byName,
                    when: momentText(context, update.createdAt),
                    assigneeName: update.assigneeName,
                    note: update.note,
                    rating: update.rating,
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionButton(
    String label, {
    required bool primary,
    required VoidCallback onPressed,
  }) => primary
      ? FilledButton(onPressed: onPressed, child: Text(label))
      : OutlinedButton(onPressed: onPressed, child: Text(label));
}
