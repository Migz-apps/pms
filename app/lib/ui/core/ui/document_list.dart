import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// One file in a [DocumentList], such as a signed lease.
class DocumentEntry {
  const new({required this.title, required this.detail, required this.isPdf});

  final String title;

  /// Such as "3 pages · 1.2 MB".
  final String detail;
  final bool isPdf;
}

/// Files attached to a record, each opened by a tap, with an add button when
/// [onAdd] is given. With no files, [emptyLabel] says so.
class DocumentList extends StatelessWidget {
  const new({
    required this.documents,
    required this.emptyLabel,
    required this.onOpen,
    this.addLabel = '',
    this.onAdd,
    this.busy = false,
    super.key,
  });

  final List<DocumentEntry> documents;
  final String emptyLabel;
  final ValueChanged<int> onOpen;
  final String addLabel;
  final VoidCallback? onAdd;

  /// A file is being sent: the add button shows progress instead.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (documents.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
            child: Text(
              emptyLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final (index, document) in documents.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              document.isPdf
                  ? Icons.picture_as_pdf_outlined
                  : Icons.image_outlined,
              color: theme.colorScheme.primary,
            ),
            title: Text(document.title),
            subtitle: Text(document.detail),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpen(index),
          ),
        if (onAdd != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: busy ? null : onAdd,
              icon: busy
                  ? const SizedBox.square(
                      dimension: Spacing.lg,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.attach_file),
              label: Text(addLabel),
            ),
          ),
      ],
    );
  }
}
