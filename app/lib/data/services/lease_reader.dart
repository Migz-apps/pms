import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/services/photo_picker.dart';

/// The server's limits, checked on the phone first so nobody waits for an
/// upload that will be refused.
const int maxPdfBytes = 15 * 1024 * 1024;
const maxPdfPages = 30;
const maxLeasePhotos = 20;

/// A lease file the landlord chose: a PDF, or a photo of a paper page.
class PickedDocument {
  const new({required this.bytes, required this.filename, required this.isPdf});

  final Uint8List bytes;
  final String filename;
  final bool isPdf;
}

class PdfTooLarge implements Exception {
  const new();
}

/// Chooses a lease file with the phone's own pickers, which need no extra
/// permission.
abstract interface class LeaseDocumentPicker {
  /// Null when the person cancelled. Throws [PdfTooLarge] above the limit.
  Future<PickedDocument?> pickPdf();

  /// Empty when the person cancelled.
  Future<List<PickedDocument>> pickPhotos(PhotoSource source);
}

/// Reads the text of a lease on the phone, without a connection.
abstract interface class LeaseTextReader {
  Future<String> read(PickedDocument document);
}

/// Set by the phone app (main.dart): the web console has no camera, files or
/// text recognition, and must not load the code that uses them.
final Provider<LeaseDocumentPicker> leaseDocumentPickerProvider =
    Provider<LeaseDocumentPicker>(
      (ref) => throw UnsupportedError('Lease files are read in the phone app.'),
    );

final Provider<LeaseTextReader> leaseTextReaderProvider =
    Provider<LeaseTextReader>(
      (ref) => throw UnsupportedError('Lease files are read in the phone app.'),
    );
