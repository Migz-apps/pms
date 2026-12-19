import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/models/import_fields.dart';
import 'package:pms/data/models/import_values.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/bulk_import/import_texts.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/flagged_field.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// One row, every value editable, each with what is wrong or unsure about
/// it. Done keeps the changes; the values shown count as checked by the
/// landlord, so none of them is "unsure" any more.
class ImportRowEditor extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.row,
    required this.problems,
    required this.result,
    this.photo,
    super.key,
  });

  final String organisationId;
  final ImportRowDraft row;
  final Map<ImportField, ImportProblem> problems;

  /// The server's last check of the row, if it is still current.
  final ImportRowResult? result;

  /// The photo the row was read from.
  final Uint8List? photo;

  @override
  ConsumerState<ImportRowEditor> createState() => _ImportRowEditorState();
}

class _ImportRowEditorState extends ConsumerState<ImportRowEditor> {
  late final Map<ImportField, TextEditingController> _controllers = {
    for (final field in importFieldOrder)
      if (widget.row.values.containsKey(field) || _errorsOf(field).isNotEmpty)
        field: TextEditingController(text: widget.row.text(field)),
  };
  late bool _included = widget.row.included;
  late String? _tenantId = widget.row.tenantId;

  List<ImportError> _errorsOf(ImportField? field) => [
    for (final error in widget.result?.errors ?? const <ImportError>[])
      if (error.field == field) error,
  ];

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _done() {
    var row = widget.row.copyWith(
      included: _included,
      tenantId: _tenantId,
      unlink: _tenantId == null,
      unsure: const {},
    );
    for (final MapEntry(key: field, value: controller)
        in _controllers.entries) {
      row = row.withValue(field, controller.text);
    }
    Navigator.of(context).pop(row);
  }

  /// What to say under a field: a problem first, then the server's error,
  /// then a doubt about the reading.
  (String, StatusTone)? _note(AppLocalizations texts, ImportField field) {
    final problem = widget.problems[field];
    if (problem != null) {
      return (importProblemNote(texts, problem), StatusTone.error);
    }
    final errors = _errorsOf(field);
    if (errors.isNotEmpty) {
      return (errors.map((error) => error.message).join(' '), StatusTone.error);
    }
    if (widget.row.unsure.contains(field)) {
      return (texts.importUnsureNote, StatusTone.warning);
    }
    return null;
  }

  String? _tenantName(String? id) =>
      id == null ? null : ref.watch(tenantProvider(id)).value?.fullName;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final result = widget.result;
    final linkedName = _tenantName(_tenantId);
    final existing = result?.existingTenant;
    final existingName = _tenantName(existing);
    return FormTemplate(
      title: texts.importRowTitle(widget.row.number),
      fields: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.importLeaveOut),
          value: !_included,
          onChanged: (leaveOut) => setState(() => _included = !leaveOut),
        ),
        if (widget.photo != null)
          OutlinedButton.icon(
            icon: const Icon(Icons.image_outlined),
            label: Text(texts.importSeePhoto),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => _PhotoPage(photo: widget.photo!),
              ),
            ),
          ),
        for (final error in _errorsOf(null))
          Text(
            error.message,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (result?.sameAsRow != null)
          Text(texts.importSameTenantAs(result!.sameAsRow!)),
        if (_tenantId != null)
          FlaggedField(
            note: texts.importLinkedTo(linkedName ?? ''),
            tone: StatusTone.info,
            child: TextButton(
              onPressed: () => setState(() => _tenantId = null),
              child: Text(texts.importUnlinkTenant),
            ),
          )
        else if (existing != null)
          FlaggedField(
            note: texts.importTenantExists(existingName ?? ''),
            tone: StatusTone.error,
            child: TextButton(
              onPressed: () => setState(() => _tenantId = existing),
              child: Text(texts.importLinkTenant(existingName ?? '')),
            ),
          ),
        for (final MapEntry(key: field, value: controller)
            in _controllers.entries)
          () {
            final note = _note(texts, field);
            return FlaggedField(
              note: note?.$1,
              tone: note?.$2 ?? StatusTone.warning,
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: importFieldLabel(texts, field),
                ),
              ),
            );
          }(),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(onPressed: _done, child: Text(texts.done)),
    );
  }
}

/// The register photo, to zoom in on a value the phone read badly.
class _PhotoPage extends StatelessWidget {
  const new({required this.photo});

  final Uint8List photo;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: PageAppBar(title: AppLocalizations.of(context).importSeePhoto),
    body: InteractiveViewer(
      maxScale: _maxZoom,
      child: Center(child: Image.memory(photo)),
    ),
  );
}

const _maxZoom = 6.0;
