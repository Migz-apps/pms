import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/lease_term_finder.dart';
import 'package:pms/data/services/lease_reader.dart';
import 'package:pms/data/services/photo_picker.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Where a lease file comes from.
enum LeaseFileSource { pdf, camera, gallery }

/// Asks for a PDF, a photo taken now, or photos from the gallery.
Future<LeaseFileSource?> chooseLeaseFileSource(BuildContext context) {
  final texts = AppLocalizations.of(context);
  Widget option(LeaseFileSource source, IconData icon, String label) =>
      ListTile(
        leading: Icon(icon),
        title: Text(label),
        onTap: () => Navigator.of(context).pop(source),
      );
  return showModalBottomSheet<LeaseFileSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(
            LeaseFileSource.pdf,
            Icons.picture_as_pdf_outlined,
            texts.choosePdf,
          ),
          option(
            LeaseFileSource.camera,
            Icons.photo_camera_outlined,
            texts.takePhoto,
          ),
          option(
            LeaseFileSource.gallery,
            Icons.photo_library_outlined,
            texts.choosePhotos,
          ),
        ],
      ),
    ),
  );
}

/// The files chosen from [source]; empty when the person cancelled.
Future<List<PickedDocument>> pickLeaseFiles(
  LeaseDocumentPicker picker,
  LeaseFileSource source,
) async => switch (source) {
  LeaseFileSource.pdf => [?await picker.pickPdf()],
  LeaseFileSource.camera => await picker.pickPhotos(PhotoSource.camera),
  LeaseFileSource.gallery => await picker.pickPhotos(PhotoSource.gallery),
};

enum _Term { rent, deposit, start, end, dueDay, notice }

/// "Read from a document": the phone reads a PDF or photos of a paper lease,
/// without a connection, and suggests the terms it finds. The landlord ticks
/// the ones that are right; nothing is filled in without that.
class LeaseReadingButton extends ConsumerStatefulWidget {
  const new({required this.currency, required this.onFound, super.key});

  /// Amounts found are taken to be in this currency.
  final String currency;
  final ValueChanged<LeaseSuggestions> onFound;

  @override
  ConsumerState<LeaseReadingButton> createState() => _LeaseReadingButtonState();
}

class _LeaseReadingButtonState extends ConsumerState<LeaseReadingButton> {
  var _reading = false;

  Future<void> _read() async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final source = await chooseLeaseFileSource(context);
    if (source == null || !mounted) return;
    final picker = ref.read(leaseDocumentPickerProvider);
    final reader = ref.read(leaseTextReaderProvider);
    setState(() => _reading = true);
    final LeaseSuggestions found;
    try {
      final documents = await pickLeaseFiles(picker, source);
      if (documents.isEmpty) return;
      final pages = [
        for (final document in documents) await reader.read(document),
      ];
      found = findLeaseTerms(pages.join('\n'), currency: widget.currency);
    } on PdfTooLarge {
      messenger.showSnackBar(SnackBar(content: Text(texts.documentTooLarge)));
      return;
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.leaseReadFailed)));
      return;
    } finally {
      if (mounted) setState(() => _reading = false);
    }
    if (!mounted) return;
    if (found.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(texts.nothingFoundInLease)),
      );
      return;
    }
    final chosen = await _confirm(found);
    if (chosen != null) widget.onFound(chosen);
  }

  Map<_Term, String> _values(LeaseSuggestions found) {
    final texts = AppLocalizations.of(context);
    return {
      if (found.rent case final rent?) _Term.rent: moneyText(context, rent),
      if (found.deposit case final deposit?)
        _Term.deposit: moneyText(context, deposit),
      if (found.startDate case final start?) _Term.start: dayText(start),
      if (found.endDate case final end?) _Term.end: dayText(end),
      if (found.dueDay case final day?) _Term.dueDay: texts.dueDayValue(day),
      if (found.noticeDays case final days?)
        _Term.notice: texts.noticeDaysValue(days),
    };
  }

  String _label(AppLocalizations texts, _Term term) => switch (term) {
    _Term.rent => texts.leaseRent,
    _Term.deposit => texts.leaseDeposit,
    _Term.start => texts.leaseStart,
    _Term.end => texts.leaseEnd,
    _Term.dueDay => texts.leaseDueDay,
    _Term.notice => texts.leaseNotice,
  };

  Future<LeaseSuggestions?> _confirm(LeaseSuggestions found) async {
    final values = _values(found);
    final ticked = {for (final term in values.keys) term: true};
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final texts = AppLocalizations.of(context);
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(texts.foundInLeaseTitle),
            scrollable: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(texts.foundInLeaseText),
                const SizedBox(height: Spacing.sm),
                for (final MapEntry(key: term, :value) in values.entries)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: ticked[term],
                    title: Text(_label(texts, term)),
                    subtitle: Text(value),
                    onChanged: (on) => setState(() => ticked[term] = on!),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(texts.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(texts.useTheseValues),
              ),
            ],
          ),
        );
      },
    );
    if (confirmed != true) return null;
    bool keep(_Term term) => ticked[term] ?? false;
    return LeaseSuggestions(
      rent: keep(_Term.rent) ? found.rent : null,
      deposit: keep(_Term.deposit) ? found.deposit : null,
      startDate: keep(_Term.start) ? found.startDate : null,
      endDate: keep(_Term.end) ? found.endDate : null,
      dueDay: keep(_Term.dueDay) ? found.dueDay : null,
      noticeDays: keep(_Term.notice) ? found.noticeDays : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _reading ? null : () => unawaited(_read()),
          icon: _reading
              ? const SizedBox.square(
                  dimension: Spacing.lg,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.document_scanner_outlined),
          label: Text(_reading ? texts.readingLease : texts.readFromDocument),
        ),
        const SizedBox(height: Spacing.xs),
        Text(
          texts.readFromDocumentHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
