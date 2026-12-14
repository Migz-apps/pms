import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/repositories/lease_document_repository.dart';
import 'package:pms/data/services/connection_check.dart';
import 'package:pms/data/services/lease_reader.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/document_list.dart';
import 'package:pms/ui/tenants/document_viewer.dart';
import 'package:pms/ui/tenants/lease_reading.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The signed lease, as a PDF or photos of its pages. Always optional.
/// Adding and removing documents needs a connection; their list is kept on
/// the phone.
class LeaseDocumentsSection extends ConsumerStatefulWidget {
  const new({required this.lease, required this.canEdit, super.key});

  final LocalLease lease;
  final bool canEdit;

  @override
  ConsumerState<LeaseDocumentsSection> createState() =>
      _LeaseDocumentsSectionState();
}

class _LeaseDocumentsSectionState extends ConsumerState<LeaseDocumentsSection> {
  var _sending = false;

  Future<void> _add() async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Checked first, so nobody photographs pages that could not be sent.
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
        SnackBar(content: Text(texts.documentNeedsConnection)),
      );
      return;
    }
    final source = await chooseLeaseFileSource(context);
    if (source == null || !mounted) return;
    setState(() => _sending = true);
    try {
      final files = await pickLeaseFiles(
        ref.read(leaseDocumentPickerProvider),
        source,
      );
      for (final file in files) {
        await ref
            .read(leaseDocumentRepositoryProvider)
            .add(widget.lease, file.bytes, filename: file.filename);
      }
    } on PdfTooLarge {
      messenger.showSnackBar(SnackBar(content: Text(texts.documentTooLarge)));
    } on DioException catch (error) {
      final message = error.response == null
          ? texts.documentNeedsConnection
          : apiErrorMessage(error, texts);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _open(LocalLeaseDocument document, String title) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final delete = await openDocument(
      context,
      title: title,
      isPdf: document.kind == 'pdf',
      load: () => ref
          .read(tenancyApiProvider)
          .documentFile(
            TenancyApi.documentUrl(document.id),
            organisationId: document.organisationId,
          ),
      canDelete: widget.canEdit,
    );
    if (!delete || !mounted) return;
    setState(() => _sending = true);
    try {
      await ref.read(leaseDocumentRepositoryProvider).delete(document);
    } on DioException catch (error) {
      final message = error.response == null
          ? texts.documentNeedsConnection
          : apiErrorMessage(error, texts);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final documents =
        ref.watch(leaseDocumentsProvider(widget.lease.id)).value ?? const [];
    String title(int index) => documents[index].kind == 'pdf'
        ? texts.documentPdf
        : texts.documentPhoto(index + 1);
    return DocumentList(
      documents: [
        for (final (index, document) in documents.indexed)
          DocumentEntry(
            title: title(index),
            detail: documentDetail(texts, document.pages, document.sizeBytes),
            isPdf: document.kind == 'pdf',
          ),
      ],
      emptyLabel: texts.noDocument,
      onOpen: (index) => unawaited(_open(documents[index], title(index))),
      addLabel: texts.addDocument,
      onAdd: widget.canEdit ? () => unawaited(_add()) : null,
      busy: _sending,
    );
  }
}
