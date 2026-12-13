import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/repositories/photo_repository.dart';
import 'package:pms/data/services/connection_check.dart';
import 'package:pms/data/services/photo_picker.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/properties/property_providers.dart';

/// Photos of a building or a unit. Always optional: nothing asks for them.
/// Adding and removing them needs a connection.
class PhotoSection extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.canEdit,
    this.buildingId,
    this.unitId,
    super.key,
  });

  final String organisationId;
  final bool canEdit;
  final String? buildingId;
  final String? unitId;

  @override
  ConsumerState<PhotoSection> createState() => _PhotoSectionState();
}

class _PhotoSectionState extends ConsumerState<PhotoSection> {
  var _sending = false;

  String get _owner => widget.buildingId != null
      ? 'building:${widget.buildingId}'
      : 'unit:${widget.unitId}';

  Future<void> _add() async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Checked first: offline, the camera would open for a photo that could
    // not be sent, and the photo would be lost.
    setState(() => _sending = true);
    final bool online;
    try {
      online = await ref.read(connectionCheckProvider).canReachServer();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
    if (!mounted) return;
    if (!online) {
      messenger.showSnackBar(
        SnackBar(content: Text(texts.photoNeedsConnection)),
      );
      return;
    }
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
    if (source == null || !mounted) return;
    final bytes = await ref.read(photoPickerProvider).pick(source);
    if (bytes == null || !mounted) return;
    await _whileSending(
      () => ref
          .read(photoRepositoryProvider)
          .add(
            widget.organisationId,
            bytes,
            buildingId: widget.buildingId,
            unitId: widget.unitId,
          ),
    );
  }

  Future<void> _open(LocalPropertyPhoto photo) async {
    final delete = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _PhotoViewer(photo: photo, canDelete: widget.canEdit),
      ),
    );
    if (delete == true && mounted) {
      await _whileSending(
        () => ref.read(photoRepositoryProvider).delete(photo),
      );
    }
  }

  Future<void> _whileSending(Future<void> Function() action) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await action();
    } on DioException catch (error) {
      final message = error.response == null
          ? texts.photoNeedsConnection
          : apiErrorMessage(error, texts);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final photos = ref.watch(photosProvider(_owner)).value ?? const [];
    if (photos.isEmpty && !widget.canEdit) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.canEdit) ...[
          Text(texts.photosOptional),
          const SizedBox(height: Spacing.md),
        ],
        PhotoGrid(
          photos: photoTiles(ref, texts, photos),
          addLabel: texts.addPhoto,
          unavailableLabel: texts.photoUnavailable,
          busy: _sending,
          onAdd: widget.canEdit ? () => unawaited(_add()) : null,
          onOpen: (index) => unawaited(_open(photos[index])),
        ),
      ],
    );
  }
}

/// One photo, full size. Pops true when the person chose to delete it.
class _PhotoViewer extends ConsumerWidget {
  const new({required this.photo, required this.canDelete});

  final LocalPropertyPhoto photo;
  final bool canDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final tile = photoTiles(ref, texts, [photo], thumbnail: false).single;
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
