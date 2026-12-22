import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/models/tenant_repair.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/services/maintenance_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/history_list.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/core/ui/repair_badges.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/maintenance/repair_dialogs.dart';
import 'package:pms/ui/maintenance/repair_history.dart';
import 'package:pms/ui/maintenance/repair_photos.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';

/// A repair of the tenant's own: what and where, who fixes it, and what they
/// can do now (confirm it is fixed with a rating, say it is not, cancel before
/// work starts, add a note or photos). Online only. Opening it marks its news
/// read.
class MyRepairScreen extends ConsumerStatefulWidget {
  const new({required this.repairId, super.key});

  final String repairId;

  @override
  ConsumerState<MyRepairScreen> createState() => _MyRepairScreenState();
}

class _MyRepairScreenState extends ConsumerState<MyRepairScreen> {
  var _busy = false;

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

  /// Runs a change on the server, then shows the repair as it now stands.
  Future<void> _send(
    TenantRepair repair,
    Future<void> Function(MaintenanceApi api) change,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await change(ref.read(maintenanceApiProvider));
    } on Exception catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    } finally {
      ref
        ..invalidate(myRepairProvider(widget.repairId))
        ..invalidate(myRepairsProvider(repair.organisationId));
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _take(TenantRepair repair, RepairAction action) async {
    var note = '';
    int? rating;
    if (action == RepairAction.confirmed) {
      final answer = await askRepairConfirmation(context);
      if (answer == null) return;
      (note, rating) = (answer.comment, answer.rating);
    } else {
      final typed = await askRepairNote(context, action);
      if (typed == null) return;
      note = typed;
    }
    final key = OutboxRepository.temporaryId();
    await _send(
      repair,
      (api) => api.act(
        repair.id,
        action,
        idempotencyKey: key,
        note: note,
        rating: rating,
      ),
    );
  }

  Future<void> _addPhoto(TenantRepair repair) async {
    final bytes = await pickRepairPhoto(context, ref);
    if (bytes == null || !mounted) return;
    final key = OutboxRepository.temporaryId();
    await _send(
      repair,
      (api) => api.uploadMyPhoto(repair.id, bytes: bytes, idempotencyKey: key),
    );
  }

  Future<void> _openPhoto(TenantRepair repair, TenantRepairPhoto photo) async {
    final texts = AppLocalizations.of(context);
    final delete = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RepairPhotoViewer(
          tile: myRepairPhotoTiles(ref, texts, [
            photo,
          ], thumbnail: false).single,
          canDelete: photo.mine && !repair.status.finished,
        ),
      ),
    );
    if (delete == true && mounted) {
      await _send(repair, (api) => api.deleteMyPhoto(photo.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    ref.listen(repairsWithNewsProvider, (_, news) {
      if (news.contains(widget.repairId)) _markRead();
    });
    final found = ref.watch(myRepairProvider(widget.repairId));
    final repair = found.value;
    if (repair == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navRepairs),
        body: found.hasError
            ? ErrorState(
                message: apiErrorMessage(found.error!, texts),
                onRetry: () =>
                    ref.invalidate(myRepairProvider(widget.repairId)),
              )
            : const LoadingState(),
      );
    }
    final actions = repair.actions;
    return DetailTemplate(
      title: repairCategoryLabel(texts, repair.category),
      onRefresh: () => ref.refresh(myRepairProvider(widget.repairId).future),
      header: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          RepairStatusBadge(status: repair.status),
          UrgencyBadge(urgency: repair.urgency),
        ],
      ),
      sections: [
        if (repair.status == RepairStatus.done)
          Text(texts.repairTenantDoneHint),
        if (actions.isNotEmpty)
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final (index, action) in actions.indexed)
                if (index == 0)
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => unawaited(_take(repair, action)),
                    child: Text(repairActionLabel(texts, action)),
                  )
                else
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () => unawaited(_take(repair, action)),
                    child: Text(repairActionLabel(texts, action)),
                  ),
            ],
          ),
        SectionCard(
          title: texts.repairDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FactRow(label: texts.repairFieldWhere, value: repair.place),
              FactRow(
                label: texts.repairAssignedTo,
                value: repair.assigneeName.isEmpty
                    ? texts.repairNotAssigned
                    : repair.assigneeName,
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
        SectionCard(title: texts.photosTitle, child: _photos(texts, repair)),
        SectionCard(
          title: texts.repairHistory,
          child: HistoryList(
            entries: [
              for (final update in repair.updates)
                repairHistoryEntry(
                  texts,
                  action: update.action,
                  byName: update.mine ? texts.repairYou : update.byName,
                  when: momentText(
                    context,
                    update.createdAt.millisecondsSinceEpoch,
                  ),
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

  Widget _photos(AppLocalizations texts, TenantRepair repair) {
    final problem = [
      for (final photo in repair.photos)
        if (photo.stage == RepairPhotoStage.reported.value) photo,
    ];
    final work = [
      for (final photo in repair.photos)
        if (photo.stage == RepairPhotoStage.done.value) photo,
    ];
    final canAdd =
        !repair.status.finished && problem.length < maxRepairPhotosPerStage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          texts.repairPhotosProblem,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: Spacing.sm),
        PhotoGrid(
          photos: myRepairPhotoTiles(ref, texts, problem),
          addLabel: texts.addPhoto,
          unavailableLabel: texts.photoUnavailable,
          busy: _busy,
          onAdd: canAdd ? () => unawaited(_addPhoto(repair)) : null,
          onOpen: (index) => unawaited(_openPhoto(repair, problem[index])),
        ),
        if (work.isNotEmpty) ...[
          const SizedBox(height: Spacing.md),
          Text(
            texts.repairPhotosWork,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: Spacing.sm),
          PhotoGrid(
            photos: myRepairPhotoTiles(ref, texts, work),
            addLabel: texts.addPhoto,
            unavailableLabel: texts.photoUnavailable,
            onOpen: (index) => unawaited(_openPhoto(repair, work[index])),
          ),
        ],
      ],
    );
  }
}
