import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/services/connection_check.dart';
import 'package:pms/data/services/import_reader.dart';
import 'package:pms/data/services/lease_reader.dart';
import 'package:pms/data/services/photo_picker.dart';
import 'package:pms/data/services/xlsx_reader.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/bulk_import/column_match_page.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/choice_card.dart';

enum _Source { file, camera, gallery }

/// Bulk onboarding: tenants the landlord already has, read from a
/// spreadsheet or from photos of a register, reviewed, then saved by the
/// server in one go. Online only: checking and saving happen on the server.
class ImportStartPage extends ConsumerStatefulWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  ConsumerState<ImportStartPage> createState() => _ImportStartPageState();
}

class _ImportStartPageState extends ConsumerState<ImportStartPage> {
  var _reading = false;

  Future<void> _start(_Source source) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void tell(String message) =>
        messenger.showSnackBar(SnackBar(content: Text(message)));
    setState(() => _reading = true);
    try {
      // Checked first, so nobody photographs a register that cannot be sent.
      if (!await ref.read(connectionCheckProvider).canReachServer()) {
        tell(texts.importNeedsConnection);
        return;
      }
      final (table, photos) = await _read(source);
      if (table == null || !mounted) return;
      if (table.isEmpty) {
        tell(texts.importNothingFound);
        return;
      }
      // One more row than the limit may be the headings.
      if (table.rows.length > maxImportRows + 1) {
        tell(texts.importTooManyRows(table.rows.length, maxImportRows));
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ColumnMatchPage(
            organisationId: widget.organisationId,
            table: table,
            photos: photos,
          ),
        ),
      );
    } on SpreadsheetNotSupported {
      tell(texts.importFileNotSupported);
    } on SpreadsheetUnreadable {
      tell(texts.importFileNotSupported);
    } on SpreadsheetTooLarge {
      tell(texts.importFileTooLarge);
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  /// The table read, and the photos it came from; no table when cancelled.
  Future<(ImportTable?, List<Uint8List>)> _read(_Source source) async {
    if (source == _Source.file) {
      final file = await ref.read(spreadsheetPickerProvider).pick();
      return (file == null ? null : readSpreadsheet(file), <Uint8List>[]);
    }
    final picked = await ref
        .read(leaseDocumentPickerProvider)
        .pickPhotos(
          source == _Source.camera ? PhotoSource.camera : PhotoSource.gallery,
        );
    if (picked.isEmpty) return (null, <Uint8List>[]);
    final photos = [for (final photo in picked) photo.bytes];
    final table = await readRegister(
      ref.read(registerPhotoReaderProvider),
      photos,
    );
    return (table, photos);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget choice(_Source source, IconData icon, String title, String text) =>
        ChoiceCard(
          icon: icon,
          title: title,
          text: text,
          onTap: () {
            if (!_reading) unawaited(_start(source));
          },
        );
    return DetailTemplate(
      title: texts.importTenants,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            texts.importIntro(maxImportRows),
            style: theme.textTheme.bodyLarge,
          ),
          if (_reading) ...[
            const SizedBox(height: Spacing.lg),
            const LinearProgressIndicator(),
            const SizedBox(height: Spacing.sm),
            Text(texts.importReading),
          ],
        ],
      ),
      sections: [
        choice(
          _Source.file,
          Icons.table_chart_outlined,
          texts.importFromFile,
          texts.importFromFileText,
        ),
        choice(
          _Source.camera,
          Icons.photo_camera_outlined,
          texts.importFromCamera,
          texts.importPhotosText,
        ),
        choice(
          _Source.gallery,
          Icons.photo_library_outlined,
          texts.importFromGallery,
          texts.importPhotosText,
        ),
      ],
    );
  }
}
