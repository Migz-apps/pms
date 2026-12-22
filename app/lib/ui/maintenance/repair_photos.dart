import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/repair_repository.dart';
import 'package:pms/data/services/connection_check.dart';
import 'package:pms/data/services/photo_picker.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';

/// A photo taken or chosen for a repair, once the server can be reached:
/// offline, the camera would open for a photo that could not be sent. Null
/// when offline (the person is told) or when they changed their mind.
Future<List<int>?> pickRepairPhoto(BuildContext context, WidgetRef ref) async {
  final texts = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  if (!await ref.read(connectionCheckProvider).canReachServer()) {
    messenger.showSnackBar(SnackBar(content: Text(texts.photoNeedsConnection)));
    return null;
  }
  if (!context.mounted) return null;
  final source = await showModalBottomSheet<PhotoSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(texts.takePhoto),
            onTap: () => Navigator.of(context).pop(PhotoSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(texts.choosePhoto),
            onTap: () => Navigator.of(context).pop(PhotoSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;
  return await ref.read(photoPickerProvider).pick(source);
}

/// Runs a photo upload or removal, telling the person when it failed.
Future<void> sendingPhoto(
  BuildContext context,
  Future<void> Function() action,
) async {
  final texts = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
  } on DioException catch (error) {
    final message = error.response == null
        ? texts.photoNeedsConnection
        : apiErrorMessage(error, texts);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// One photo, full size. Pops true when the person chose to remove it.
class RepairPhotoViewer extends StatelessWidget {
  const new({required this.tile, required this.canDelete, super.key});

  final PhotoTile tile;
  final bool canDelete;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (canDelete)
            IconButton(
              tooltip: texts.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final navigator = Navigator.of(context);
                final confirmed = await showConfirmDialog(
                  context,
                  title: texts.deletePhotoTitle,
                  message: texts.cannotBeUndone,
                  confirmLabel: texts.delete,
                  destructive: true,
                );
                if (confirmed) navigator.pop(true);
              },
            ),
        ],
      ),
      body: InteractiveViewer(
        child: Center(
          child: Image(
            image: tile.image,
            semanticLabel: tile.semanticLabel,
            errorBuilder: (context, error, stack) =>
                Text(texts.photoUnavailable),
          ),
        ),
      ),
    );
  }
}

/// A member's view of a repair's photos: of the problem, and of the work
/// done. [canAdd] per stage; whoever added a photo, and owners and managers,
/// remove it.
class RepairPhotoSection extends ConsumerStatefulWidget {
  const new({
    required this.repair,
    required this.canAdd,
    required this.canManage,
    required this.userId,
    super.key,
  });

  final LocalRepair repair;
  final Set<RepairPhotoStage> canAdd;
  final bool canManage;
  final String? userId;

  @override
  ConsumerState<RepairPhotoSection> createState() => _RepairPhotoSectionState();
}

class _RepairPhotoSectionState extends ConsumerState<RepairPhotoSection> {
  RepairPhotoStage? _sending;

  Future<void> _add(RepairPhotoStage stage) async {
    final bytes = await pickRepairPhoto(context, ref);
    if (bytes == null || !mounted) return;
    setState(() => _sending = stage);
    await sendingPhoto(
      context,
      () => ref
          .read(repairRepositoryProvider)
          .addPhoto(widget.repair, stage, bytes),
    );
    if (mounted) setState(() => _sending = null);
  }

  Future<void> _open(LocalRepairPhoto photo) async {
    final texts = AppLocalizations.of(context);
    final canDelete =
        !RepairStatus.fromValue(widget.repair.status).finished &&
        (widget.canManage || photo.uploadedById == widget.userId);
    final delete = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RepairPhotoViewer(
          tile: repairPhotoTiles(ref, texts, [photo], thumbnail: false).single,
          canDelete: canDelete,
        ),
      ),
    );
    if (delete == true && mounted) {
      await sendingPhoto(
        context,
        () => ref.read(repairRepositoryProvider).deletePhoto(photo),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final photos =
        ref.watch(repairPhotosProvider(widget.repair.id)).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final stage in RepairPhotoStage.values)
          if (photos.any((photo) => photo.stage == stage.value) ||
              widget.canAdd.contains(stage)) ...[
            Text(
              stage == RepairPhotoStage.reported
                  ? texts.repairPhotosProblem
                  : texts.repairPhotosWork,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: Spacing.sm),
            _grid(texts, [
              for (final photo in photos)
                if (photo.stage == stage.value) photo,
            ], stage),
            const SizedBox(height: Spacing.md),
          ],
      ],
    );
  }

  Widget _grid(
    AppLocalizations texts,
    List<LocalRepairPhoto> photos,
    RepairPhotoStage stage,
  ) {
    final canAdd =
        widget.canAdd.contains(stage) &&
        photos.length < maxRepairPhotosPerStage;
    return PhotoGrid(
      photos: repairPhotoTiles(ref, texts, photos),
      addLabel: texts.addPhoto,
      unavailableLabel: texts.photoUnavailable,
      busy: _sending == stage,
      onAdd: canAdd ? () => unawaited(_add(stage)) : null,
      onOpen: (index) => unawaited(_open(photos[index])),
    );
  }
}
