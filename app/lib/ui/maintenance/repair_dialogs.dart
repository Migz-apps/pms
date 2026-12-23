import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/star_rating.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';

// The server keeps notes up to 1000 characters, rating comments up to 500.
const _maxNote = 1000;
const _maxComment = 500;

/// Asks for the note [action] takes: required to say why (not fixed, cancel)
/// or for a note itself, optional for the work done. Null when cancelled.
Future<String?> askRepairNote(BuildContext context, RepairAction action) {
  final texts = AppLocalizations.of(context);
  final title = switch (action) {
    RepairAction.cancelled => texts.repairCancelTitle,
    RepairAction.notFixed => texts.repairNotFixedTitle,
    RepairAction.done => texts.repairDoneTitle,
    _ => repairActionLabel(texts, action),
  };
  final label = switch (action) {
    RepairAction.note => texts.note,
    RepairAction.done => texts.repairDoneNote,
    _ => texts.repairWhy,
  };
  return askNote(
    context,
    title: title,
    label: label,
    confirmLabel: repairActionLabel(texts, action),
    required: action.needsNote,
  );
}

/// Asks for a note to go with an action, such as the reason for cancelling
/// something; [required] when it cannot be left empty. Null when cancelled.
Future<String?> askNote(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
  required bool required,
}) => showDialog<String>(
  context: context,
  builder: (_) => _NoteDialog(
    title: title,
    label: label,
    confirmLabel: confirmLabel,
    required: required,
  ),
);

class _NoteDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.label,
    required this.confirmLabel,
    required this.required,
  });

  final String title;
  final String label;
  final String confirmLabel;
  final bool required;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      scrollable: true,
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _note,
          autofocus: true,
          minLines: 2,
          maxLines: null,
          maxLength: _maxNote,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: widget.label,
            errorMaxLines: 3,
          ),
          validator: (value) => widget.required && (value ?? '').trim().isEmpty
              ? texts.repairWhyNeeded
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              Navigator.of(context).pop(_note.text.trim());
            }
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// The tenant's answer that the repair is fixed: an optional rating and
/// comment. Null when cancelled.
Future<({int? rating, String comment})?> askRepairConfirmation(
  BuildContext context,
) => showDialog<({int? rating, String comment})>(
  context: context,
  builder: (_) => const _ConfirmDialog(),
);

class _ConfirmDialog extends StatefulWidget {
  const new();

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  final _comment = TextEditingController();
  int? _rating;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.repairConfirmTitle),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(texts.repairRateLabel),
          const SizedBox(height: Spacing.sm),
          StarRating(
            value: _rating,
            onChanged: (rating) => setState(() => _rating = rating),
          ),
          const SizedBox(height: Spacing.md),
          TextField(
            controller: _comment,
            maxLength: _maxComment,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: texts.repairCommentOptional),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context)
                  .pop((rating: _rating, comment: _comment.text.trim())),
          child: Text(texts.repairActionConfirm),
        ),
      ],
    );
  }
}
