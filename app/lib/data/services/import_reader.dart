import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/models/register_layout.dart';
import 'package:pms/data/services/csv_reader.dart';
import 'package:pms/data/services/xlsx_reader.dart';

/// Rows one import may hold: the server's limit (backend/imports), checked on
/// the phone first so the landlord can split the document before sending.
const maxImportRows = 100;

/// Largest spreadsheet read: far above a register of [maxImportRows] tenants.
const int maxSpreadsheetBytes = 5 * 1024 * 1024;

enum SpreadsheetKind { csv, xlsx }

/// A spreadsheet the landlord chose.
class PickedSpreadsheet {
  const new({required this.bytes, required this.kind});

  final Uint8List bytes;
  final SpreadsheetKind kind;
}

/// An old Excel file (.xls) or another format the import does not read.
class SpreadsheetNotSupported implements Exception {
  const new();
}

class SpreadsheetTooLarge implements Exception {
  const new();
}

/// Chooses a spreadsheet with the phone's own file picker.
abstract interface class SpreadsheetPicker {
  /// Null when the person cancelled. Throws [SpreadsheetNotSupported] or
  /// [SpreadsheetTooLarge].
  Future<PickedSpreadsheet?> pick();
}

/// Reads the words on a photo of a register, with where each one is. A
/// connector: the phone's own text recognition today, a cloud reader for
/// handwriting later, without changing the screens.
abstract interface class RegisterPhotoReader {
  Future<List<ReadWord>> read(Uint8List photo);
}

/// The table in a spreadsheet. Throws SpreadsheetUnreadable.
ImportTable readSpreadsheet(PickedSpreadsheet file) => switch (file.kind) {
  SpreadsheetKind.csv => readCsv(file.bytes),
  SpreadsheetKind.xlsx => readXlsx(file.bytes),
};

/// The table in photos of a register, read one photo at a time to stay light
/// on small phones.
Future<ImportTable> readRegister(
  RegisterPhotoReader reader,
  List<Uint8List> photos,
) async =>
    tableFromPhotos([for (final photo in photos) await reader.read(photo)]);

/// Set by the phone app (main.dart): the web console has no file picker or
/// text recognition, and must not load the code that uses them.
final Provider<SpreadsheetPicker> spreadsheetPickerProvider =
    Provider<SpreadsheetPicker>(
      (ref) => throw UnsupportedError('Imports are read in the phone app.'),
    );

final Provider<RegisterPhotoReader> registerPhotoReaderProvider =
    Provider<RegisterPhotoReader>(
      (ref) => throw UnsupportedError('Imports are read in the phone app.'),
    );
