import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/models/import_fields.dart';
import 'package:pms/data/models/import_values.dart';
import 'package:pms/data/services/import_api.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/bulk_import/import_defaults_card.dart';
import 'package:pms/ui/bulk_import/import_done_page.dart';
import 'package:pms/ui/bulk_import/import_row_editor.dart';
import 'package:pms/ui/bulk_import/import_texts.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/review_row_tile.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

// The server refused the import as a whole: a row changed since the check.
const _notValid = 400;

/// Every row of the document, its state, and the import's one action at a
/// time: check the rows, then import them. Any change asks for a new check;
/// importing needs a check with nothing to fix and no value left to check.
class ImportReviewPage extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.rows,
    required this.photos,
    super.key,
  });

  final String organisationId;
  final List<ImportRowDraft> rows;
  final List<Uint8List> photos;

  @override
  ConsumerState<ImportReviewPage> createState() => _ImportReviewPageState();
}

class _ImportReviewPageState extends ConsumerState<ImportReviewPage> {
  late final List<ImportRowDraft> _rows = [...widget.rows];
  var _defaults = const ImportDefaults();
  ImportCheck? _check;

  /// Positions in [_rows] of the rows the last check was for, in its order.
  List<int> _checked = const [];

  /// Kept for the check it follows, so a retried import saves once.
  String? _saveKey;
  var _busy = false;

  String get _currency =>
      ref.read(currencyProvider(widget.organisationId)).value ??
      defaultCurrency;

  List<int> get _included => [
    for (final (index, row) in _rows.indexed)
      if (row.included) index,
  ];

  ({Json row, Map<ImportField, ImportProblem> problems}) _forServer(
    int index,
  ) => rowForServer(_rows[index], _defaults, currency: _currency);

  ({ImportRowState state, int count}) _stateOf(int index) => importRowState(
    _rows[index],
    _forServer(index).problems,
    _resultOf(index),
  );

  ImportRowResult? _resultOf(int index) {
    final position = _checked.indexOf(index);
    return _check == null || position < 0 ? null : _check!.rows[position];
  }

  bool get _canSave {
    final check = _check;
    return check != null &&
        check.valid &&
        _included.isNotEmpty &&
        _included.every(
          (index) =>
              _rows[index].unsure.isEmpty && _forServer(index).problems.isEmpty,
        );
  }

  void _changed(void Function() change) => setState(() {
    change();
    _check = null;
    _checked = const [];
    _saveKey = null;
  });

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on DioException catch (error) {
      if (!mounted) return;
      final texts = AppLocalizations.of(context);
      final message = error.response?.statusCode == _notValid
          ? texts.importNoLongerValid
          : error.response == null
          ? texts.serverUnreachable
          : apiErrorMessage(error, texts);
      if (error.response?.statusCode == _notValid) _changed(() {});
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkRows() => _run(() async {
    final included = _included;
    final check = await ref.read(importApiProvider).check(
      widget.organisationId,
      [for (final index in included) _forServer(index).row],
    );
    if (!mounted) return;
    setState(() {
      _check = check;
      _checked = included;
      _saveKey = OutboxRepository.temporaryId();
    });
  });

  Future<void> _save() => _run(() async {
    final counts = await ref.read(importApiProvider).save(
      widget.organisationId,
      [for (final index in _checked) _forServer(index).row],
      idempotencyKey: _saveKey!,
    );
    ref.read(syncSchedulerProvider).requestSoon();
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ImportDonePage(counts: counts)),
    );
  });

  Future<void> _open(int index) async {
    final row = _rows[index];
    final edited = await Navigator.of(context).push<ImportRowDraft>(
      MaterialPageRoute(
        builder: (_) => ImportRowEditor(
          organisationId: widget.organisationId,
          row: row,
          problems: _forServer(index).problems,
          result: _resultOf(index),
          photo: row.page == null ? null : widget.photos[row.page!],
        ),
      ),
    );
    if (edited != null && mounted) _changed(() => _rows[index] = edited);
  }

  String _detail(ImportRowDraft row, List<LocalBuilding> buildings) {
    final building = row.text(ImportField.buildingName).trim().isNotEmpty
        ? row.text(ImportField.buildingName).trim()
        : buildings
              .where((building) => building.id == _defaults.buildingId)
              .firstOrNull
              ?.name;
    return [
      ?building,
      row.text(ImportField.unitName).trim(),
      row.text(ImportField.rent).trim(),
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final buildings =
        ref.watch(buildingsProvider(widget.organisationId)).value ?? const [];
    ref.watch(currencyProvider(widget.organisationId));
    final count = _included.length;
    final check = _check;
    return ListTemplate(
      title: texts.importReviewTitle,
      itemCount: _rows.length,
      leading: [
        Text(texts.importReviewHelp),
        ImportDefaultsCard(
          defaults: _defaults,
          buildings: buildings,
          onChanged: (defaults) => _changed(() => _defaults = defaults),
        ),
        if (count == 0) Text(texts.importNoRowIncluded),
        // Said only when a row's badge says "to check": problems to fix come
        // first, and a doubt on their row shows once they are fixed.
        if (_included.any(
          (index) => _stateOf(index).state == ImportRowState.toCheck,
        ))
          Text(texts.importConfirmUnsure),
        if (check != null && _canSave) Text(texts.importAllReady(count)),
        if (_busy) const LinearProgressIndicator(),
      ],
      itemBuilder: (context, index) {
        final row = _rows[index];
        final badge = importRowBadge(texts, _stateOf(index));
        return ReviewRowTile(
          number: row.number,
          title: row.text(ImportField.fullName).trim().isEmpty
              ? texts.importRowTitle(row.number)
              : row.text(ImportField.fullName).trim(),
          detail: _detail(row, buildings),
          statusLabel: badge.label,
          tone: badge.tone,
          statusIcon: badge.icon,
          leftOut: !row.included,
          onTap: _busy ? null : () => unawaited(_open(index)),
        );
      },
      floatingActionButton: count == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: _busy
                  ? null
                  : () => unawaited(_canSave ? _save() : _checkRows()),
              icon: Icon(
                _canSave ? Icons.cloud_upload_outlined : Icons.fact_check,
              ),
              label: Text(
                _busy
                    ? (_canSave
                          ? texts.importSaving
                          : texts.importChecking(count))
                    : (_canSave ? texts.importSave(count) : texts.importCheck),
              ),
            ),
    );
  }
}
