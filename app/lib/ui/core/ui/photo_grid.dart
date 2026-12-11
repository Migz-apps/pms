import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

const _tileSize = 96.0;

/// One photo in a [PhotoGrid].
class PhotoTile {
  const new({required this.image, required this.semanticLabel});

  final ImageProvider image;
  final String semanticLabel;
}

/// Square photo thumbnails that wrap onto new lines, with an "add" tile when
/// [onAdd] is given. A photo that cannot be loaded (for example offline)
/// shows [unavailableLabel] instead.
class PhotoGrid extends StatelessWidget {
  const new({
    required this.photos,
    required this.addLabel,
    required this.unavailableLabel,
    this.onAdd,
    this.onOpen,
    this.busy = false,
    super.key,
  });

  final List<PhotoTile> photos;
  final String addLabel;
  final String unavailableLabel;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onOpen;

  /// A photo is being sent: the add tile shows progress instead.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        for (var i = 0; i < photos.length; i++)
          _tile(
            context,
            label: photos[i].semanticLabel,
            onTap: onOpen == null ? null : () => onOpen!(i),
            child: Image(
              image: photos[i].image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Tooltip(
                message: unavailableLabel,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        if (onAdd != null)
          _tile(
            context,
            label: addLabel,
            onTap: busy ? null : onAdd,
            child: busy
                ? const Center(child: CircularProgressIndicator())
                : Icon(Icons.add_a_photo_outlined, color: colors.primary),
          ),
      ],
    );
  }

  Widget _tile(
    BuildContext context, {
    required String label,
    required Widget child,
    VoidCallback? onTap,
  }) => Semantics(
    button: onTap != null,
    label: label,
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(Radii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox.square(dimension: _tileSize, child: child),
      ),
    ),
  );
}
