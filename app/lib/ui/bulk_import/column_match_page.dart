import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/models/import_fields.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/services/import_reader.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/bulk_import/import_review_page.dart';
import 'package:pms/ui/bulk_import/import_texts.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/section_card.dart';

/// The fields chosen for headings before, by heading, so the next document
/// laid out the same way is matched at once.
const _rememberedColumnsKey = 'import_columns';
const _samplesShown = 3;

/// Says what each column of the document holds. Headings suggest it; the
/// landlord confirms or changes it.
class ColumnMatchPage extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.table,
    required this.photos,
    super.key,
  });

  final String organisationId;
  final ImportTable table;

  /// The register's photos, empty for a spreadsheet.
  final List<Uint8List> photos;

  @override
  ConsumerState<ColumnMatchPage> createState() => _ColumnMatchPageState();
}

class _ColumnMatchPageState extends ConsumerState<ColumnMatchPage> {
  late final List<String> _firstRow = [
    for (final cell in widget.table.rows.first) cell.text,
  ];
  late bool _headings = looksLikeHeadings(_firstRow);
  late List<ImportField?> _columns = _headings
      ? guessColumns(_firstRow)
      : List.filled(widget.table.columnCount, null);
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_applyRemembered());
  }

  Future<void> _applyRemembered() async {
    final stored = await ref
        .read(settingsStoreProvider)
        .read(_rememberedColumnsKey);
    if (stored == null || !_headings || !mounted) return;
    final remembered = (jsonDecode(stored) as Map<String, dynamic>)
        .cast<String, String>();
    setState(() {
      _columns = _eachOnce([
        for (final (index, heading) in _firstRow.indexed)
          if (remembered.containsKey(normalised(heading)))
            ImportField.fromServerKey(remembered[normalised(heading)])
          else
            _columns[index],
      ]);
    });
  }

  /// A field read from two columns keeps the first.
  static List<ImportField?> _eachOnce(List<ImportField?> columns) {
    final seen = <ImportField>{};
    return [
      for (final field in columns)
        if (field != null && seen.add(field)) field else null,
    ];
  }

  Future<void> _remember() async {
    if (!_headings) return;
    final store = ref.read(settingsStoreProvider);
    final stored = await store.read(_rememberedColumnsKey);
    final remembered = stored == null
        ? <String, dynamic>{}
        : jsonDecode(stored) as Map<String, dynamic>;
    for (final (index, heading) in _firstRow.indexed) {
      final field = _columns[index];
      if (heading.trim().isNotEmpty && field != null) {
        remembered[normalised(heading)] = field.serverKey;
      }
    }
    await store.write(_rememberedColumnsKey, jsonEncode(remembered));
  }

  void _choose(int column, ImportField? field) => setState(() {
    // A field comes from one column: choosing it here frees the other one.
    _columns = [
      for (final (index, current) in _columns.indexed)
        if (index == column) field else if (current == field) null else current,
    ];
    _error = null;
  });

  Future<void> _continue(AppLocalizations texts) async {
    final needed = [ImportField.fullName, ImportField.unitName];
    if (!needed.every(_columns.contains)) {
      setState(() => _error = texts.importColumnsNeeded);
      return;
    }
    final rows = draftRows(
      widget.table,
      _columns,
      firstRowIsHeadings: _headings,
    );
    if (rows.length > maxImportRows) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(texts.importTooManyRows(rows.length, maxImportRows)),
        ),
      );
      return;
    }
    await _remember();
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ImportReviewPage(
          organisationId: widget.organisationId,
          rows: rows,
          photos: widget.photos,
        ),
      ),
    );
  }

  String _samples(int column) {
    final values = [
      for (final row in widget.table.rows.skip(_headings ? 1 : 0))
        if (row[column].text.trim().isNotEmpty) row[column].text.trim(),
    ];
    return values.take(_samplesShown).join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FormTemplate(
      title: texts.importColumnsTitle,
      fields: [
        Text(texts.importColumnsHelp),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(texts.importFirstRowHeadings),
          value: _headings,
          onChanged: (value) => setState(() => _headings = value),
        ),
        if (_error != null)
          Text(
            _error!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        for (var column = 0; column < widget.table.columnCount; column++)
          SectionCard(
            title: [
              texts.importColumn(column + 1),
              if (_headings && _firstRow[column].trim().isNotEmpty)
                _firstRow[column].trim(),
            ].join(' · '),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_samples(column).isNotEmpty)
                  Text(texts.importColumnSample(_samples(column))),
                DropdownButtonFormField<ImportField?>(
                  initialValue: _columns[column],
                  key: ValueKey(('column', column, _columns[column])),
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: texts.importColumnHolds,
                  ),
                  items: [
                    DropdownMenuItem(child: Text(texts.importColumnLeaveOut)),
                    for (final field in importFieldOrder)
                      DropdownMenuItem(
                        value: field,
                        child: Text(importFieldLabel(texts, field)),
                      ),
                  ],
                  onChanged: (field) => _choose(column, field),
                ),
              ],
            ),
          ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: () => unawaited(_continue(texts)),
        child: Text(texts.continueButton),
      ),
    );
  }
}
