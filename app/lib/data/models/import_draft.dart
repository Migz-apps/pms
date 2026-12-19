import 'package:flutter/foundation.dart';
import 'package:pms/data/models/import_fields.dart';
import 'package:pms/data/models/import_table.dart';
import 'package:pms/data/models/import_values.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/data/services/sync_api.dart';

/// One row of the document, as the landlord reviews it: each field's text
/// (editable), the fields text recognition was unsure of, and the choices
/// made for it.
@immutable
class ImportRowDraft {
  const new({
    required this.number,
    required this.values,
    this.unsure = const {},
    this.page,
    this.included = true,
    this.tenantId,
  });

  /// The row's number in the document, as the landlord sees it there.
  final int number;
  final Map<ImportField, String> values;

  /// Read from a photo with low confidence and not changed since.
  final Set<ImportField> unsure;

  /// The photo the row was read from.
  final int? page;

  /// Left out rows are not imported.
  final bool included;

  /// The existing tenant the landlord linked the row to.
  final String? tenantId;

  String text(ImportField field) => values[field] ?? '';

  ImportRowDraft copyWith({
    Map<ImportField, String>? values,
    Set<ImportField>? unsure,
    bool? included,
    String? tenantId,
    bool unlink = false,
  }) => ImportRowDraft(
    number: number,
    values: values ?? this.values,
    unsure: unsure ?? this.unsure,
    page: page,
    included: included ?? this.included,
    tenantId: unlink ? null : tenantId ?? this.tenantId,
  );

  /// [field] set to [text]; a value the landlord typed is no longer unsure.
  ImportRowDraft withValue(ImportField field, String text) => copyWith(
    values: {...values, field: text},
    unsure: {...unsure}..remove(field),
  );
}

/// Values for every row whose document does not give them.
@immutable
class ImportDefaults {
  const new({
    this.buildingId,
    this.unitType,
    this.rentPeriodMonths,
    this.dueDay,
  });

  /// An existing building, for documents without a building column.
  final String? buildingId;
  final UnitType? unitType;
  final int? rentPeriodMonths;
  final int? dueDay;
}

/// Rows from [table], each column read as [columns] says (null: left out).
/// The first row is skipped when it holds the headings.
List<ImportRowDraft> draftRows(
  ImportTable table,
  List<ImportField?> columns, {
  required bool firstRowIsHeadings,
}) => [
  for (final (index, cells) in table.rows.indexed)
    if (!firstRowIsHeadings || index > 0)
      ImportRowDraft(
        number: index + 1,
        page: table.pages?[index],
        values: {
          for (final (column, field) in columns.indexed)
            ?field: cells[column].text,
        },
        unsure: {
          for (final (column, field) in columns.indexed)
            if (field != null && cells[column].isUnsure) field,
        },
      ),
];

/// A row in the server's import format, and the fields that cannot be sent.
({Json row, Map<ImportField, ImportProblem> problems}) rowForServer(
  ImportRowDraft draft,
  ImportDefaults defaults, {
  required String currency,
}) {
  final row = <String, Object?>{'row': draft.number};
  final problems = <ImportField, ImportProblem>{};
  for (final MapEntry(key: field, value: text) in draft.values.entries) {
    final read = readValue(field, text, currency: currency);
    if (read.problem != null) problems[field] = read.problem!;
    if (read.value != null) row[field.serverKey] = read.value;
  }
  // A row's own value wins; an empty or missing one takes the default.
  void fallback(String key, Object? value) {
    if (value != null && !row.containsKey(key)) row[key] = value;
  }

  fallback(ImportField.unitType.serverKey, defaults.unitType?.value);
  fallback(ImportField.rentPeriod.serverKey, defaults.rentPeriodMonths);
  fallback(ImportField.dueDay.serverKey, defaults.dueDay);
  if (!row.containsKey(ImportField.buildingName.serverKey)) {
    fallback('building', defaults.buildingId);
  }
  if (draft.tenantId != null) row['tenant'] = draft.tenantId;
  return (row: row, problems: problems);
}

/// A problem the server found, on a field of the row or on the row itself.
@immutable
class ImportError {
  const new({required this.field, required this.code, required this.message});

  factory fromJson(Json json) => ImportError(
    field: ImportField.fromServerKey(json['field'] as String?),
    code: json['code'] as String,
    message: json['message'] as String,
  );

  final ImportField? field;
  final String code;

  /// In the app's language (the server answers in it).
  final String message;
}

/// What the server would do with one row.
@immutable
class ImportRowResult {
  const new({
    required this.building,
    required this.unit,
    required this.tenant,
    required this.sameAsRow,
    required this.existingTenant,
    required this.errors,
  });

  factory fromJson(Json json) => ImportRowResult(
    building: json['building'] as String?,
    unit: json['unit'] as String?,
    tenant: json['tenant'] as String?,
    sameAsRow: json['same_as_row'] as int?,
    existingTenant: json['existing_tenant'] as String?,
    errors: [
      for (final error in json['errors'] as List<dynamic>)
        ImportError.fromJson(error as Json),
    ],
  );

  /// "new" or "existing".
  final String? building;
  final String? unit;

  /// "new", "existing" or "same_as_row".
  final String? tenant;
  final int? sameAsRow;

  /// A tenant from before with the row's phone or email, to link to.
  final String? existingTenant;
  final List<ImportError> errors;
}

/// The server's check of the rows sent, in their order.
@immutable
class ImportCheck {
  const new({required this.valid, required this.rows, required this.counts});

  factory fromJson(Json json) => ImportCheck(
    valid: json['valid'] as bool,
    rows: [
      for (final row in json['rows'] as List<dynamic>)
        ImportRowResult.fromJson(row as Json),
    ],
    counts: (json['counts'] as Json).cast<String, int>(),
  );

  final bool valid;
  final List<ImportRowResult> rows;

  /// Records the import makes: buildings, units, tenants, leases, deposits,
  /// opening_balances.
  final Map<String, int> counts;
}
