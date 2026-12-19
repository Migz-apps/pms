import 'package:pms/data/models/unit_type.dart';

/// How a field's value is read from the text of a cell.
enum ImportKind {
  text,
  money,
  date,
  wholeNumber,
  decimal,
  rentPeriod,
  unitType,
}

/// What a column of an imported document can hold, as the server's import
/// row names it (backend/imports), with the words its heading may use in
/// English, French and Kinyarwanda, lower case. Headings are matched in this
/// order, so a more precise field ("balance due date") is tried before a
/// broader one ("due day", "balance").
enum ImportField {
  balanceDueDate('balance_due_date', ImportKind.date, [
    'balance due', 'owed since', 'arrears since', //
    'dette depuis', 'arriérés depuis', 'arriéré depuis', 'ideni kuva',
  ]),
  balanceOwed('balance_owed', ImportKind.money, [
    'balance', 'owed', 'owes', 'arrears', 'debt', 'unpaid', //
    'solde', 'arriéré', 'dette', 'impayé', 'ideni', 'umwenda', 'ibirarane',
  ]),
  depositPaid('deposit_paid', ImportKind.money, [
    'deposit',
    'caution',
    'garantie',
    'ingwate',
  ]),
  buildingAddress('building_address', ImportKind.text, [
    'address',
    'adresse',
    'aderesi',
  ]),
  buildingName('building_name', ImportKind.text, [
    'building', 'property', 'compound', //
    'immeuble', 'bâtiment', 'batiment', 'résidence', 'inyubako',
  ]),
  unitType('unit_type', ImportKind.unitType, [
    'unit type',
    'type',
    'kind',
    'genre',
    'ubwoko',
  ]),
  size('size_m2', ImportKind.decimal, [
    'size',
    'area',
    'm2',
    'm²',
    'surface',
    'superficie',
    'ingano',
  ]),
  unitName('unit_name', ImportKind.text, [
    'unit', 'flat', 'apartment', 'room', 'door', 'house', 'shop', //
    'logement', 'appartement', 'chambre', 'porte', 'local', 'boutique',
    'igice', 'icyumba', 'iduka',
  ]),
  phone('phone', ImportKind.text, [
    'phone', 'mobile', 'tel', 'téléphone', 'telephone', 'tél', //
    'telefone', 'nimero',
  ]),
  email('email', ImportKind.text, [
    'email',
    'e-mail',
    'mail',
    'courriel',
    'imeyili',
  ]),
  rentPeriod('rent_period_months', ImportKind.rentPeriod, [
    'period', 'frequency', 'paid every', //
    'période', 'periode', 'fréquence', 'igihe',
  ]),
  dueDay('due_day', ImportKind.wholeNumber, [
    'due day', 'due on', 'pay day', 'payday', //
    'jour de paiement', 'échéance', 'umunsi wo kwishyura',
  ]),
  noticeDays('notice_days', ImportKind.wholeNumber, [
    'notice',
    'préavis',
    'integuza',
  ]),
  startDate('start_date', ImportKind.date, [
    'start', 'since', 'from', 'moved in', 'move in', 'entry', //
    'début', 'entrée', 'depuis', 'yatangiye', 'guhera', 'yinjiye',
  ]),
  endDate('end_date', ImportKind.date, [
    'end',
    'until',
    'expiry',
    'expires',
    'fin',
    'jusqu',
    'kugeza',
    'irangira',
  ]),
  rent('rent', ImportKind.money, ['rent', 'loyer', 'ubukode', 'amafaranga']),
  fullName('full_name', ImportKind.text, [
    'name', 'tenant', 'nom', 'locataire', 'prénom', //
    'amazina', 'izina', 'umupangayi',
  ]),
  notes('notes', ImportKind.text, [
    'note', 'comment', 'remark', 'remarque', 'observation', //
    'icyitonderwa', 'ibisobanuro',
  ]);

  new(this.serverKey, this.kind, this.headingWords);

  /// As the server's import row names it.
  final String serverKey;
  final ImportKind kind;
  final List<String> headingWords;

  static ImportField? fromServerKey(String? key) =>
      values.where((field) => field.serverKey == key).firstOrNull;
}

/// Words that name each rent period, from the longest period; a number of
/// months in the text ("every 3 months") is read first.
const Map<int, List<String>> rentPeriodWords = {
  12: ['year', 'annual', 'annuel', 'an', 'année', 'umwaka'],
  6: ['half', 'semestr', 'six', 'amezi atandatu'],
  3: ['quarter', 'trimestr', 'three', 'amezi atatu'],
  1: ['month', 'mensuel', 'mois', 'ukwezi', 'kwezi'],
};

/// Words that name each type of unit, most precise first.
const Map<UnitType, List<String>> unitTypeWords = {
  UnitType.parkingSpace: ['parking', 'garage', 'guparika'],
  UnitType.marketStall: ['stall', 'market', 'étal', 'kiosque', 'isoko'],
  UnitType.warehouse: ['warehouse', 'store', 'entrepôt', 'dépôt', 'ububiko'],
  UnitType.office: ['office', 'bureau', 'biro'],
  UnitType.shop: ['shop', 'boutique', 'magasin', 'iduka'],
  UnitType.room: ['room', 'chambre', 'icyumba'],
  UnitType.house: ['house', 'maison', 'villa', 'inzu'],
  UnitType.apartment: ['apartment', 'flat', 'appartement', 'studio'],
};

/// Lower case, punctuation as spaces: "Tél." and "tél" read the same.
String normalised(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}²]+', unicode: true), ' ')
    .trim();

/// Whether [text] has one of [words] at the start of a word: "rent" is found
/// in "rental", never in "current".
bool namesAny(String text, List<String> words) {
  final plain = normalised(text);
  return words.any(
    (word) => RegExp(
      '(?<![\\p{L}\\p{N}])${RegExp.escape(normalised(word))}',
      unicode: true,
    ).hasMatch(plain),
  );
}

/// The field each heading names, or null; a field goes to its first column.
List<ImportField?> guessColumns(List<String> headings) {
  final taken = <ImportField>{};
  return [
    for (final heading in headings)
      () {
        final field = ImportField.values
            .where((field) => !taken.contains(field))
            .where((field) => namesAny(heading, field.headingWords))
            .firstOrNull;
        if (field != null) taken.add(field);
        return field;
      }(),
  ];
}

/// Whether a first row looks like headings rather than a tenant.
bool looksLikeHeadings(List<String> row) =>
    guessColumns(row).nonNulls.length >= _headingsNeeded;

const _headingsNeeded = 2;
