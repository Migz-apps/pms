import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:pdfx/pdfx.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/page_states.dart';

/// Shows a lease document, fetched by [load] (it needs a connection). With
/// [canDelete], returns true when the person chose to delete it.
Future<bool> openDocument(
  BuildContext context, {
  required String title,
  required bool isPdf,
  required Future<Uint8List> Function() load,
  bool canDelete = false,
}) async {
  final delete = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => _DocumentViewer(
        title: title,
        isPdf: isPdf,
        load: load,
        canDelete: canDelete,
      ),
    ),
  );
  return delete ?? false;
}

class _DocumentViewer extends StatefulWidget {
  const new({
    required this.title,
    required this.isPdf,
    required this.load,
    required this.canDelete,
  });

  final String title;
  final bool isPdf;
  final Future<Uint8List> Function() load;
  final bool canDelete;

  @override
  State<_DocumentViewer> createState() => _DocumentViewerState();
}

class _DocumentViewerState extends State<_DocumentViewer> {
  late Future<Uint8List> _file = widget.load();
  PdfControllerPinch? _pdf;

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  Widget _show(Uint8List bytes) {
    if (!widget.isPdf) {
      return InteractiveViewer(child: Center(child: Image.memory(bytes)));
    }
    final pdf = _pdf ??= PdfControllerPinch(
      document: PdfDocument.openData(bytes),
    );
    return PdfViewPinch(controller: pdf);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageAppBar(
        title: widget.title,
        actions: [
          if (widget.canDelete)
            IconButton(
              tooltip: texts.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final navigator = Navigator.of(context);
                if (await showConfirmDialog(
                  context,
                  title: texts.deleteDocumentTitle,
                  message: texts.cannotBeUndone,
                  confirmLabel: texts.delete,
                  destructive: true,
                )) {
                  navigator.pop(true);
                }
              },
            ),
        ],
      ),
      body: FutureBuilder(
        future: _file,
        builder: (context, snapshot) => switch (snapshot) {
          AsyncSnapshot(:final data?) => _show(data),
          AsyncSnapshot(:final error?) => ErrorState(
            message: apiErrorMessage(error, texts),
            onRetry: () => setState(() => _file = widget.load()),
          ),
          _ => const LoadingState(),
        },
      ),
    );
  }
}
