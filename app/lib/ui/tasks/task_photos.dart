import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/data/repositories/task_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/maintenance/repair_photos.dart';
import 'package:pms/ui/tasks/task_providers.dart';

/// Photos of the work on a task. [canAdd] while it is open, for whoever it is
/// given to and owners and managers; whoever added a photo, and owners and
/// managers, remove it while it is open. Adding or removing needs a
/// connection.
class TaskPhotoSection extends ConsumerStatefulWidget {
  const new({
    required this.task,
    required this.canAdd,
    required this.canManage,
    required this.userId,
    super.key,
  });

  final LocalTask task;
  final bool canAdd;
  final bool canManage;
  final String? userId;

  @override
  ConsumerState<TaskPhotoSection> createState() => _TaskPhotoSectionState();
}

class _TaskPhotoSectionState extends ConsumerState<TaskPhotoSection> {
  var _sending = false;

  Future<void> _add() async {
    final bytes = await pickRepairPhoto(context, ref);
    if (bytes == null || !mounted) return;
    setState(() => _sending = true);
    await sendingPhoto(
      context,
      () => ref.read(taskRepositoryProvider).addPhoto(widget.task, bytes),
    );
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _open(LocalTaskPhoto photo) async {
    final texts = AppLocalizations.of(context);
    final canDelete =
        widget.task.status == TaskStatus.open.value &&
        (widget.canManage || photo.uploadedById == widget.userId);
    final delete = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RepairPhotoViewer(
          tile: taskPhotoTiles(ref, texts, [photo], thumbnail: false).single,
          canDelete: canDelete,
        ),
      ),
    );
    if (delete == true && mounted) {
      await sendingPhoto(
        context,
        () => ref.read(taskRepositoryProvider).deletePhoto(photo),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final photos =
        ref.watch(taskPhotosProvider(widget.task.id)).value ?? const [];
    return PhotoGrid(
      photos: taskPhotoTiles(ref, texts, photos),
      addLabel: texts.addPhoto,
      unavailableLabel: texts.photoUnavailable,
      busy: _sending,
      onAdd: widget.canAdd && photos.length < maxTaskPhotos
          ? () => unawaited(_add())
          : null,
      onOpen: (index) => unawaited(_open(photos[index])),
    );
  }
}
