import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/services/import_reader.dart';

class DeviceSpreadsheetPicker implements SpreadsheetPicker {
  const new();

  @override
  Future<PickedSpreadsheet?> pick() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'CSV / Excel',
          extensions: ['csv', 'xlsx', 'xls'],
          mimeTypes: [
            'text/csv',
            'text/comma-separated-values',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            'application/vnd.ms-excel',
          ],
        ),
      ],
    );
    if (file == null) return null;
    final name = file.name.toLowerCase();
    final kind = name.endsWith('.xlsx')
        ? SpreadsheetKind.xlsx
        : name.endsWith('.csv')
        ? SpreadsheetKind.csv
        : null;
    if (kind == null) throw const SpreadsheetNotSupported();
    if (await file.length() > maxSpreadsheetBytes) {
      throw const SpreadsheetTooLarge();
    }
    return PickedSpreadsheet(bytes: await file.readAsBytes(), kind: kind);
  }
}

/// Google ML Kit's text recognition with its Latin model built into the app,
/// as for leases: offline, and nothing leaves the phone. Made for printed
/// text: handwriting reads poorly, and the review shows what was unsure.
class MlKitRegisterReader implements RegisterPhotoReader {
  const new();

  @override
  Future<List<ReadWord>> read(Uint8List photo) async {
    final recognizer = TextRecognizer();
    final folder = await Directory.systemTemp.createTemp('register');
    try {
      final file = File('${folder.path}/page.jpg');
      await file.writeAsBytes(photo);
      final result = await recognizer.processImage(
        InputImage.fromFilePath(file.path),
      );
      return [
        for (final block in result.blocks)
          for (final line in block.lines)
            for (final element in line.elements)
              ReadWord(
                element.text,
                left: element.boundingBox.left,
                top: element.boundingBox.top,
                right: element.boundingBox.right,
                bottom: element.boundingBox.bottom,
                confidence: element.confidence,
              ),
      ];
    } finally {
      await recognizer.close();
      await folder.delete(recursive: true);
    }
  }
}
