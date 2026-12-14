import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdfx/pdfx.dart';
import 'package:pms/data/services/photo_picker.dart';

/// The server's limits, checked on the phone first so nobody waits for an
/// upload that will be refused.
const int maxPdfBytes = 15 * 1024 * 1024;
const maxPdfPages = 30;
const maxLeasePhotos = 20;
// Photos of paper are kept sharper than property photos: text must stay
// readable, on the phone and for the server.
const _photoLongestSide = 2400.0;
const _photoQuality = 88;
// PDF pages are drawn at twice their size: small print reads better.
const _pdfScale = 2.0;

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

class DeviceLeaseDocumentPicker implements LeaseDocumentPicker {
  const new();

  @override
  Future<PickedDocument?> pickPdf() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'PDF',
          extensions: ['pdf'],
          mimeTypes: ['application/pdf'],
        ),
      ],
    );
    if (file == null) return null;
    if (await file.length() > maxPdfBytes) throw const PdfTooLarge();
    return PickedDocument(
      bytes: await file.readAsBytes(),
      filename: 'lease.pdf',
      isPdf: true,
    );
  }

  @override
  Future<List<PickedDocument>> pickPhotos(PhotoSource source) async {
    final picker = ImagePicker();
    final files = source == PhotoSource.camera
        ? [
            ?await picker.pickImage(
              source: ImageSource.camera,
              maxWidth: _photoLongestSide,
              maxHeight: _photoLongestSide,
              imageQuality: _photoQuality,
            ),
          ]
        : await picker.pickMultiImage(
            maxWidth: _photoLongestSide,
            maxHeight: _photoLongestSide,
            imageQuality: _photoQuality,
            limit: maxLeasePhotos,
          );
    return [
      for (final file in files)
        PickedDocument(
          bytes: await file.readAsBytes(),
          filename: 'lease.jpg',
          isPdf: false,
        ),
    ];
  }
}

/// Google ML Kit's text recognition, with its Latin model built into the app:
/// it works offline from the first use. PDF pages are drawn one at a time,
/// to stay light on small phones.
class MlKitLeaseTextReader implements LeaseTextReader {
  const new();

  @override
  Future<String> read(PickedDocument document) async {
    final recognizer = TextRecognizer();
    final folder = await Directory.systemTemp.createTemp('lease');
    try {
      final pages = document.isPdf
          ? _pdfPages(document.bytes)
          : Stream.value(document.bytes);
      final texts = <String>[];
      var number = 0;
      await for (final page in pages) {
        final file = File('${folder.path}/page${number++}.jpg');
        await file.writeAsBytes(page);
        final result = await recognizer.processImage(
          InputImage.fromFilePath(file.path),
        );
        texts.add(result.text);
      }
      return texts.join('\n');
    } finally {
      await recognizer.close();
      await folder.delete(recursive: true);
    }
  }

  Stream<Uint8List> _pdfPages(Uint8List bytes) async* {
    final pdf = await PdfDocument.openData(bytes);
    try {
      final count = pdf.pagesCount < maxPdfPages ? pdf.pagesCount : maxPdfPages;
      for (var number = 1; number <= count; number++) {
        final page = await pdf.getPage(number);
        try {
          final image = await page.render(
            width: page.width * _pdfScale,
            height: page.height * _pdfScale,
            backgroundColor: '#FFFFFF',
          );
          if (image != null) yield image.bytes;
        } finally {
          await page.close();
        }
      }
    } finally {
      await pdf.close();
    }
  }
}

final Provider<LeaseDocumentPicker> leaseDocumentPickerProvider =
    Provider<LeaseDocumentPicker>((ref) => const DeviceLeaseDocumentPicker());

final Provider<LeaseTextReader> leaseTextReaderProvider =
    Provider<LeaseTextReader>((ref) => const MlKitLeaseTextReader());
