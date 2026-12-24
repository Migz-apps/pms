// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CountriesTable extends Countries
    with TableInfo<$CountriesTable, LocalCountry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CountriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _callingCodeMeta = const VerificationMeta(
    'callingCode',
  );
  @override
  late final GeneratedColumn<String> callingCode = GeneratedColumn<String>(
    'calling_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trunkPrefixMeta = const VerificationMeta(
    'trunkPrefix',
  );
  @override
  late final GeneratedColumn<String> trunkPrefix = GeneratedColumn<String>(
    'trunk_prefix',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nationalNumberLengthMeta =
      const VerificationMeta('nationalNumberLength');
  @override
  late final GeneratedColumn<int> nationalNumberLength = GeneratedColumn<int>(
    'national_number_length',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  mobilePrefixes = GeneratedColumn<String>(
    'mobile_prefixes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<List<String>>($CountriesTable.$convertermobilePrefixes);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> languages =
      GeneratedColumn<String>(
        'languages',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<String>>($CountriesTable.$converterlanguages);
  static const VerificationMeta _defaultLanguageMeta = const VerificationMeta(
    'defaultLanguage',
  );
  @override
  late final GeneratedColumn<String> defaultLanguage = GeneratedColumn<String>(
    'default_language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateFormatMeta = const VerificationMeta(
    'dateFormat',
  );
  @override
  late final GeneratedColumn<String> dateFormat = GeneratedColumn<String>(
    'date_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    code,
    name,
    currency,
    callingCode,
    trunkPrefix,
    nationalNumberLength,
    mobilePrefixes,
    languages,
    defaultLanguage,
    timezone,
    dateFormat,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'countries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCountry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('calling_code')) {
      context.handle(
        _callingCodeMeta,
        callingCode.isAcceptableOrUnknown(
          data['calling_code']!,
          _callingCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_callingCodeMeta);
    }
    if (data.containsKey('trunk_prefix')) {
      context.handle(
        _trunkPrefixMeta,
        trunkPrefix.isAcceptableOrUnknown(
          data['trunk_prefix']!,
          _trunkPrefixMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trunkPrefixMeta);
    }
    if (data.containsKey('national_number_length')) {
      context.handle(
        _nationalNumberLengthMeta,
        nationalNumberLength.isAcceptableOrUnknown(
          data['national_number_length']!,
          _nationalNumberLengthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nationalNumberLengthMeta);
    }
    if (data.containsKey('default_language')) {
      context.handle(
        _defaultLanguageMeta,
        defaultLanguage.isAcceptableOrUnknown(
          data['default_language']!,
          _defaultLanguageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultLanguageMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('date_format')) {
      context.handle(
        _dateFormatMeta,
        dateFormat.isAcceptableOrUnknown(data['date_format']!, _dateFormatMeta),
      );
    } else if (isInserting) {
      context.missing(_dateFormatMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {code};
  @override
  LocalCountry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCountry(
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      callingCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calling_code'],
      )!,
      trunkPrefix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}trunk_prefix'],
      )!,
      nationalNumberLength: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}national_number_length'],
      )!,
      mobilePrefixes: $CountriesTable.$convertermobilePrefixes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mobile_prefixes'],
        )!,
      ),
      languages: $CountriesTable.$converterlanguages.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}languages'],
        )!,
      ),
      defaultLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_language'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      dateFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_format'],
      )!,
    );
  }

  @override
  $CountriesTable createAlias(String alias) {
    return $CountriesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $convertermobilePrefixes =
      const StringListConverter();
  static TypeConverter<List<String>, String> $converterlanguages =
      const StringListConverter();
}

class LocalCountry extends DataClass implements Insertable<LocalCountry> {
  final String code;
  final String name;
  final String currency;
  final String callingCode;
  final String trunkPrefix;
  final int nationalNumberLength;
  final List<String> mobilePrefixes;
  final List<String> languages;
  final String defaultLanguage;
  final String timezone;
  final String dateFormat;
  const LocalCountry({
    required this.code,
    required this.name,
    required this.currency,
    required this.callingCode,
    required this.trunkPrefix,
    required this.nationalNumberLength,
    required this.mobilePrefixes,
    required this.languages,
    required this.defaultLanguage,
    required this.timezone,
    required this.dateFormat,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['code'] = Variable<String>(code);
    map['name'] = Variable<String>(name);
    map['currency'] = Variable<String>(currency);
    map['calling_code'] = Variable<String>(callingCode);
    map['trunk_prefix'] = Variable<String>(trunkPrefix);
    map['national_number_length'] = Variable<int>(nationalNumberLength);
    {
      map['mobile_prefixes'] = Variable<String>(
        $CountriesTable.$convertermobilePrefixes.toSql(mobilePrefixes),
      );
    }
    {
      map['languages'] = Variable<String>(
        $CountriesTable.$converterlanguages.toSql(languages),
      );
    }
    map['default_language'] = Variable<String>(defaultLanguage);
    map['timezone'] = Variable<String>(timezone);
    map['date_format'] = Variable<String>(dateFormat);
    return map;
  }

  CountriesCompanion toCompanion(bool nullToAbsent) {
    return CountriesCompanion(
      code: Value(code),
      name: Value(name),
      currency: Value(currency),
      callingCode: Value(callingCode),
      trunkPrefix: Value(trunkPrefix),
      nationalNumberLength: Value(nationalNumberLength),
      mobilePrefixes: Value(mobilePrefixes),
      languages: Value(languages),
      defaultLanguage: Value(defaultLanguage),
      timezone: Value(timezone),
      dateFormat: Value(dateFormat),
    );
  }

  factory LocalCountry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCountry(
      code: serializer.fromJson<String>(json['code']),
      name: serializer.fromJson<String>(json['name']),
      currency: serializer.fromJson<String>(json['currency']),
      callingCode: serializer.fromJson<String>(json['callingCode']),
      trunkPrefix: serializer.fromJson<String>(json['trunkPrefix']),
      nationalNumberLength: serializer.fromJson<int>(
        json['nationalNumberLength'],
      ),
      mobilePrefixes: serializer.fromJson<List<String>>(json['mobilePrefixes']),
      languages: serializer.fromJson<List<String>>(json['languages']),
      defaultLanguage: serializer.fromJson<String>(json['defaultLanguage']),
      timezone: serializer.fromJson<String>(json['timezone']),
      dateFormat: serializer.fromJson<String>(json['dateFormat']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'code': serializer.toJson<String>(code),
      'name': serializer.toJson<String>(name),
      'currency': serializer.toJson<String>(currency),
      'callingCode': serializer.toJson<String>(callingCode),
      'trunkPrefix': serializer.toJson<String>(trunkPrefix),
      'nationalNumberLength': serializer.toJson<int>(nationalNumberLength),
      'mobilePrefixes': serializer.toJson<List<String>>(mobilePrefixes),
      'languages': serializer.toJson<List<String>>(languages),
      'defaultLanguage': serializer.toJson<String>(defaultLanguage),
      'timezone': serializer.toJson<String>(timezone),
      'dateFormat': serializer.toJson<String>(dateFormat),
    };
  }

  LocalCountry copyWith({
    String? code,
    String? name,
    String? currency,
    String? callingCode,
    String? trunkPrefix,
    int? nationalNumberLength,
    List<String>? mobilePrefixes,
    List<String>? languages,
    String? defaultLanguage,
    String? timezone,
    String? dateFormat,
  }) => LocalCountry(
    code: code ?? this.code,
    name: name ?? this.name,
    currency: currency ?? this.currency,
    callingCode: callingCode ?? this.callingCode,
    trunkPrefix: trunkPrefix ?? this.trunkPrefix,
    nationalNumberLength: nationalNumberLength ?? this.nationalNumberLength,
    mobilePrefixes: mobilePrefixes ?? this.mobilePrefixes,
    languages: languages ?? this.languages,
    defaultLanguage: defaultLanguage ?? this.defaultLanguage,
    timezone: timezone ?? this.timezone,
    dateFormat: dateFormat ?? this.dateFormat,
  );
  LocalCountry copyWithCompanion(CountriesCompanion data) {
    return LocalCountry(
      code: data.code.present ? data.code.value : this.code,
      name: data.name.present ? data.name.value : this.name,
      currency: data.currency.present ? data.currency.value : this.currency,
      callingCode: data.callingCode.present
          ? data.callingCode.value
          : this.callingCode,
      trunkPrefix: data.trunkPrefix.present
          ? data.trunkPrefix.value
          : this.trunkPrefix,
      nationalNumberLength: data.nationalNumberLength.present
          ? data.nationalNumberLength.value
          : this.nationalNumberLength,
      mobilePrefixes: data.mobilePrefixes.present
          ? data.mobilePrefixes.value
          : this.mobilePrefixes,
      languages: data.languages.present ? data.languages.value : this.languages,
      defaultLanguage: data.defaultLanguage.present
          ? data.defaultLanguage.value
          : this.defaultLanguage,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      dateFormat: data.dateFormat.present
          ? data.dateFormat.value
          : this.dateFormat,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCountry(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('callingCode: $callingCode, ')
          ..write('trunkPrefix: $trunkPrefix, ')
          ..write('nationalNumberLength: $nationalNumberLength, ')
          ..write('mobilePrefixes: $mobilePrefixes, ')
          ..write('languages: $languages, ')
          ..write('defaultLanguage: $defaultLanguage, ')
          ..write('timezone: $timezone, ')
          ..write('dateFormat: $dateFormat')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    code,
    name,
    currency,
    callingCode,
    trunkPrefix,
    nationalNumberLength,
    mobilePrefixes,
    languages,
    defaultLanguage,
    timezone,
    dateFormat,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCountry &&
          other.code == this.code &&
          other.name == this.name &&
          other.currency == this.currency &&
          other.callingCode == this.callingCode &&
          other.trunkPrefix == this.trunkPrefix &&
          other.nationalNumberLength == this.nationalNumberLength &&
          other.mobilePrefixes == this.mobilePrefixes &&
          other.languages == this.languages &&
          other.defaultLanguage == this.defaultLanguage &&
          other.timezone == this.timezone &&
          other.dateFormat == this.dateFormat);
}

class CountriesCompanion extends UpdateCompanion<LocalCountry> {
  final Value<String> code;
  final Value<String> name;
  final Value<String> currency;
  final Value<String> callingCode;
  final Value<String> trunkPrefix;
  final Value<int> nationalNumberLength;
  final Value<List<String>> mobilePrefixes;
  final Value<List<String>> languages;
  final Value<String> defaultLanguage;
  final Value<String> timezone;
  final Value<String> dateFormat;
  final Value<int> rowid;
  const CountriesCompanion({
    this.code = const Value.absent(),
    this.name = const Value.absent(),
    this.currency = const Value.absent(),
    this.callingCode = const Value.absent(),
    this.trunkPrefix = const Value.absent(),
    this.nationalNumberLength = const Value.absent(),
    this.mobilePrefixes = const Value.absent(),
    this.languages = const Value.absent(),
    this.defaultLanguage = const Value.absent(),
    this.timezone = const Value.absent(),
    this.dateFormat = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CountriesCompanion.insert({
    required String code,
    required String name,
    required String currency,
    required String callingCode,
    required String trunkPrefix,
    required int nationalNumberLength,
    required List<String> mobilePrefixes,
    required List<String> languages,
    required String defaultLanguage,
    required String timezone,
    required String dateFormat,
    this.rowid = const Value.absent(),
  }) : code = Value(code),
       name = Value(name),
       currency = Value(currency),
       callingCode = Value(callingCode),
       trunkPrefix = Value(trunkPrefix),
       nationalNumberLength = Value(nationalNumberLength),
       mobilePrefixes = Value(mobilePrefixes),
       languages = Value(languages),
       defaultLanguage = Value(defaultLanguage),
       timezone = Value(timezone),
       dateFormat = Value(dateFormat);
  static Insertable<LocalCountry> custom({
    Expression<String>? code,
    Expression<String>? name,
    Expression<String>? currency,
    Expression<String>? callingCode,
    Expression<String>? trunkPrefix,
    Expression<int>? nationalNumberLength,
    Expression<String>? mobilePrefixes,
    Expression<String>? languages,
    Expression<String>? defaultLanguage,
    Expression<String>? timezone,
    Expression<String>? dateFormat,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (code != null) 'code': code,
      if (name != null) 'name': name,
      if (currency != null) 'currency': currency,
      if (callingCode != null) 'calling_code': callingCode,
      if (trunkPrefix != null) 'trunk_prefix': trunkPrefix,
      if (nationalNumberLength != null)
        'national_number_length': nationalNumberLength,
      if (mobilePrefixes != null) 'mobile_prefixes': mobilePrefixes,
      if (languages != null) 'languages': languages,
      if (defaultLanguage != null) 'default_language': defaultLanguage,
      if (timezone != null) 'timezone': timezone,
      if (dateFormat != null) 'date_format': dateFormat,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CountriesCompanion copyWith({
    Value<String>? code,
    Value<String>? name,
    Value<String>? currency,
    Value<String>? callingCode,
    Value<String>? trunkPrefix,
    Value<int>? nationalNumberLength,
    Value<List<String>>? mobilePrefixes,
    Value<List<String>>? languages,
    Value<String>? defaultLanguage,
    Value<String>? timezone,
    Value<String>? dateFormat,
    Value<int>? rowid,
  }) {
    return CountriesCompanion(
      code: code ?? this.code,
      name: name ?? this.name,
      currency: currency ?? this.currency,
      callingCode: callingCode ?? this.callingCode,
      trunkPrefix: trunkPrefix ?? this.trunkPrefix,
      nationalNumberLength: nationalNumberLength ?? this.nationalNumberLength,
      mobilePrefixes: mobilePrefixes ?? this.mobilePrefixes,
      languages: languages ?? this.languages,
      defaultLanguage: defaultLanguage ?? this.defaultLanguage,
      timezone: timezone ?? this.timezone,
      dateFormat: dateFormat ?? this.dateFormat,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (callingCode.present) {
      map['calling_code'] = Variable<String>(callingCode.value);
    }
    if (trunkPrefix.present) {
      map['trunk_prefix'] = Variable<String>(trunkPrefix.value);
    }
    if (nationalNumberLength.present) {
      map['national_number_length'] = Variable<int>(nationalNumberLength.value);
    }
    if (mobilePrefixes.present) {
      map['mobile_prefixes'] = Variable<String>(
        $CountriesTable.$convertermobilePrefixes.toSql(mobilePrefixes.value),
      );
    }
    if (languages.present) {
      map['languages'] = Variable<String>(
        $CountriesTable.$converterlanguages.toSql(languages.value),
      );
    }
    if (defaultLanguage.present) {
      map['default_language'] = Variable<String>(defaultLanguage.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (dateFormat.present) {
      map['date_format'] = Variable<String>(dateFormat.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CountriesCompanion(')
          ..write('code: $code, ')
          ..write('name: $name, ')
          ..write('currency: $currency, ')
          ..write('callingCode: $callingCode, ')
          ..write('trunkPrefix: $trunkPrefix, ')
          ..write('nationalNumberLength: $nationalNumberLength, ')
          ..write('mobilePrefixes: $mobilePrefixes, ')
          ..write('languages: $languages, ')
          ..write('defaultLanguage: $defaultLanguage, ')
          ..write('timezone: $timezone, ')
          ..write('dateFormat: $dateFormat, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrganisationsTable extends Organisations
    with TableInfo<$OrganisationsTable, LocalOrganisation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrganisationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, country, role];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'organisations';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalOrganisation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalOrganisation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalOrganisation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
    );
  }

  @override
  $OrganisationsTable createAlias(String alias) {
    return $OrganisationsTable(attachedDatabase, alias);
  }
}

class LocalOrganisation extends DataClass
    implements Insertable<LocalOrganisation> {
  final String id;
  final String name;
  final String country;
  final String? role;
  const LocalOrganisation({
    required this.id,
    required this.name,
    required this.country,
    this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['country'] = Variable<String>(country);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    return map;
  }

  OrganisationsCompanion toCompanion(bool nullToAbsent) {
    return OrganisationsCompanion(
      id: Value(id),
      name: Value(name),
      country: Value(country),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
    );
  }

  factory LocalOrganisation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalOrganisation(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      country: serializer.fromJson<String>(json['country']),
      role: serializer.fromJson<String?>(json['role']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'country': serializer.toJson<String>(country),
      'role': serializer.toJson<String?>(role),
    };
  }

  LocalOrganisation copyWith({
    String? id,
    String? name,
    String? country,
    Value<String?> role = const Value.absent(),
  }) => LocalOrganisation(
    id: id ?? this.id,
    name: name ?? this.name,
    country: country ?? this.country,
    role: role.present ? role.value : this.role,
  );
  LocalOrganisation copyWithCompanion(OrganisationsCompanion data) {
    return LocalOrganisation(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      country: data.country.present ? data.country.value : this.country,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalOrganisation(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('country: $country, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, country, role);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalOrganisation &&
          other.id == this.id &&
          other.name == this.name &&
          other.country == this.country &&
          other.role == this.role);
}

class OrganisationsCompanion extends UpdateCompanion<LocalOrganisation> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> country;
  final Value<String?> role;
  final Value<int> rowid;
  const OrganisationsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.country = const Value.absent(),
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrganisationsCompanion.insert({
    required String id,
    required String name,
    required String country,
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       country = Value(country);
  static Insertable<LocalOrganisation> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? country,
    Expression<String>? role,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (country != null) 'country': country,
      if (role != null) 'role': role,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrganisationsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? country,
    Value<String?>? role,
    Value<int>? rowid,
  }) {
    return OrganisationsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      role: role ?? this.role,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrganisationsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('country: $country, ')
          ..write('role: $role, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MembershipsTable extends Memberships
    with TableInfo<$MembershipsTable, LocalMembership> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobTitleMeta = const VerificationMeta(
    'jobTitle',
  );
  @override
  late final GeneratedColumn<String> jobTitle = GeneratedColumn<String>(
    'job_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    userId,
    phone,
    email,
    fullName,
    role,
    jobTitle,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'memberships';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMembership> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('job_title')) {
      context.handle(
        _jobTitleMeta,
        jobTitle.isAcceptableOrUnknown(data['job_title']!, _jobTitleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalMembership map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMembership(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      jobTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_title'],
      )!,
    );
  }

  @override
  $MembershipsTable createAlias(String alias) {
    return $MembershipsTable(attachedDatabase, alias);
  }
}

class LocalMembership extends DataClass implements Insertable<LocalMembership> {
  final String id;
  final String organisationId;
  final String? userId;
  final String? phone;
  final String? email;
  final String fullName;
  final String role;

  /// What a staff member does (caretaker, security...), or empty.
  final String jobTitle;
  const LocalMembership({
    required this.id,
    required this.organisationId,
    this.userId,
    this.phone,
    this.email,
    required this.fullName,
    required this.role,
    required this.jobTitle,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['full_name'] = Variable<String>(fullName);
    map['role'] = Variable<String>(role);
    map['job_title'] = Variable<String>(jobTitle);
    return map;
  }

  MembershipsCompanion toCompanion(bool nullToAbsent) {
    return MembershipsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      fullName: Value(fullName),
      role: Value(role),
      jobTitle: Value(jobTitle),
    );
  }

  factory LocalMembership.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMembership(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      userId: serializer.fromJson<String?>(json['userId']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      fullName: serializer.fromJson<String>(json['fullName']),
      role: serializer.fromJson<String>(json['role']),
      jobTitle: serializer.fromJson<String>(json['jobTitle']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'userId': serializer.toJson<String?>(userId),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'fullName': serializer.toJson<String>(fullName),
      'role': serializer.toJson<String>(role),
      'jobTitle': serializer.toJson<String>(jobTitle),
    };
  }

  LocalMembership copyWith({
    String? id,
    String? organisationId,
    Value<String?> userId = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> email = const Value.absent(),
    String? fullName,
    String? role,
    String? jobTitle,
  }) => LocalMembership(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    userId: userId.present ? userId.value : this.userId,
    phone: phone.present ? phone.value : this.phone,
    email: email.present ? email.value : this.email,
    fullName: fullName ?? this.fullName,
    role: role ?? this.role,
    jobTitle: jobTitle ?? this.jobTitle,
  );
  LocalMembership copyWithCompanion(MembershipsCompanion data) {
    return LocalMembership(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      userId: data.userId.present ? data.userId.value : this.userId,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      role: data.role.present ? data.role.value : this.role,
      jobTitle: data.jobTitle.present ? data.jobTitle.value : this.jobTitle,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMembership(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('userId: $userId, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('fullName: $fullName, ')
          ..write('role: $role, ')
          ..write('jobTitle: $jobTitle')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    userId,
    phone,
    email,
    fullName,
    role,
    jobTitle,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMembership &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.userId == this.userId &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.fullName == this.fullName &&
          other.role == this.role &&
          other.jobTitle == this.jobTitle);
}

class MembershipsCompanion extends UpdateCompanion<LocalMembership> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String?> userId;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String> fullName;
  final Value<String> role;
  final Value<String> jobTitle;
  final Value<int> rowid;
  const MembershipsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.userId = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.fullName = const Value.absent(),
    this.role = const Value.absent(),
    this.jobTitle = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembershipsCompanion.insert({
    required String id,
    required String organisationId,
    this.userId = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.fullName = const Value.absent(),
    required String role,
    this.jobTitle = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       role = Value(role);
  static Insertable<LocalMembership> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? userId,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? fullName,
    Expression<String>? role,
    Expression<String>? jobTitle,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (userId != null) 'user_id': userId,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (fullName != null) 'full_name': fullName,
      if (role != null) 'role': role,
      if (jobTitle != null) 'job_title': jobTitle,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembershipsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String?>? userId,
    Value<String?>? phone,
    Value<String?>? email,
    Value<String>? fullName,
    Value<String>? role,
    Value<String>? jobTitle,
    Value<int>? rowid,
  }) {
    return MembershipsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      userId: userId ?? this.userId,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      jobTitle: jobTitle ?? this.jobTitle,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (jobTitle.present) {
      map['job_title'] = Variable<String>(jobTitle.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembershipsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('userId: $userId, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('fullName: $fullName, ')
          ..write('role: $role, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BuildingsTable extends Buildings
    with TableInfo<$BuildingsTable, LocalBuilding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BuildingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _landmarkMeta = const VerificationMeta(
    'landmark',
  );
  @override
  late final GeneratedColumn<String> landmark = GeneratedColumn<String>(
    'landmark',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<String> latitude = GeneratedColumn<String>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<String> longitude = GeneratedColumn<String>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    name,
    address,
    landmark,
    latitude,
    longitude,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'buildings';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalBuilding> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('landmark')) {
      context.handle(
        _landmarkMeta,
        landmark.isAcceptableOrUnknown(data['landmark']!, _landmarkMeta),
      );
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalBuilding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalBuilding(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      )!,
      landmark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}landmark'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}longitude'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $BuildingsTable createAlias(String alias) {
    return $BuildingsTable(attachedDatabase, alias);
  }
}

class LocalBuilding extends DataClass implements Insertable<LocalBuilding> {
  final String id;
  final String organisationId;
  final String name;
  final String address;
  final String landmark;
  final String? latitude;
  final String? longitude;
  final bool archived;
  const LocalBuilding({
    required this.id,
    required this.organisationId,
    required this.name,
    required this.address,
    required this.landmark,
    this.latitude,
    this.longitude,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['name'] = Variable<String>(name);
    map['address'] = Variable<String>(address);
    map['landmark'] = Variable<String>(landmark);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<String>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<String>(longitude);
    }
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  BuildingsCompanion toCompanion(bool nullToAbsent) {
    return BuildingsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      name: Value(name),
      address: Value(address),
      landmark: Value(landmark),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      archived: Value(archived),
    );
  }

  factory LocalBuilding.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalBuilding(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String>(json['address']),
      landmark: serializer.fromJson<String>(json['landmark']),
      latitude: serializer.fromJson<String?>(json['latitude']),
      longitude: serializer.fromJson<String?>(json['longitude']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String>(address),
      'landmark': serializer.toJson<String>(landmark),
      'latitude': serializer.toJson<String?>(latitude),
      'longitude': serializer.toJson<String?>(longitude),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  LocalBuilding copyWith({
    String? id,
    String? organisationId,
    String? name,
    String? address,
    String? landmark,
    Value<String?> latitude = const Value.absent(),
    Value<String?> longitude = const Value.absent(),
    bool? archived,
  }) => LocalBuilding(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    name: name ?? this.name,
    address: address ?? this.address,
    landmark: landmark ?? this.landmark,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    archived: archived ?? this.archived,
  );
  LocalBuilding copyWithCompanion(BuildingsCompanion data) {
    return LocalBuilding(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      landmark: data.landmark.present ? data.landmark.value : this.landmark,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalBuilding(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('landmark: $landmark, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    name,
    address,
    landmark,
    latitude,
    longitude,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalBuilding &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.name == this.name &&
          other.address == this.address &&
          other.landmark == this.landmark &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.archived == this.archived);
}

class BuildingsCompanion extends UpdateCompanion<LocalBuilding> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> name;
  final Value<String> address;
  final Value<String> landmark;
  final Value<String?> latitude;
  final Value<String?> longitude;
  final Value<bool> archived;
  final Value<int> rowid;
  const BuildingsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.landmark = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BuildingsCompanion.insert({
    required String id,
    required String organisationId,
    required String name,
    this.address = const Value.absent(),
    this.landmark = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       name = Value(name);
  static Insertable<LocalBuilding> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? name,
    Expression<String>? address,
    Expression<String>? landmark,
    Expression<String>? latitude,
    Expression<String>? longitude,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (landmark != null) 'landmark': landmark,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BuildingsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? name,
    Value<String>? address,
    Value<String>? landmark,
    Value<String?>? latitude,
    Value<String?>? longitude,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return BuildingsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      name: name ?? this.name,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      archived: archived ?? this.archived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (landmark.present) {
      map['landmark'] = Variable<String>(landmark.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<String>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<String>(longitude.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BuildingsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('landmark: $landmark, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FloorsTable extends Floors with TableInfo<$FloorsTable, LocalFloor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FloorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    buildingId,
    name,
    level,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'floors';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalFloor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buildingIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalFloor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalFloor(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
    );
  }

  @override
  $FloorsTable createAlias(String alias) {
    return $FloorsTable(attachedDatabase, alias);
  }
}

class LocalFloor extends DataClass implements Insertable<LocalFloor> {
  final String id;
  final String organisationId;
  final String buildingId;
  final String name;
  final int level;
  const LocalFloor({
    required this.id,
    required this.organisationId,
    required this.buildingId,
    required this.name,
    required this.level,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['building_id'] = Variable<String>(buildingId);
    map['name'] = Variable<String>(name);
    map['level'] = Variable<int>(level);
    return map;
  }

  FloorsCompanion toCompanion(bool nullToAbsent) {
    return FloorsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      buildingId: Value(buildingId),
      name: Value(name),
      level: Value(level),
    );
  }

  factory LocalFloor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalFloor(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      buildingId: serializer.fromJson<String>(json['buildingId']),
      name: serializer.fromJson<String>(json['name']),
      level: serializer.fromJson<int>(json['level']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'buildingId': serializer.toJson<String>(buildingId),
      'name': serializer.toJson<String>(name),
      'level': serializer.toJson<int>(level),
    };
  }

  LocalFloor copyWith({
    String? id,
    String? organisationId,
    String? buildingId,
    String? name,
    int? level,
  }) => LocalFloor(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    buildingId: buildingId ?? this.buildingId,
    name: name ?? this.name,
    level: level ?? this.level,
  );
  LocalFloor copyWithCompanion(FloorsCompanion data) {
    return LocalFloor(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      name: data.name.present ? data.name.value : this.name,
      level: data.level.present ? data.level.value : this.level,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalFloor(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('name: $name, ')
          ..write('level: $level')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, organisationId, buildingId, name, level);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalFloor &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.buildingId == this.buildingId &&
          other.name == this.name &&
          other.level == this.level);
}

class FloorsCompanion extends UpdateCompanion<LocalFloor> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> buildingId;
  final Value<String> name;
  final Value<int> level;
  final Value<int> rowid;
  const FloorsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.name = const Value.absent(),
    this.level = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FloorsCompanion.insert({
    required String id,
    required String organisationId,
    required String buildingId,
    required String name,
    required int level,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       buildingId = Value(buildingId),
       name = Value(name),
       level = Value(level);
  static Insertable<LocalFloor> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? buildingId,
    Expression<String>? name,
    Expression<int>? level,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (buildingId != null) 'building_id': buildingId,
      if (name != null) 'name': name,
      if (level != null) 'level': level,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FloorsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? buildingId,
    Value<String>? name,
    Value<int>? level,
    Value<int>? rowid,
  }) {
    return FloorsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      buildingId: buildingId ?? this.buildingId,
      name: name ?? this.name,
      level: level ?? this.level,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FloorsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('name: $name, ')
          ..write('level: $level, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UnitsTable extends Units with TableInfo<$UnitsTable, LocalUnit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UnitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floorIdMeta = const VerificationMeta(
    'floorId',
  );
  @override
  late final GeneratedColumn<String> floorId = GeneratedColumn<String>(
    'floor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitTypeMeta = const VerificationMeta(
    'unitType',
  );
  @override
  late final GeneratedColumn<String> unitType = GeneratedColumn<String>(
    'unit_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeM2Meta = const VerificationMeta('sizeM2');
  @override
  late final GeneratedColumn<String> sizeM2 = GeneratedColumn<String>(
    'size_m2',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bedroomsMeta = const VerificationMeta(
    'bedrooms',
  );
  @override
  late final GeneratedColumn<int> bedrooms = GeneratedColumn<int>(
    'bedrooms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bathroomsMeta = const VerificationMeta(
    'bathrooms',
  );
  @override
  late final GeneratedColumn<int> bathrooms = GeneratedColumn<int>(
    'bathrooms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _furnishedMeta = const VerificationMeta(
    'furnished',
  );
  @override
  late final GeneratedColumn<bool> furnished = GeneratedColumn<bool>(
    'furnished',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("furnished" IN (0, 1))',
    ),
  );
  static const VerificationMeta _privateBathroomMeta = const VerificationMeta(
    'privateBathroom',
  );
  @override
  late final GeneratedColumn<bool> privateBathroom = GeneratedColumn<bool>(
    'private_bathroom',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("private_bathroom" IN (0, 1))',
    ),
  );
  static const VerificationMeta _streetFacingMeta = const VerificationMeta(
    'streetFacing',
  );
  @override
  late final GeneratedColumn<bool> streetFacing = GeneratedColumn<bool>(
    'street_facing',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("street_facing" IN (0, 1))',
    ),
  );
  static const VerificationMeta _coveredMeta = const VerificationMeta(
    'covered',
  );
  @override
  late final GeneratedColumn<bool> covered = GeneratedColumn<bool>(
    'covered',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("covered" IN (0, 1))',
    ),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    buildingId,
    floorId,
    name,
    unitType,
    sizeM2,
    bedrooms,
    bathrooms,
    furnished,
    privateBathroom,
    streetFacing,
    covered,
    notes,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'units';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalUnit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buildingIdMeta);
    }
    if (data.containsKey('floor_id')) {
      context.handle(
        _floorIdMeta,
        floorId.isAcceptableOrUnknown(data['floor_id']!, _floorIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('unit_type')) {
      context.handle(
        _unitTypeMeta,
        unitType.isAcceptableOrUnknown(data['unit_type']!, _unitTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_unitTypeMeta);
    }
    if (data.containsKey('size_m2')) {
      context.handle(
        _sizeM2Meta,
        sizeM2.isAcceptableOrUnknown(data['size_m2']!, _sizeM2Meta),
      );
    }
    if (data.containsKey('bedrooms')) {
      context.handle(
        _bedroomsMeta,
        bedrooms.isAcceptableOrUnknown(data['bedrooms']!, _bedroomsMeta),
      );
    }
    if (data.containsKey('bathrooms')) {
      context.handle(
        _bathroomsMeta,
        bathrooms.isAcceptableOrUnknown(data['bathrooms']!, _bathroomsMeta),
      );
    }
    if (data.containsKey('furnished')) {
      context.handle(
        _furnishedMeta,
        furnished.isAcceptableOrUnknown(data['furnished']!, _furnishedMeta),
      );
    }
    if (data.containsKey('private_bathroom')) {
      context.handle(
        _privateBathroomMeta,
        privateBathroom.isAcceptableOrUnknown(
          data['private_bathroom']!,
          _privateBathroomMeta,
        ),
      );
    }
    if (data.containsKey('street_facing')) {
      context.handle(
        _streetFacingMeta,
        streetFacing.isAcceptableOrUnknown(
          data['street_facing']!,
          _streetFacingMeta,
        ),
      );
    }
    if (data.containsKey('covered')) {
      context.handle(
        _coveredMeta,
        covered.isAcceptableOrUnknown(data['covered']!, _coveredMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUnit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUnit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      )!,
      floorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}floor_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      unitType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_type'],
      )!,
      sizeM2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}size_m2'],
      ),
      bedrooms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bedrooms'],
      ),
      bathrooms: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bathrooms'],
      ),
      furnished: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}furnished'],
      ),
      privateBathroom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}private_bathroom'],
      ),
      streetFacing: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}street_facing'],
      ),
      covered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}covered'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $UnitsTable createAlias(String alias) {
    return $UnitsTable(attachedDatabase, alias);
  }
}

class LocalUnit extends DataClass implements Insertable<LocalUnit> {
  final String id;
  final String organisationId;
  final String buildingId;
  final String? floorId;
  final String name;
  final String unitType;
  final String? sizeM2;
  final int? bedrooms;
  final int? bathrooms;
  final bool? furnished;
  final bool? privateBathroom;
  final bool? streetFacing;
  final bool? covered;
  final String notes;
  final bool archived;
  const LocalUnit({
    required this.id,
    required this.organisationId,
    required this.buildingId,
    this.floorId,
    required this.name,
    required this.unitType,
    this.sizeM2,
    this.bedrooms,
    this.bathrooms,
    this.furnished,
    this.privateBathroom,
    this.streetFacing,
    this.covered,
    required this.notes,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['building_id'] = Variable<String>(buildingId);
    if (!nullToAbsent || floorId != null) {
      map['floor_id'] = Variable<String>(floorId);
    }
    map['name'] = Variable<String>(name);
    map['unit_type'] = Variable<String>(unitType);
    if (!nullToAbsent || sizeM2 != null) {
      map['size_m2'] = Variable<String>(sizeM2);
    }
    if (!nullToAbsent || bedrooms != null) {
      map['bedrooms'] = Variable<int>(bedrooms);
    }
    if (!nullToAbsent || bathrooms != null) {
      map['bathrooms'] = Variable<int>(bathrooms);
    }
    if (!nullToAbsent || furnished != null) {
      map['furnished'] = Variable<bool>(furnished);
    }
    if (!nullToAbsent || privateBathroom != null) {
      map['private_bathroom'] = Variable<bool>(privateBathroom);
    }
    if (!nullToAbsent || streetFacing != null) {
      map['street_facing'] = Variable<bool>(streetFacing);
    }
    if (!nullToAbsent || covered != null) {
      map['covered'] = Variable<bool>(covered);
    }
    map['notes'] = Variable<String>(notes);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  UnitsCompanion toCompanion(bool nullToAbsent) {
    return UnitsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      buildingId: Value(buildingId),
      floorId: floorId == null && nullToAbsent
          ? const Value.absent()
          : Value(floorId),
      name: Value(name),
      unitType: Value(unitType),
      sizeM2: sizeM2 == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeM2),
      bedrooms: bedrooms == null && nullToAbsent
          ? const Value.absent()
          : Value(bedrooms),
      bathrooms: bathrooms == null && nullToAbsent
          ? const Value.absent()
          : Value(bathrooms),
      furnished: furnished == null && nullToAbsent
          ? const Value.absent()
          : Value(furnished),
      privateBathroom: privateBathroom == null && nullToAbsent
          ? const Value.absent()
          : Value(privateBathroom),
      streetFacing: streetFacing == null && nullToAbsent
          ? const Value.absent()
          : Value(streetFacing),
      covered: covered == null && nullToAbsent
          ? const Value.absent()
          : Value(covered),
      notes: Value(notes),
      archived: Value(archived),
    );
  }

  factory LocalUnit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUnit(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      buildingId: serializer.fromJson<String>(json['buildingId']),
      floorId: serializer.fromJson<String?>(json['floorId']),
      name: serializer.fromJson<String>(json['name']),
      unitType: serializer.fromJson<String>(json['unitType']),
      sizeM2: serializer.fromJson<String?>(json['sizeM2']),
      bedrooms: serializer.fromJson<int?>(json['bedrooms']),
      bathrooms: serializer.fromJson<int?>(json['bathrooms']),
      furnished: serializer.fromJson<bool?>(json['furnished']),
      privateBathroom: serializer.fromJson<bool?>(json['privateBathroom']),
      streetFacing: serializer.fromJson<bool?>(json['streetFacing']),
      covered: serializer.fromJson<bool?>(json['covered']),
      notes: serializer.fromJson<String>(json['notes']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'buildingId': serializer.toJson<String>(buildingId),
      'floorId': serializer.toJson<String?>(floorId),
      'name': serializer.toJson<String>(name),
      'unitType': serializer.toJson<String>(unitType),
      'sizeM2': serializer.toJson<String?>(sizeM2),
      'bedrooms': serializer.toJson<int?>(bedrooms),
      'bathrooms': serializer.toJson<int?>(bathrooms),
      'furnished': serializer.toJson<bool?>(furnished),
      'privateBathroom': serializer.toJson<bool?>(privateBathroom),
      'streetFacing': serializer.toJson<bool?>(streetFacing),
      'covered': serializer.toJson<bool?>(covered),
      'notes': serializer.toJson<String>(notes),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  LocalUnit copyWith({
    String? id,
    String? organisationId,
    String? buildingId,
    Value<String?> floorId = const Value.absent(),
    String? name,
    String? unitType,
    Value<String?> sizeM2 = const Value.absent(),
    Value<int?> bedrooms = const Value.absent(),
    Value<int?> bathrooms = const Value.absent(),
    Value<bool?> furnished = const Value.absent(),
    Value<bool?> privateBathroom = const Value.absent(),
    Value<bool?> streetFacing = const Value.absent(),
    Value<bool?> covered = const Value.absent(),
    String? notes,
    bool? archived,
  }) => LocalUnit(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    buildingId: buildingId ?? this.buildingId,
    floorId: floorId.present ? floorId.value : this.floorId,
    name: name ?? this.name,
    unitType: unitType ?? this.unitType,
    sizeM2: sizeM2.present ? sizeM2.value : this.sizeM2,
    bedrooms: bedrooms.present ? bedrooms.value : this.bedrooms,
    bathrooms: bathrooms.present ? bathrooms.value : this.bathrooms,
    furnished: furnished.present ? furnished.value : this.furnished,
    privateBathroom: privateBathroom.present
        ? privateBathroom.value
        : this.privateBathroom,
    streetFacing: streetFacing.present ? streetFacing.value : this.streetFacing,
    covered: covered.present ? covered.value : this.covered,
    notes: notes ?? this.notes,
    archived: archived ?? this.archived,
  );
  LocalUnit copyWithCompanion(UnitsCompanion data) {
    return LocalUnit(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      floorId: data.floorId.present ? data.floorId.value : this.floorId,
      name: data.name.present ? data.name.value : this.name,
      unitType: data.unitType.present ? data.unitType.value : this.unitType,
      sizeM2: data.sizeM2.present ? data.sizeM2.value : this.sizeM2,
      bedrooms: data.bedrooms.present ? data.bedrooms.value : this.bedrooms,
      bathrooms: data.bathrooms.present ? data.bathrooms.value : this.bathrooms,
      furnished: data.furnished.present ? data.furnished.value : this.furnished,
      privateBathroom: data.privateBathroom.present
          ? data.privateBathroom.value
          : this.privateBathroom,
      streetFacing: data.streetFacing.present
          ? data.streetFacing.value
          : this.streetFacing,
      covered: data.covered.present ? data.covered.value : this.covered,
      notes: data.notes.present ? data.notes.value : this.notes,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUnit(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('floorId: $floorId, ')
          ..write('name: $name, ')
          ..write('unitType: $unitType, ')
          ..write('sizeM2: $sizeM2, ')
          ..write('bedrooms: $bedrooms, ')
          ..write('bathrooms: $bathrooms, ')
          ..write('furnished: $furnished, ')
          ..write('privateBathroom: $privateBathroom, ')
          ..write('streetFacing: $streetFacing, ')
          ..write('covered: $covered, ')
          ..write('notes: $notes, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    buildingId,
    floorId,
    name,
    unitType,
    sizeM2,
    bedrooms,
    bathrooms,
    furnished,
    privateBathroom,
    streetFacing,
    covered,
    notes,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUnit &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.buildingId == this.buildingId &&
          other.floorId == this.floorId &&
          other.name == this.name &&
          other.unitType == this.unitType &&
          other.sizeM2 == this.sizeM2 &&
          other.bedrooms == this.bedrooms &&
          other.bathrooms == this.bathrooms &&
          other.furnished == this.furnished &&
          other.privateBathroom == this.privateBathroom &&
          other.streetFacing == this.streetFacing &&
          other.covered == this.covered &&
          other.notes == this.notes &&
          other.archived == this.archived);
}

class UnitsCompanion extends UpdateCompanion<LocalUnit> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> buildingId;
  final Value<String?> floorId;
  final Value<String> name;
  final Value<String> unitType;
  final Value<String?> sizeM2;
  final Value<int?> bedrooms;
  final Value<int?> bathrooms;
  final Value<bool?> furnished;
  final Value<bool?> privateBathroom;
  final Value<bool?> streetFacing;
  final Value<bool?> covered;
  final Value<String> notes;
  final Value<bool> archived;
  final Value<int> rowid;
  const UnitsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.floorId = const Value.absent(),
    this.name = const Value.absent(),
    this.unitType = const Value.absent(),
    this.sizeM2 = const Value.absent(),
    this.bedrooms = const Value.absent(),
    this.bathrooms = const Value.absent(),
    this.furnished = const Value.absent(),
    this.privateBathroom = const Value.absent(),
    this.streetFacing = const Value.absent(),
    this.covered = const Value.absent(),
    this.notes = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UnitsCompanion.insert({
    required String id,
    required String organisationId,
    required String buildingId,
    this.floorId = const Value.absent(),
    required String name,
    required String unitType,
    this.sizeM2 = const Value.absent(),
    this.bedrooms = const Value.absent(),
    this.bathrooms = const Value.absent(),
    this.furnished = const Value.absent(),
    this.privateBathroom = const Value.absent(),
    this.streetFacing = const Value.absent(),
    this.covered = const Value.absent(),
    this.notes = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       buildingId = Value(buildingId),
       name = Value(name),
       unitType = Value(unitType);
  static Insertable<LocalUnit> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? buildingId,
    Expression<String>? floorId,
    Expression<String>? name,
    Expression<String>? unitType,
    Expression<String>? sizeM2,
    Expression<int>? bedrooms,
    Expression<int>? bathrooms,
    Expression<bool>? furnished,
    Expression<bool>? privateBathroom,
    Expression<bool>? streetFacing,
    Expression<bool>? covered,
    Expression<String>? notes,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (buildingId != null) 'building_id': buildingId,
      if (floorId != null) 'floor_id': floorId,
      if (name != null) 'name': name,
      if (unitType != null) 'unit_type': unitType,
      if (sizeM2 != null) 'size_m2': sizeM2,
      if (bedrooms != null) 'bedrooms': bedrooms,
      if (bathrooms != null) 'bathrooms': bathrooms,
      if (furnished != null) 'furnished': furnished,
      if (privateBathroom != null) 'private_bathroom': privateBathroom,
      if (streetFacing != null) 'street_facing': streetFacing,
      if (covered != null) 'covered': covered,
      if (notes != null) 'notes': notes,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UnitsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? buildingId,
    Value<String?>? floorId,
    Value<String>? name,
    Value<String>? unitType,
    Value<String?>? sizeM2,
    Value<int?>? bedrooms,
    Value<int?>? bathrooms,
    Value<bool?>? furnished,
    Value<bool?>? privateBathroom,
    Value<bool?>? streetFacing,
    Value<bool?>? covered,
    Value<String>? notes,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return UnitsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      buildingId: buildingId ?? this.buildingId,
      floorId: floorId ?? this.floorId,
      name: name ?? this.name,
      unitType: unitType ?? this.unitType,
      sizeM2: sizeM2 ?? this.sizeM2,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      furnished: furnished ?? this.furnished,
      privateBathroom: privateBathroom ?? this.privateBathroom,
      streetFacing: streetFacing ?? this.streetFacing,
      covered: covered ?? this.covered,
      notes: notes ?? this.notes,
      archived: archived ?? this.archived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (floorId.present) {
      map['floor_id'] = Variable<String>(floorId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (unitType.present) {
      map['unit_type'] = Variable<String>(unitType.value);
    }
    if (sizeM2.present) {
      map['size_m2'] = Variable<String>(sizeM2.value);
    }
    if (bedrooms.present) {
      map['bedrooms'] = Variable<int>(bedrooms.value);
    }
    if (bathrooms.present) {
      map['bathrooms'] = Variable<int>(bathrooms.value);
    }
    if (furnished.present) {
      map['furnished'] = Variable<bool>(furnished.value);
    }
    if (privateBathroom.present) {
      map['private_bathroom'] = Variable<bool>(privateBathroom.value);
    }
    if (streetFacing.present) {
      map['street_facing'] = Variable<bool>(streetFacing.value);
    }
    if (covered.present) {
      map['covered'] = Variable<bool>(covered.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UnitsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('floorId: $floorId, ')
          ..write('name: $name, ')
          ..write('unitType: $unitType, ')
          ..write('sizeM2: $sizeM2, ')
          ..write('bedrooms: $bedrooms, ')
          ..write('bathrooms: $bathrooms, ')
          ..write('furnished: $furnished, ')
          ..write('privateBathroom: $privateBathroom, ')
          ..write('streetFacing: $streetFacing, ')
          ..write('covered: $covered, ')
          ..write('notes: $notes, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PropertyPhotosTable extends PropertyPhotos
    with TableInfo<$PropertyPhotosTable, LocalPropertyPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PropertyPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    buildingId,
    unitId,
    width,
    height,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'property_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPropertyPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPropertyPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPropertyPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      ),
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $PropertyPhotosTable createAlias(String alias) {
    return $PropertyPhotosTable(attachedDatabase, alias);
  }
}

class LocalPropertyPhoto extends DataClass
    implements Insertable<LocalPropertyPhoto> {
  final String id;
  final String organisationId;
  final String? buildingId;
  final String? unitId;
  final int width;
  final int height;
  final int position;
  const LocalPropertyPhoto({
    required this.id,
    required this.organisationId,
    this.buildingId,
    this.unitId,
    required this.width,
    required this.height,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    if (!nullToAbsent || buildingId != null) {
      map['building_id'] = Variable<String>(buildingId);
    }
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['position'] = Variable<int>(position);
    return map;
  }

  PropertyPhotosCompanion toCompanion(bool nullToAbsent) {
    return PropertyPhotosCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      buildingId: buildingId == null && nullToAbsent
          ? const Value.absent()
          : Value(buildingId),
      unitId: unitId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitId),
      width: Value(width),
      height: Value(height),
      position: Value(position),
    );
  }

  factory LocalPropertyPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPropertyPhoto(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      buildingId: serializer.fromJson<String?>(json['buildingId']),
      unitId: serializer.fromJson<String?>(json['unitId']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'buildingId': serializer.toJson<String?>(buildingId),
      'unitId': serializer.toJson<String?>(unitId),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'position': serializer.toJson<int>(position),
    };
  }

  LocalPropertyPhoto copyWith({
    String? id,
    String? organisationId,
    Value<String?> buildingId = const Value.absent(),
    Value<String?> unitId = const Value.absent(),
    int? width,
    int? height,
    int? position,
  }) => LocalPropertyPhoto(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    buildingId: buildingId.present ? buildingId.value : this.buildingId,
    unitId: unitId.present ? unitId.value : this.unitId,
    width: width ?? this.width,
    height: height ?? this.height,
    position: position ?? this.position,
  );
  LocalPropertyPhoto copyWithCompanion(PropertyPhotosCompanion data) {
    return LocalPropertyPhoto(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPropertyPhoto(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('unitId: $unitId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    buildingId,
    unitId,
    width,
    height,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPropertyPhoto &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.buildingId == this.buildingId &&
          other.unitId == this.unitId &&
          other.width == this.width &&
          other.height == this.height &&
          other.position == this.position);
}

class PropertyPhotosCompanion extends UpdateCompanion<LocalPropertyPhoto> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String?> buildingId;
  final Value<String?> unitId;
  final Value<int> width;
  final Value<int> height;
  final Value<int> position;
  final Value<int> rowid;
  const PropertyPhotosCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PropertyPhotosCompanion.insert({
    required String id,
    required String organisationId,
    this.buildingId = const Value.absent(),
    this.unitId = const Value.absent(),
    required int width,
    required int height,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       width = Value(width),
       height = Value(height),
       position = Value(position);
  static Insertable<LocalPropertyPhoto> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? buildingId,
    Expression<String>? unitId,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (buildingId != null) 'building_id': buildingId,
      if (unitId != null) 'unit_id': unitId,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PropertyPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String?>? buildingId,
    Value<String?>? unitId,
    Value<int>? width,
    Value<int>? height,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return PropertyPhotosCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      buildingId: buildingId ?? this.buildingId,
      unitId: unitId ?? this.unitId,
      width: width ?? this.width,
      height: height ?? this.height,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PropertyPhotosCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('unitId: $unitId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReplacedIdsTable extends ReplacedIds
    with TableInfo<$ReplacedIdsTable, ReplacedId> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReplacedIdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _temporaryIdMeta = const VerificationMeta(
    'temporaryId',
  );
  @override
  late final GeneratedColumn<String> temporaryId = GeneratedColumn<String>(
    'temporary_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _realIdMeta = const VerificationMeta('realId');
  @override
  late final GeneratedColumn<String> realId = GeneratedColumn<String>(
    'real_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [temporaryId, realId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'replaced_ids';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReplacedId> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('temporary_id')) {
      context.handle(
        _temporaryIdMeta,
        temporaryId.isAcceptableOrUnknown(
          data['temporary_id']!,
          _temporaryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_temporaryIdMeta);
    }
    if (data.containsKey('real_id')) {
      context.handle(
        _realIdMeta,
        realId.isAcceptableOrUnknown(data['real_id']!, _realIdMeta),
      );
    } else if (isInserting) {
      context.missing(_realIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {temporaryId};
  @override
  ReplacedId map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReplacedId(
      temporaryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temporary_id'],
      )!,
      realId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}real_id'],
      )!,
    );
  }

  @override
  $ReplacedIdsTable createAlias(String alias) {
    return $ReplacedIdsTable(attachedDatabase, alias);
  }
}

class ReplacedId extends DataClass implements Insertable<ReplacedId> {
  final String temporaryId;
  final String realId;
  const ReplacedId({required this.temporaryId, required this.realId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['temporary_id'] = Variable<String>(temporaryId);
    map['real_id'] = Variable<String>(realId);
    return map;
  }

  ReplacedIdsCompanion toCompanion(bool nullToAbsent) {
    return ReplacedIdsCompanion(
      temporaryId: Value(temporaryId),
      realId: Value(realId),
    );
  }

  factory ReplacedId.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReplacedId(
      temporaryId: serializer.fromJson<String>(json['temporaryId']),
      realId: serializer.fromJson<String>(json['realId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'temporaryId': serializer.toJson<String>(temporaryId),
      'realId': serializer.toJson<String>(realId),
    };
  }

  ReplacedId copyWith({String? temporaryId, String? realId}) => ReplacedId(
    temporaryId: temporaryId ?? this.temporaryId,
    realId: realId ?? this.realId,
  );
  ReplacedId copyWithCompanion(ReplacedIdsCompanion data) {
    return ReplacedId(
      temporaryId: data.temporaryId.present
          ? data.temporaryId.value
          : this.temporaryId,
      realId: data.realId.present ? data.realId.value : this.realId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReplacedId(')
          ..write('temporaryId: $temporaryId, ')
          ..write('realId: $realId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(temporaryId, realId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReplacedId &&
          other.temporaryId == this.temporaryId &&
          other.realId == this.realId);
}

class ReplacedIdsCompanion extends UpdateCompanion<ReplacedId> {
  final Value<String> temporaryId;
  final Value<String> realId;
  final Value<int> rowid;
  const ReplacedIdsCompanion({
    this.temporaryId = const Value.absent(),
    this.realId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReplacedIdsCompanion.insert({
    required String temporaryId,
    required String realId,
    this.rowid = const Value.absent(),
  }) : temporaryId = Value(temporaryId),
       realId = Value(realId);
  static Insertable<ReplacedId> custom({
    Expression<String>? temporaryId,
    Expression<String>? realId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (temporaryId != null) 'temporary_id': temporaryId,
      if (realId != null) 'real_id': realId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReplacedIdsCompanion copyWith({
    Value<String>? temporaryId,
    Value<String>? realId,
    Value<int>? rowid,
  }) {
    return ReplacedIdsCompanion(
      temporaryId: temporaryId ?? this.temporaryId,
      realId: realId ?? this.realId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (temporaryId.present) {
      map['temporary_id'] = Variable<String>(temporaryId.value);
    }
    if (realId.present) {
      map['real_id'] = Variable<String>(realId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReplacedIdsCompanion(')
          ..write('temporaryId: $temporaryId, ')
          ..write('realId: $realId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TenantsTable extends Tenants with TableInfo<$TenantsTable, LocalTenant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TenantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _linkedMeta = const VerificationMeta('linked');
  @override
  late final GeneratedColumn<bool> linked = GeneratedColumn<bool>(
    'linked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("linked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _currentUnitIdMeta = const VerificationMeta(
    'currentUnitId',
  );
  @override
  late final GeneratedColumn<String> currentUnitId = GeneratedColumn<String>(
    'current_unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    fullName,
    phone,
    email,
    notes,
    linked,
    currentUnitId,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tenants';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTenant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('linked')) {
      context.handle(
        _linkedMeta,
        linked.isAcceptableOrUnknown(data['linked']!, _linkedMeta),
      );
    }
    if (data.containsKey('current_unit_id')) {
      context.handle(
        _currentUnitIdMeta,
        currentUnitId.isAcceptableOrUnknown(
          data['current_unit_id']!,
          _currentUnitIdMeta,
        ),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTenant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTenant(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      linked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}linked'],
      )!,
      currentUnitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}current_unit_id'],
      ),
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $TenantsTable createAlias(String alias) {
    return $TenantsTable(attachedDatabase, alias);
  }
}

class LocalTenant extends DataClass implements Insertable<LocalTenant> {
  final String id;
  final String organisationId;
  final String fullName;
  final String? phone;
  final String? email;
  final String notes;
  final bool linked;
  final String? currentUnitId;
  final bool archived;
  const LocalTenant({
    required this.id,
    required this.organisationId,
    required this.fullName,
    this.phone,
    this.email,
    required this.notes,
    required this.linked,
    this.currentUnitId,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['full_name'] = Variable<String>(fullName);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['notes'] = Variable<String>(notes);
    map['linked'] = Variable<bool>(linked);
    if (!nullToAbsent || currentUnitId != null) {
      map['current_unit_id'] = Variable<String>(currentUnitId);
    }
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  TenantsCompanion toCompanion(bool nullToAbsent) {
    return TenantsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      fullName: Value(fullName),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      notes: Value(notes),
      linked: Value(linked),
      currentUnitId: currentUnitId == null && nullToAbsent
          ? const Value.absent()
          : Value(currentUnitId),
      archived: Value(archived),
    );
  }

  factory LocalTenant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTenant(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone: serializer.fromJson<String?>(json['phone']),
      email: serializer.fromJson<String?>(json['email']),
      notes: serializer.fromJson<String>(json['notes']),
      linked: serializer.fromJson<bool>(json['linked']),
      currentUnitId: serializer.fromJson<String?>(json['currentUnitId']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'fullName': serializer.toJson<String>(fullName),
      'phone': serializer.toJson<String?>(phone),
      'email': serializer.toJson<String?>(email),
      'notes': serializer.toJson<String>(notes),
      'linked': serializer.toJson<bool>(linked),
      'currentUnitId': serializer.toJson<String?>(currentUnitId),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  LocalTenant copyWith({
    String? id,
    String? organisationId,
    String? fullName,
    Value<String?> phone = const Value.absent(),
    Value<String?> email = const Value.absent(),
    String? notes,
    bool? linked,
    Value<String?> currentUnitId = const Value.absent(),
    bool? archived,
  }) => LocalTenant(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    fullName: fullName ?? this.fullName,
    phone: phone.present ? phone.value : this.phone,
    email: email.present ? email.value : this.email,
    notes: notes ?? this.notes,
    linked: linked ?? this.linked,
    currentUnitId: currentUnitId.present
        ? currentUnitId.value
        : this.currentUnitId,
    archived: archived ?? this.archived,
  );
  LocalTenant copyWithCompanion(TenantsCompanion data) {
    return LocalTenant(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone: data.phone.present ? data.phone.value : this.phone,
      email: data.email.present ? data.email.value : this.email,
      notes: data.notes.present ? data.notes.value : this.notes,
      linked: data.linked.present ? data.linked.value : this.linked,
      currentUnitId: data.currentUnitId.present
          ? data.currentUnitId.value
          : this.currentUnitId,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTenant(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('notes: $notes, ')
          ..write('linked: $linked, ')
          ..write('currentUnitId: $currentUnitId, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    fullName,
    phone,
    email,
    notes,
    linked,
    currentUnitId,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTenant &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.fullName == this.fullName &&
          other.phone == this.phone &&
          other.email == this.email &&
          other.notes == this.notes &&
          other.linked == this.linked &&
          other.currentUnitId == this.currentUnitId &&
          other.archived == this.archived);
}

class TenantsCompanion extends UpdateCompanion<LocalTenant> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> fullName;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String> notes;
  final Value<bool> linked;
  final Value<String?> currentUnitId;
  final Value<bool> archived;
  final Value<int> rowid;
  const TenantsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.notes = const Value.absent(),
    this.linked = const Value.absent(),
    this.currentUnitId = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TenantsCompanion.insert({
    required String id,
    required String organisationId,
    required String fullName,
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.notes = const Value.absent(),
    this.linked = const Value.absent(),
    this.currentUnitId = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       fullName = Value(fullName);
  static Insertable<LocalTenant> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? fullName,
    Expression<String>? phone,
    Expression<String>? email,
    Expression<String>? notes,
    Expression<bool>? linked,
    Expression<String>? currentUnitId,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (fullName != null) 'full_name': fullName,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (notes != null) 'notes': notes,
      if (linked != null) 'linked': linked,
      if (currentUnitId != null) 'current_unit_id': currentUnitId,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TenantsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? fullName,
    Value<String?>? phone,
    Value<String?>? email,
    Value<String>? notes,
    Value<bool>? linked,
    Value<String?>? currentUnitId,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return TenantsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      notes: notes ?? this.notes,
      linked: linked ?? this.linked,
      currentUnitId: currentUnitId ?? this.currentUnitId,
      archived: archived ?? this.archived,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (linked.present) {
      map['linked'] = Variable<bool>(linked.value);
    }
    if (currentUnitId.present) {
      map['current_unit_id'] = Variable<String>(currentUnitId.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TenantsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('fullName: $fullName, ')
          ..write('phone: $phone, ')
          ..write('email: $email, ')
          ..write('notes: $notes, ')
          ..write('linked: $linked, ')
          ..write('currentUnitId: $currentUnitId, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LeasesTable extends Leases with TableInfo<$LeasesTable, LocalLease> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LeasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenantIdMeta = const VerificationMeta(
    'tenantId',
  );
  @override
  late final GeneratedColumn<String> tenantId = GeneratedColumn<String>(
    'tenant_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rentAmountMeta = const VerificationMeta(
    'rentAmount',
  );
  @override
  late final GeneratedColumn<String> rentAmount = GeneratedColumn<String>(
    'rent_amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rentCurrencyMeta = const VerificationMeta(
    'rentCurrency',
  );
  @override
  late final GeneratedColumn<String> rentCurrency = GeneratedColumn<String>(
    'rent_currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rentPeriodMonthsMeta = const VerificationMeta(
    'rentPeriodMonths',
  );
  @override
  late final GeneratedColumn<int> rentPeriodMonths = GeneratedColumn<int>(
    'rent_period_months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _depositAmountMeta = const VerificationMeta(
    'depositAmount',
  );
  @override
  late final GeneratedColumn<String> depositAmount = GeneratedColumn<String>(
    'deposit_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _depositCurrencyMeta = const VerificationMeta(
    'depositCurrency',
  );
  @override
  late final GeneratedColumn<String> depositCurrency = GeneratedColumn<String>(
    'deposit_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noticeDaysMeta = const VerificationMeta(
    'noticeDays',
  );
  @override
  late final GeneratedColumn<int> noticeDays = GeneratedColumn<int>(
    'notice_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lateFeeKindMeta = const VerificationMeta(
    'lateFeeKind',
  );
  @override
  late final GeneratedColumn<String> lateFeeKind = GeneratedColumn<String>(
    'late_fee_kind',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lateFeeAmountMeta = const VerificationMeta(
    'lateFeeAmount',
  );
  @override
  late final GeneratedColumn<String> lateFeeAmount = GeneratedColumn<String>(
    'late_fee_amount',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lateFeeCurrencyMeta = const VerificationMeta(
    'lateFeeCurrency',
  );
  @override
  late final GeneratedColumn<String> lateFeeCurrency = GeneratedColumn<String>(
    'late_fee_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lateFeePercentMeta = const VerificationMeta(
    'lateFeePercent',
  );
  @override
  late final GeneratedColumn<String> lateFeePercent = GeneratedColumn<String>(
    'late_fee_percent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lateFeeGraceDaysMeta = const VerificationMeta(
    'lateFeeGraceDays',
  );
  @override
  late final GeneratedColumn<int> lateFeeGraceDays = GeneratedColumn<int>(
    'late_fee_grace_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingStartsOnMeta = const VerificationMeta(
    'billingStartsOn',
  );
  @override
  late final GeneratedColumn<String> billingStartsOn = GeneratedColumn<String>(
    'billing_starts_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endedOnMeta = const VerificationMeta(
    'endedOn',
  );
  @override
  late final GeneratedColumn<String> endedOn = GeneratedColumn<String>(
    'ended_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acknowledgedMeta = const VerificationMeta(
    'acknowledged',
  );
  @override
  late final GeneratedColumn<bool> acknowledged = GeneratedColumn<bool>(
    'acknowledged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("acknowledged" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    unitId,
    tenantId,
    startDate,
    endDate,
    rentAmount,
    rentCurrency,
    rentPeriodMonths,
    dueDay,
    depositAmount,
    depositCurrency,
    noticeDays,
    lateFeeKind,
    lateFeeAmount,
    lateFeeCurrency,
    lateFeePercent,
    lateFeeGraceDays,
    billingStartsOn,
    endedOn,
    acknowledged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'leases';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalLease> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_unitIdMeta);
    }
    if (data.containsKey('tenant_id')) {
      context.handle(
        _tenantIdMeta,
        tenantId.isAcceptableOrUnknown(data['tenant_id']!, _tenantIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tenantIdMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('rent_amount')) {
      context.handle(
        _rentAmountMeta,
        rentAmount.isAcceptableOrUnknown(data['rent_amount']!, _rentAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_rentAmountMeta);
    }
    if (data.containsKey('rent_currency')) {
      context.handle(
        _rentCurrencyMeta,
        rentCurrency.isAcceptableOrUnknown(
          data['rent_currency']!,
          _rentCurrencyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rentCurrencyMeta);
    }
    if (data.containsKey('rent_period_months')) {
      context.handle(
        _rentPeriodMonthsMeta,
        rentPeriodMonths.isAcceptableOrUnknown(
          data['rent_period_months']!,
          _rentPeriodMonthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rentPeriodMonthsMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('deposit_amount')) {
      context.handle(
        _depositAmountMeta,
        depositAmount.isAcceptableOrUnknown(
          data['deposit_amount']!,
          _depositAmountMeta,
        ),
      );
    }
    if (data.containsKey('deposit_currency')) {
      context.handle(
        _depositCurrencyMeta,
        depositCurrency.isAcceptableOrUnknown(
          data['deposit_currency']!,
          _depositCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('notice_days')) {
      context.handle(
        _noticeDaysMeta,
        noticeDays.isAcceptableOrUnknown(data['notice_days']!, _noticeDaysMeta),
      );
    }
    if (data.containsKey('late_fee_kind')) {
      context.handle(
        _lateFeeKindMeta,
        lateFeeKind.isAcceptableOrUnknown(
          data['late_fee_kind']!,
          _lateFeeKindMeta,
        ),
      );
    }
    if (data.containsKey('late_fee_amount')) {
      context.handle(
        _lateFeeAmountMeta,
        lateFeeAmount.isAcceptableOrUnknown(
          data['late_fee_amount']!,
          _lateFeeAmountMeta,
        ),
      );
    }
    if (data.containsKey('late_fee_currency')) {
      context.handle(
        _lateFeeCurrencyMeta,
        lateFeeCurrency.isAcceptableOrUnknown(
          data['late_fee_currency']!,
          _lateFeeCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('late_fee_percent')) {
      context.handle(
        _lateFeePercentMeta,
        lateFeePercent.isAcceptableOrUnknown(
          data['late_fee_percent']!,
          _lateFeePercentMeta,
        ),
      );
    }
    if (data.containsKey('late_fee_grace_days')) {
      context.handle(
        _lateFeeGraceDaysMeta,
        lateFeeGraceDays.isAcceptableOrUnknown(
          data['late_fee_grace_days']!,
          _lateFeeGraceDaysMeta,
        ),
      );
    }
    if (data.containsKey('billing_starts_on')) {
      context.handle(
        _billingStartsOnMeta,
        billingStartsOn.isAcceptableOrUnknown(
          data['billing_starts_on']!,
          _billingStartsOnMeta,
        ),
      );
    }
    if (data.containsKey('ended_on')) {
      context.handle(
        _endedOnMeta,
        endedOn.isAcceptableOrUnknown(data['ended_on']!, _endedOnMeta),
      );
    }
    if (data.containsKey('acknowledged')) {
      context.handle(
        _acknowledgedMeta,
        acknowledged.isAcceptableOrUnknown(
          data['acknowledged']!,
          _acknowledgedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalLease map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalLease(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      )!,
      tenantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tenant_id'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      rentAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rent_amount'],
      )!,
      rentCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rent_currency'],
      )!,
      rentPeriodMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rent_period_months'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      depositAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deposit_amount'],
      ),
      depositCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deposit_currency'],
      ),
      noticeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notice_days'],
      ),
      lateFeeKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}late_fee_kind'],
      ),
      lateFeeAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}late_fee_amount'],
      ),
      lateFeeCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}late_fee_currency'],
      ),
      lateFeePercent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}late_fee_percent'],
      ),
      lateFeeGraceDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}late_fee_grace_days'],
      ),
      billingStartsOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_starts_on'],
      ),
      endedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ended_on'],
      ),
      acknowledged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}acknowledged'],
      )!,
    );
  }

  @override
  $LeasesTable createAlias(String alias) {
    return $LeasesTable(attachedDatabase, alias);
  }
}

class LocalLease extends DataClass implements Insertable<LocalLease> {
  final String id;
  final String organisationId;
  final String unitId;
  final String tenantId;
  final String startDate;
  final String? endDate;
  final String rentAmount;
  final String rentCurrency;
  final int rentPeriodMonths;
  final int dueDay;
  final String? depositAmount;
  final String? depositCurrency;
  final int? noticeDays;

  /// Optional late fee (version 7): "fixed" with an amount, or "percent" of
  /// what is unpaid; null or empty for none.
  final String? lateFeeKind;
  final String? lateFeeAmount;
  final String? lateFeeCurrency;
  final String? lateFeePercent;
  final int? lateFeeGraceDays;

  /// The first day rent is charged, set by the server (version 7).
  final String? billingStartsOn;
  final String? endedOn;
  final bool acknowledged;
  const LocalLease({
    required this.id,
    required this.organisationId,
    required this.unitId,
    required this.tenantId,
    required this.startDate,
    this.endDate,
    required this.rentAmount,
    required this.rentCurrency,
    required this.rentPeriodMonths,
    required this.dueDay,
    this.depositAmount,
    this.depositCurrency,
    this.noticeDays,
    this.lateFeeKind,
    this.lateFeeAmount,
    this.lateFeeCurrency,
    this.lateFeePercent,
    this.lateFeeGraceDays,
    this.billingStartsOn,
    this.endedOn,
    required this.acknowledged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['unit_id'] = Variable<String>(unitId);
    map['tenant_id'] = Variable<String>(tenantId);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    map['rent_amount'] = Variable<String>(rentAmount);
    map['rent_currency'] = Variable<String>(rentCurrency);
    map['rent_period_months'] = Variable<int>(rentPeriodMonths);
    map['due_day'] = Variable<int>(dueDay);
    if (!nullToAbsent || depositAmount != null) {
      map['deposit_amount'] = Variable<String>(depositAmount);
    }
    if (!nullToAbsent || depositCurrency != null) {
      map['deposit_currency'] = Variable<String>(depositCurrency);
    }
    if (!nullToAbsent || noticeDays != null) {
      map['notice_days'] = Variable<int>(noticeDays);
    }
    if (!nullToAbsent || lateFeeKind != null) {
      map['late_fee_kind'] = Variable<String>(lateFeeKind);
    }
    if (!nullToAbsent || lateFeeAmount != null) {
      map['late_fee_amount'] = Variable<String>(lateFeeAmount);
    }
    if (!nullToAbsent || lateFeeCurrency != null) {
      map['late_fee_currency'] = Variable<String>(lateFeeCurrency);
    }
    if (!nullToAbsent || lateFeePercent != null) {
      map['late_fee_percent'] = Variable<String>(lateFeePercent);
    }
    if (!nullToAbsent || lateFeeGraceDays != null) {
      map['late_fee_grace_days'] = Variable<int>(lateFeeGraceDays);
    }
    if (!nullToAbsent || billingStartsOn != null) {
      map['billing_starts_on'] = Variable<String>(billingStartsOn);
    }
    if (!nullToAbsent || endedOn != null) {
      map['ended_on'] = Variable<String>(endedOn);
    }
    map['acknowledged'] = Variable<bool>(acknowledged);
    return map;
  }

  LeasesCompanion toCompanion(bool nullToAbsent) {
    return LeasesCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      unitId: Value(unitId),
      tenantId: Value(tenantId),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      rentAmount: Value(rentAmount),
      rentCurrency: Value(rentCurrency),
      rentPeriodMonths: Value(rentPeriodMonths),
      dueDay: Value(dueDay),
      depositAmount: depositAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(depositAmount),
      depositCurrency: depositCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(depositCurrency),
      noticeDays: noticeDays == null && nullToAbsent
          ? const Value.absent()
          : Value(noticeDays),
      lateFeeKind: lateFeeKind == null && nullToAbsent
          ? const Value.absent()
          : Value(lateFeeKind),
      lateFeeAmount: lateFeeAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(lateFeeAmount),
      lateFeeCurrency: lateFeeCurrency == null && nullToAbsent
          ? const Value.absent()
          : Value(lateFeeCurrency),
      lateFeePercent: lateFeePercent == null && nullToAbsent
          ? const Value.absent()
          : Value(lateFeePercent),
      lateFeeGraceDays: lateFeeGraceDays == null && nullToAbsent
          ? const Value.absent()
          : Value(lateFeeGraceDays),
      billingStartsOn: billingStartsOn == null && nullToAbsent
          ? const Value.absent()
          : Value(billingStartsOn),
      endedOn: endedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(endedOn),
      acknowledged: Value(acknowledged),
    );
  }

  factory LocalLease.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalLease(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      unitId: serializer.fromJson<String>(json['unitId']),
      tenantId: serializer.fromJson<String>(json['tenantId']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      rentAmount: serializer.fromJson<String>(json['rentAmount']),
      rentCurrency: serializer.fromJson<String>(json['rentCurrency']),
      rentPeriodMonths: serializer.fromJson<int>(json['rentPeriodMonths']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      depositAmount: serializer.fromJson<String?>(json['depositAmount']),
      depositCurrency: serializer.fromJson<String?>(json['depositCurrency']),
      noticeDays: serializer.fromJson<int?>(json['noticeDays']),
      lateFeeKind: serializer.fromJson<String?>(json['lateFeeKind']),
      lateFeeAmount: serializer.fromJson<String?>(json['lateFeeAmount']),
      lateFeeCurrency: serializer.fromJson<String?>(json['lateFeeCurrency']),
      lateFeePercent: serializer.fromJson<String?>(json['lateFeePercent']),
      lateFeeGraceDays: serializer.fromJson<int?>(json['lateFeeGraceDays']),
      billingStartsOn: serializer.fromJson<String?>(json['billingStartsOn']),
      endedOn: serializer.fromJson<String?>(json['endedOn']),
      acknowledged: serializer.fromJson<bool>(json['acknowledged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'unitId': serializer.toJson<String>(unitId),
      'tenantId': serializer.toJson<String>(tenantId),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'rentAmount': serializer.toJson<String>(rentAmount),
      'rentCurrency': serializer.toJson<String>(rentCurrency),
      'rentPeriodMonths': serializer.toJson<int>(rentPeriodMonths),
      'dueDay': serializer.toJson<int>(dueDay),
      'depositAmount': serializer.toJson<String?>(depositAmount),
      'depositCurrency': serializer.toJson<String?>(depositCurrency),
      'noticeDays': serializer.toJson<int?>(noticeDays),
      'lateFeeKind': serializer.toJson<String?>(lateFeeKind),
      'lateFeeAmount': serializer.toJson<String?>(lateFeeAmount),
      'lateFeeCurrency': serializer.toJson<String?>(lateFeeCurrency),
      'lateFeePercent': serializer.toJson<String?>(lateFeePercent),
      'lateFeeGraceDays': serializer.toJson<int?>(lateFeeGraceDays),
      'billingStartsOn': serializer.toJson<String?>(billingStartsOn),
      'endedOn': serializer.toJson<String?>(endedOn),
      'acknowledged': serializer.toJson<bool>(acknowledged),
    };
  }

  LocalLease copyWith({
    String? id,
    String? organisationId,
    String? unitId,
    String? tenantId,
    String? startDate,
    Value<String?> endDate = const Value.absent(),
    String? rentAmount,
    String? rentCurrency,
    int? rentPeriodMonths,
    int? dueDay,
    Value<String?> depositAmount = const Value.absent(),
    Value<String?> depositCurrency = const Value.absent(),
    Value<int?> noticeDays = const Value.absent(),
    Value<String?> lateFeeKind = const Value.absent(),
    Value<String?> lateFeeAmount = const Value.absent(),
    Value<String?> lateFeeCurrency = const Value.absent(),
    Value<String?> lateFeePercent = const Value.absent(),
    Value<int?> lateFeeGraceDays = const Value.absent(),
    Value<String?> billingStartsOn = const Value.absent(),
    Value<String?> endedOn = const Value.absent(),
    bool? acknowledged,
  }) => LocalLease(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    unitId: unitId ?? this.unitId,
    tenantId: tenantId ?? this.tenantId,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    rentAmount: rentAmount ?? this.rentAmount,
    rentCurrency: rentCurrency ?? this.rentCurrency,
    rentPeriodMonths: rentPeriodMonths ?? this.rentPeriodMonths,
    dueDay: dueDay ?? this.dueDay,
    depositAmount: depositAmount.present
        ? depositAmount.value
        : this.depositAmount,
    depositCurrency: depositCurrency.present
        ? depositCurrency.value
        : this.depositCurrency,
    noticeDays: noticeDays.present ? noticeDays.value : this.noticeDays,
    lateFeeKind: lateFeeKind.present ? lateFeeKind.value : this.lateFeeKind,
    lateFeeAmount: lateFeeAmount.present
        ? lateFeeAmount.value
        : this.lateFeeAmount,
    lateFeeCurrency: lateFeeCurrency.present
        ? lateFeeCurrency.value
        : this.lateFeeCurrency,
    lateFeePercent: lateFeePercent.present
        ? lateFeePercent.value
        : this.lateFeePercent,
    lateFeeGraceDays: lateFeeGraceDays.present
        ? lateFeeGraceDays.value
        : this.lateFeeGraceDays,
    billingStartsOn: billingStartsOn.present
        ? billingStartsOn.value
        : this.billingStartsOn,
    endedOn: endedOn.present ? endedOn.value : this.endedOn,
    acknowledged: acknowledged ?? this.acknowledged,
  );
  LocalLease copyWithCompanion(LeasesCompanion data) {
    return LocalLease(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      tenantId: data.tenantId.present ? data.tenantId.value : this.tenantId,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      rentAmount: data.rentAmount.present
          ? data.rentAmount.value
          : this.rentAmount,
      rentCurrency: data.rentCurrency.present
          ? data.rentCurrency.value
          : this.rentCurrency,
      rentPeriodMonths: data.rentPeriodMonths.present
          ? data.rentPeriodMonths.value
          : this.rentPeriodMonths,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      depositAmount: data.depositAmount.present
          ? data.depositAmount.value
          : this.depositAmount,
      depositCurrency: data.depositCurrency.present
          ? data.depositCurrency.value
          : this.depositCurrency,
      noticeDays: data.noticeDays.present
          ? data.noticeDays.value
          : this.noticeDays,
      lateFeeKind: data.lateFeeKind.present
          ? data.lateFeeKind.value
          : this.lateFeeKind,
      lateFeeAmount: data.lateFeeAmount.present
          ? data.lateFeeAmount.value
          : this.lateFeeAmount,
      lateFeeCurrency: data.lateFeeCurrency.present
          ? data.lateFeeCurrency.value
          : this.lateFeeCurrency,
      lateFeePercent: data.lateFeePercent.present
          ? data.lateFeePercent.value
          : this.lateFeePercent,
      lateFeeGraceDays: data.lateFeeGraceDays.present
          ? data.lateFeeGraceDays.value
          : this.lateFeeGraceDays,
      billingStartsOn: data.billingStartsOn.present
          ? data.billingStartsOn.value
          : this.billingStartsOn,
      endedOn: data.endedOn.present ? data.endedOn.value : this.endedOn,
      acknowledged: data.acknowledged.present
          ? data.acknowledged.value
          : this.acknowledged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalLease(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('unitId: $unitId, ')
          ..write('tenantId: $tenantId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('rentAmount: $rentAmount, ')
          ..write('rentCurrency: $rentCurrency, ')
          ..write('rentPeriodMonths: $rentPeriodMonths, ')
          ..write('dueDay: $dueDay, ')
          ..write('depositAmount: $depositAmount, ')
          ..write('depositCurrency: $depositCurrency, ')
          ..write('noticeDays: $noticeDays, ')
          ..write('lateFeeKind: $lateFeeKind, ')
          ..write('lateFeeAmount: $lateFeeAmount, ')
          ..write('lateFeeCurrency: $lateFeeCurrency, ')
          ..write('lateFeePercent: $lateFeePercent, ')
          ..write('lateFeeGraceDays: $lateFeeGraceDays, ')
          ..write('billingStartsOn: $billingStartsOn, ')
          ..write('endedOn: $endedOn, ')
          ..write('acknowledged: $acknowledged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    organisationId,
    unitId,
    tenantId,
    startDate,
    endDate,
    rentAmount,
    rentCurrency,
    rentPeriodMonths,
    dueDay,
    depositAmount,
    depositCurrency,
    noticeDays,
    lateFeeKind,
    lateFeeAmount,
    lateFeeCurrency,
    lateFeePercent,
    lateFeeGraceDays,
    billingStartsOn,
    endedOn,
    acknowledged,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalLease &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.unitId == this.unitId &&
          other.tenantId == this.tenantId &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.rentAmount == this.rentAmount &&
          other.rentCurrency == this.rentCurrency &&
          other.rentPeriodMonths == this.rentPeriodMonths &&
          other.dueDay == this.dueDay &&
          other.depositAmount == this.depositAmount &&
          other.depositCurrency == this.depositCurrency &&
          other.noticeDays == this.noticeDays &&
          other.lateFeeKind == this.lateFeeKind &&
          other.lateFeeAmount == this.lateFeeAmount &&
          other.lateFeeCurrency == this.lateFeeCurrency &&
          other.lateFeePercent == this.lateFeePercent &&
          other.lateFeeGraceDays == this.lateFeeGraceDays &&
          other.billingStartsOn == this.billingStartsOn &&
          other.endedOn == this.endedOn &&
          other.acknowledged == this.acknowledged);
}

class LeasesCompanion extends UpdateCompanion<LocalLease> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> unitId;
  final Value<String> tenantId;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<String> rentAmount;
  final Value<String> rentCurrency;
  final Value<int> rentPeriodMonths;
  final Value<int> dueDay;
  final Value<String?> depositAmount;
  final Value<String?> depositCurrency;
  final Value<int?> noticeDays;
  final Value<String?> lateFeeKind;
  final Value<String?> lateFeeAmount;
  final Value<String?> lateFeeCurrency;
  final Value<String?> lateFeePercent;
  final Value<int?> lateFeeGraceDays;
  final Value<String?> billingStartsOn;
  final Value<String?> endedOn;
  final Value<bool> acknowledged;
  final Value<int> rowid;
  const LeasesCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.tenantId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.rentAmount = const Value.absent(),
    this.rentCurrency = const Value.absent(),
    this.rentPeriodMonths = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.depositAmount = const Value.absent(),
    this.depositCurrency = const Value.absent(),
    this.noticeDays = const Value.absent(),
    this.lateFeeKind = const Value.absent(),
    this.lateFeeAmount = const Value.absent(),
    this.lateFeeCurrency = const Value.absent(),
    this.lateFeePercent = const Value.absent(),
    this.lateFeeGraceDays = const Value.absent(),
    this.billingStartsOn = const Value.absent(),
    this.endedOn = const Value.absent(),
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LeasesCompanion.insert({
    required String id,
    required String organisationId,
    required String unitId,
    required String tenantId,
    required String startDate,
    this.endDate = const Value.absent(),
    required String rentAmount,
    required String rentCurrency,
    required int rentPeriodMonths,
    required int dueDay,
    this.depositAmount = const Value.absent(),
    this.depositCurrency = const Value.absent(),
    this.noticeDays = const Value.absent(),
    this.lateFeeKind = const Value.absent(),
    this.lateFeeAmount = const Value.absent(),
    this.lateFeeCurrency = const Value.absent(),
    this.lateFeePercent = const Value.absent(),
    this.lateFeeGraceDays = const Value.absent(),
    this.billingStartsOn = const Value.absent(),
    this.endedOn = const Value.absent(),
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       unitId = Value(unitId),
       tenantId = Value(tenantId),
       startDate = Value(startDate),
       rentAmount = Value(rentAmount),
       rentCurrency = Value(rentCurrency),
       rentPeriodMonths = Value(rentPeriodMonths),
       dueDay = Value(dueDay);
  static Insertable<LocalLease> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? unitId,
    Expression<String>? tenantId,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? rentAmount,
    Expression<String>? rentCurrency,
    Expression<int>? rentPeriodMonths,
    Expression<int>? dueDay,
    Expression<String>? depositAmount,
    Expression<String>? depositCurrency,
    Expression<int>? noticeDays,
    Expression<String>? lateFeeKind,
    Expression<String>? lateFeeAmount,
    Expression<String>? lateFeeCurrency,
    Expression<String>? lateFeePercent,
    Expression<int>? lateFeeGraceDays,
    Expression<String>? billingStartsOn,
    Expression<String>? endedOn,
    Expression<bool>? acknowledged,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (unitId != null) 'unit_id': unitId,
      if (tenantId != null) 'tenant_id': tenantId,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (rentAmount != null) 'rent_amount': rentAmount,
      if (rentCurrency != null) 'rent_currency': rentCurrency,
      if (rentPeriodMonths != null) 'rent_period_months': rentPeriodMonths,
      if (dueDay != null) 'due_day': dueDay,
      if (depositAmount != null) 'deposit_amount': depositAmount,
      if (depositCurrency != null) 'deposit_currency': depositCurrency,
      if (noticeDays != null) 'notice_days': noticeDays,
      if (lateFeeKind != null) 'late_fee_kind': lateFeeKind,
      if (lateFeeAmount != null) 'late_fee_amount': lateFeeAmount,
      if (lateFeeCurrency != null) 'late_fee_currency': lateFeeCurrency,
      if (lateFeePercent != null) 'late_fee_percent': lateFeePercent,
      if (lateFeeGraceDays != null) 'late_fee_grace_days': lateFeeGraceDays,
      if (billingStartsOn != null) 'billing_starts_on': billingStartsOn,
      if (endedOn != null) 'ended_on': endedOn,
      if (acknowledged != null) 'acknowledged': acknowledged,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LeasesCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? unitId,
    Value<String>? tenantId,
    Value<String>? startDate,
    Value<String?>? endDate,
    Value<String>? rentAmount,
    Value<String>? rentCurrency,
    Value<int>? rentPeriodMonths,
    Value<int>? dueDay,
    Value<String?>? depositAmount,
    Value<String?>? depositCurrency,
    Value<int?>? noticeDays,
    Value<String?>? lateFeeKind,
    Value<String?>? lateFeeAmount,
    Value<String?>? lateFeeCurrency,
    Value<String?>? lateFeePercent,
    Value<int?>? lateFeeGraceDays,
    Value<String?>? billingStartsOn,
    Value<String?>? endedOn,
    Value<bool>? acknowledged,
    Value<int>? rowid,
  }) {
    return LeasesCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      unitId: unitId ?? this.unitId,
      tenantId: tenantId ?? this.tenantId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      rentAmount: rentAmount ?? this.rentAmount,
      rentCurrency: rentCurrency ?? this.rentCurrency,
      rentPeriodMonths: rentPeriodMonths ?? this.rentPeriodMonths,
      dueDay: dueDay ?? this.dueDay,
      depositAmount: depositAmount ?? this.depositAmount,
      depositCurrency: depositCurrency ?? this.depositCurrency,
      noticeDays: noticeDays ?? this.noticeDays,
      lateFeeKind: lateFeeKind ?? this.lateFeeKind,
      lateFeeAmount: lateFeeAmount ?? this.lateFeeAmount,
      lateFeeCurrency: lateFeeCurrency ?? this.lateFeeCurrency,
      lateFeePercent: lateFeePercent ?? this.lateFeePercent,
      lateFeeGraceDays: lateFeeGraceDays ?? this.lateFeeGraceDays,
      billingStartsOn: billingStartsOn ?? this.billingStartsOn,
      endedOn: endedOn ?? this.endedOn,
      acknowledged: acknowledged ?? this.acknowledged,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (tenantId.present) {
      map['tenant_id'] = Variable<String>(tenantId.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (rentAmount.present) {
      map['rent_amount'] = Variable<String>(rentAmount.value);
    }
    if (rentCurrency.present) {
      map['rent_currency'] = Variable<String>(rentCurrency.value);
    }
    if (rentPeriodMonths.present) {
      map['rent_period_months'] = Variable<int>(rentPeriodMonths.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (depositAmount.present) {
      map['deposit_amount'] = Variable<String>(depositAmount.value);
    }
    if (depositCurrency.present) {
      map['deposit_currency'] = Variable<String>(depositCurrency.value);
    }
    if (noticeDays.present) {
      map['notice_days'] = Variable<int>(noticeDays.value);
    }
    if (lateFeeKind.present) {
      map['late_fee_kind'] = Variable<String>(lateFeeKind.value);
    }
    if (lateFeeAmount.present) {
      map['late_fee_amount'] = Variable<String>(lateFeeAmount.value);
    }
    if (lateFeeCurrency.present) {
      map['late_fee_currency'] = Variable<String>(lateFeeCurrency.value);
    }
    if (lateFeePercent.present) {
      map['late_fee_percent'] = Variable<String>(lateFeePercent.value);
    }
    if (lateFeeGraceDays.present) {
      map['late_fee_grace_days'] = Variable<int>(lateFeeGraceDays.value);
    }
    if (billingStartsOn.present) {
      map['billing_starts_on'] = Variable<String>(billingStartsOn.value);
    }
    if (endedOn.present) {
      map['ended_on'] = Variable<String>(endedOn.value);
    }
    if (acknowledged.present) {
      map['acknowledged'] = Variable<bool>(acknowledged.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LeasesCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('unitId: $unitId, ')
          ..write('tenantId: $tenantId, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('rentAmount: $rentAmount, ')
          ..write('rentCurrency: $rentCurrency, ')
          ..write('rentPeriodMonths: $rentPeriodMonths, ')
          ..write('dueDay: $dueDay, ')
          ..write('depositAmount: $depositAmount, ')
          ..write('depositCurrency: $depositCurrency, ')
          ..write('noticeDays: $noticeDays, ')
          ..write('lateFeeKind: $lateFeeKind, ')
          ..write('lateFeeAmount: $lateFeeAmount, ')
          ..write('lateFeeCurrency: $lateFeeCurrency, ')
          ..write('lateFeePercent: $lateFeePercent, ')
          ..write('lateFeeGraceDays: $lateFeeGraceDays, ')
          ..write('billingStartsOn: $billingStartsOn, ')
          ..write('endedOn: $endedOn, ')
          ..write('acknowledged: $acknowledged, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DepositEntriesTable extends DepositEntries
    with TableInfo<$DepositEntriesTable, LocalDepositEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DepositEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leaseIdMeta = const VerificationMeta(
    'leaseId',
  );
  @override
  late final GeneratedColumn<String> leaseId = GeneratedColumn<String>(
    'lease_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entryDateMeta = const VerificationMeta(
    'entryDate',
  );
  @override
  late final GeneratedColumn<String> entryDate = GeneratedColumn<String>(
    'entry_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _reversesMeta = const VerificationMeta(
    'reverses',
  );
  @override
  late final GeneratedColumn<String> reverses = GeneratedColumn<String>(
    'reverses',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  @override
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    leaseId,
    kind,
    amount,
    currency,
    entryDate,
    reason,
    reverses,
    madeAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deposit_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalDepositEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('lease_id')) {
      context.handle(
        _leaseIdMeta,
        leaseId.isAcceptableOrUnknown(data['lease_id']!, _leaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_leaseIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('entry_date')) {
      context.handle(
        _entryDateMeta,
        entryDate.isAcceptableOrUnknown(data['entry_date']!, _entryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_entryDateMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('reverses')) {
      context.handle(
        _reversesMeta,
        reverses.isAcceptableOrUnknown(data['reverses']!, _reversesMeta),
      );
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalDepositEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalDepositEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      leaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lease_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      entryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_date'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      reverses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses'],
      ),
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      ),
    );
  }

  @override
  $DepositEntriesTable createAlias(String alias) {
    return $DepositEntriesTable(attachedDatabase, alias);
  }
}

class LocalDepositEntry extends DataClass
    implements Insertable<LocalDepositEntry> {
  final String id;
  final String organisationId;
  final String leaseId;
  final String kind;
  final String amount;
  final String currency;
  final String entryDate;
  final String reason;

  /// For a reversal: the entry it undoes (version 6).
  final String? reverses;

  /// When the entry was made, in milliseconds since 1970, as the server counts
  /// it for the reversal window (version 6). Null until known.
  final int? madeAt;
  const LocalDepositEntry({
    required this.id,
    required this.organisationId,
    required this.leaseId,
    required this.kind,
    required this.amount,
    required this.currency,
    required this.entryDate,
    required this.reason,
    this.reverses,
    this.madeAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['lease_id'] = Variable<String>(leaseId);
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<String>(amount);
    map['currency'] = Variable<String>(currency);
    map['entry_date'] = Variable<String>(entryDate);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || reverses != null) {
      map['reverses'] = Variable<String>(reverses);
    }
    if (!nullToAbsent || madeAt != null) {
      map['made_at'] = Variable<int>(madeAt);
    }
    return map;
  }

  DepositEntriesCompanion toCompanion(bool nullToAbsent) {
    return DepositEntriesCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      leaseId: Value(leaseId),
      kind: Value(kind),
      amount: Value(amount),
      currency: Value(currency),
      entryDate: Value(entryDate),
      reason: Value(reason),
      reverses: reverses == null && nullToAbsent
          ? const Value.absent()
          : Value(reverses),
      madeAt: madeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(madeAt),
    );
  }

  factory LocalDepositEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalDepositEntry(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      leaseId: serializer.fromJson<String>(json['leaseId']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<String>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      entryDate: serializer.fromJson<String>(json['entryDate']),
      reason: serializer.fromJson<String>(json['reason']),
      reverses: serializer.fromJson<String?>(json['reverses']),
      madeAt: serializer.fromJson<int?>(json['madeAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'leaseId': serializer.toJson<String>(leaseId),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<String>(amount),
      'currency': serializer.toJson<String>(currency),
      'entryDate': serializer.toJson<String>(entryDate),
      'reason': serializer.toJson<String>(reason),
      'reverses': serializer.toJson<String?>(reverses),
      'madeAt': serializer.toJson<int?>(madeAt),
    };
  }

  LocalDepositEntry copyWith({
    String? id,
    String? organisationId,
    String? leaseId,
    String? kind,
    String? amount,
    String? currency,
    String? entryDate,
    String? reason,
    Value<String?> reverses = const Value.absent(),
    Value<int?> madeAt = const Value.absent(),
  }) => LocalDepositEntry(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    leaseId: leaseId ?? this.leaseId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    entryDate: entryDate ?? this.entryDate,
    reason: reason ?? this.reason,
    reverses: reverses.present ? reverses.value : this.reverses,
    madeAt: madeAt.present ? madeAt.value : this.madeAt,
  );
  LocalDepositEntry copyWithCompanion(DepositEntriesCompanion data) {
    return LocalDepositEntry(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      leaseId: data.leaseId.present ? data.leaseId.value : this.leaseId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      entryDate: data.entryDate.present ? data.entryDate.value : this.entryDate,
      reason: data.reason.present ? data.reason.value : this.reason,
      reverses: data.reverses.present ? data.reverses.value : this.reverses,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalDepositEntry(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('entryDate: $entryDate, ')
          ..write('reason: $reason, ')
          ..write('reverses: $reverses, ')
          ..write('madeAt: $madeAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    leaseId,
    kind,
    amount,
    currency,
    entryDate,
    reason,
    reverses,
    madeAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalDepositEntry &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.leaseId == this.leaseId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.entryDate == this.entryDate &&
          other.reason == this.reason &&
          other.reverses == this.reverses &&
          other.madeAt == this.madeAt);
}

class DepositEntriesCompanion extends UpdateCompanion<LocalDepositEntry> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> leaseId;
  final Value<String> kind;
  final Value<String> amount;
  final Value<String> currency;
  final Value<String> entryDate;
  final Value<String> reason;
  final Value<String?> reverses;
  final Value<int?> madeAt;
  final Value<int> rowid;
  const DepositEntriesCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.leaseId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.entryDate = const Value.absent(),
    this.reason = const Value.absent(),
    this.reverses = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DepositEntriesCompanion.insert({
    required String id,
    required String organisationId,
    required String leaseId,
    required String kind,
    required String amount,
    required String currency,
    required String entryDate,
    this.reason = const Value.absent(),
    this.reverses = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       leaseId = Value(leaseId),
       kind = Value(kind),
       amount = Value(amount),
       currency = Value(currency),
       entryDate = Value(entryDate);
  static Insertable<LocalDepositEntry> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? leaseId,
    Expression<String>? kind,
    Expression<String>? amount,
    Expression<String>? currency,
    Expression<String>? entryDate,
    Expression<String>? reason,
    Expression<String>? reverses,
    Expression<int>? madeAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (leaseId != null) 'lease_id': leaseId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (entryDate != null) 'entry_date': entryDate,
      if (reason != null) 'reason': reason,
      if (reverses != null) 'reverses': reverses,
      if (madeAt != null) 'made_at': madeAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DepositEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? leaseId,
    Value<String>? kind,
    Value<String>? amount,
    Value<String>? currency,
    Value<String>? entryDate,
    Value<String>? reason,
    Value<String?>? reverses,
    Value<int?>? madeAt,
    Value<int>? rowid,
  }) {
    return DepositEntriesCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      leaseId: leaseId ?? this.leaseId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      entryDate: entryDate ?? this.entryDate,
      reason: reason ?? this.reason,
      reverses: reverses ?? this.reverses,
      madeAt: madeAt ?? this.madeAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (leaseId.present) {
      map['lease_id'] = Variable<String>(leaseId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (entryDate.present) {
      map['entry_date'] = Variable<String>(entryDate.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (reverses.present) {
      map['reverses'] = Variable<String>(reverses.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DepositEntriesCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('entryDate: $entryDate, ')
          ..write('reason: $reason, ')
          ..write('reverses: $reverses, ')
          ..write('madeAt: $madeAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LeaseDocumentsTable extends LeaseDocuments
    with TableInfo<$LeaseDocumentsTable, LocalLeaseDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LeaseDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leaseIdMeta = const VerificationMeta(
    'leaseId',
  );
  @override
  late final GeneratedColumn<String> leaseId = GeneratedColumn<String>(
    'lease_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pagesMeta = const VerificationMeta('pages');
  @override
  late final GeneratedColumn<int> pages = GeneratedColumn<int>(
    'pages',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    leaseId,
    kind,
    pages,
    sizeBytes,
    position,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lease_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalLeaseDocument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('lease_id')) {
      context.handle(
        _leaseIdMeta,
        leaseId.isAcceptableOrUnknown(data['lease_id']!, _leaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_leaseIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('pages')) {
      context.handle(
        _pagesMeta,
        pages.isAcceptableOrUnknown(data['pages']!, _pagesMeta),
      );
    } else if (isInserting) {
      context.missing(_pagesMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalLeaseDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalLeaseDocument(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      leaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lease_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      pages: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pages'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $LeaseDocumentsTable createAlias(String alias) {
    return $LeaseDocumentsTable(attachedDatabase, alias);
  }
}

class LocalLeaseDocument extends DataClass
    implements Insertable<LocalLeaseDocument> {
  final String id;
  final String organisationId;
  final String leaseId;
  final String kind;
  final int pages;
  final int sizeBytes;
  final int position;
  const LocalLeaseDocument({
    required this.id,
    required this.organisationId,
    required this.leaseId,
    required this.kind,
    required this.pages,
    required this.sizeBytes,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['lease_id'] = Variable<String>(leaseId);
    map['kind'] = Variable<String>(kind);
    map['pages'] = Variable<int>(pages);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['position'] = Variable<int>(position);
    return map;
  }

  LeaseDocumentsCompanion toCompanion(bool nullToAbsent) {
    return LeaseDocumentsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      leaseId: Value(leaseId),
      kind: Value(kind),
      pages: Value(pages),
      sizeBytes: Value(sizeBytes),
      position: Value(position),
    );
  }

  factory LocalLeaseDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalLeaseDocument(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      leaseId: serializer.fromJson<String>(json['leaseId']),
      kind: serializer.fromJson<String>(json['kind']),
      pages: serializer.fromJson<int>(json['pages']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'leaseId': serializer.toJson<String>(leaseId),
      'kind': serializer.toJson<String>(kind),
      'pages': serializer.toJson<int>(pages),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'position': serializer.toJson<int>(position),
    };
  }

  LocalLeaseDocument copyWith({
    String? id,
    String? organisationId,
    String? leaseId,
    String? kind,
    int? pages,
    int? sizeBytes,
    int? position,
  }) => LocalLeaseDocument(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    leaseId: leaseId ?? this.leaseId,
    kind: kind ?? this.kind,
    pages: pages ?? this.pages,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    position: position ?? this.position,
  );
  LocalLeaseDocument copyWithCompanion(LeaseDocumentsCompanion data) {
    return LocalLeaseDocument(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      leaseId: data.leaseId.present ? data.leaseId.value : this.leaseId,
      kind: data.kind.present ? data.kind.value : this.kind,
      pages: data.pages.present ? data.pages.value : this.pages,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalLeaseDocument(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('kind: $kind, ')
          ..write('pages: $pages, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    leaseId,
    kind,
    pages,
    sizeBytes,
    position,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalLeaseDocument &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.leaseId == this.leaseId &&
          other.kind == this.kind &&
          other.pages == this.pages &&
          other.sizeBytes == this.sizeBytes &&
          other.position == this.position);
}

class LeaseDocumentsCompanion extends UpdateCompanion<LocalLeaseDocument> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> leaseId;
  final Value<String> kind;
  final Value<int> pages;
  final Value<int> sizeBytes;
  final Value<int> position;
  final Value<int> rowid;
  const LeaseDocumentsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.leaseId = const Value.absent(),
    this.kind = const Value.absent(),
    this.pages = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LeaseDocumentsCompanion.insert({
    required String id,
    required String organisationId,
    required String leaseId,
    required String kind,
    required int pages,
    required int sizeBytes,
    required int position,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       leaseId = Value(leaseId),
       kind = Value(kind),
       pages = Value(pages),
       sizeBytes = Value(sizeBytes),
       position = Value(position);
  static Insertable<LocalLeaseDocument> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? leaseId,
    Expression<String>? kind,
    Expression<int>? pages,
    Expression<int>? sizeBytes,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (leaseId != null) 'lease_id': leaseId,
      if (kind != null) 'kind': kind,
      if (pages != null) 'pages': pages,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LeaseDocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? leaseId,
    Value<String>? kind,
    Value<int>? pages,
    Value<int>? sizeBytes,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return LeaseDocumentsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      leaseId: leaseId ?? this.leaseId,
      kind: kind ?? this.kind,
      pages: pages ?? this.pages,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (leaseId.present) {
      map['lease_id'] = Variable<String>(leaseId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (pages.present) {
      map['pages'] = Variable<int>(pages.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LeaseDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('kind: $kind, ')
          ..write('pages: $pages, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoicesTable extends Invoices
    with TableInfo<$InvoicesTable, LocalInvoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leaseIdMeta = const VerificationMeta(
    'leaseId',
  );
  @override
  late final GeneratedColumn<String> leaseId = GeneratedColumn<String>(
    'lease_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _issueDateMeta = const VerificationMeta(
    'issueDate',
  );
  @override
  late final GeneratedColumn<String> issueDate = GeneratedColumn<String>(
    'issue_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<String> dueDate = GeneratedColumn<String>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<String> periodStart = GeneratedColumn<String>(
    'period_start',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<String> periodEnd = GeneratedColumn<String>(
    'period_end',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _creditsMeta = const VerificationMeta(
    'credits',
  );
  @override
  late final GeneratedColumn<String> credits = GeneratedColumn<String>(
    'credits',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lateFeeForMeta = const VerificationMeta(
    'lateFeeFor',
  );
  @override
  late final GeneratedColumn<String> lateFeeFor = GeneratedColumn<String>(
    'late_fee_for',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  @override
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    leaseId,
    kind,
    number,
    amount,
    currency,
    issueDate,
    dueDate,
    periodStart,
    periodEnd,
    note,
    credits,
    lateFeeFor,
    madeAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoices';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalInvoice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('lease_id')) {
      context.handle(
        _leaseIdMeta,
        leaseId.isAcceptableOrUnknown(data['lease_id']!, _leaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_leaseIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('issue_date')) {
      context.handle(
        _issueDateMeta,
        issueDate.isAcceptableOrUnknown(data['issue_date']!, _issueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_issueDateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('credits')) {
      context.handle(
        _creditsMeta,
        credits.isAcceptableOrUnknown(data['credits']!, _creditsMeta),
      );
    }
    if (data.containsKey('late_fee_for')) {
      context.handle(
        _lateFeeForMeta,
        lateFeeFor.isAcceptableOrUnknown(
          data['late_fee_for']!,
          _lateFeeForMeta,
        ),
      );
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalInvoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalInvoice(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      leaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lease_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      issueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issue_date'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_date'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_start'],
      ),
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_end'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      credits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}credits'],
      ),
      lateFeeFor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}late_fee_for'],
      ),
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InvoicesTable createAlias(String alias) {
    return $InvoicesTable(attachedDatabase, alias);
  }
}

class LocalInvoice extends DataClass implements Insertable<LocalInvoice> {
  final String id;
  final String organisationId;
  final String leaseId;
  final String kind;
  final String? number;
  final String amount;
  final String currency;
  final String issueDate;
  final String dueDate;
  final String? periodStart;
  final String? periodEnd;
  final String note;
  final String? credits;
  final String? lateFeeFor;

  /// When it was made, in milliseconds since 1970, as the server counts it
  /// for the reversal window. Null until known.
  final int? madeAt;

  /// When it was saved (ms): orders charges due the same day.
  final int createdAt;
  const LocalInvoice({
    required this.id,
    required this.organisationId,
    required this.leaseId,
    required this.kind,
    this.number,
    required this.amount,
    required this.currency,
    required this.issueDate,
    required this.dueDate,
    this.periodStart,
    this.periodEnd,
    required this.note,
    this.credits,
    this.lateFeeFor,
    this.madeAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['lease_id'] = Variable<String>(leaseId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<String>(number);
    }
    map['amount'] = Variable<String>(amount);
    map['currency'] = Variable<String>(currency);
    map['issue_date'] = Variable<String>(issueDate);
    map['due_date'] = Variable<String>(dueDate);
    if (!nullToAbsent || periodStart != null) {
      map['period_start'] = Variable<String>(periodStart);
    }
    if (!nullToAbsent || periodEnd != null) {
      map['period_end'] = Variable<String>(periodEnd);
    }
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || credits != null) {
      map['credits'] = Variable<String>(credits);
    }
    if (!nullToAbsent || lateFeeFor != null) {
      map['late_fee_for'] = Variable<String>(lateFeeFor);
    }
    if (!nullToAbsent || madeAt != null) {
      map['made_at'] = Variable<int>(madeAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  InvoicesCompanion toCompanion(bool nullToAbsent) {
    return InvoicesCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      leaseId: Value(leaseId),
      kind: Value(kind),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      amount: Value(amount),
      currency: Value(currency),
      issueDate: Value(issueDate),
      dueDate: Value(dueDate),
      periodStart: periodStart == null && nullToAbsent
          ? const Value.absent()
          : Value(periodStart),
      periodEnd: periodEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(periodEnd),
      note: Value(note),
      credits: credits == null && nullToAbsent
          ? const Value.absent()
          : Value(credits),
      lateFeeFor: lateFeeFor == null && nullToAbsent
          ? const Value.absent()
          : Value(lateFeeFor),
      madeAt: madeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(madeAt),
      createdAt: Value(createdAt),
    );
  }

  factory LocalInvoice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalInvoice(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      leaseId: serializer.fromJson<String>(json['leaseId']),
      kind: serializer.fromJson<String>(json['kind']),
      number: serializer.fromJson<String?>(json['number']),
      amount: serializer.fromJson<String>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      issueDate: serializer.fromJson<String>(json['issueDate']),
      dueDate: serializer.fromJson<String>(json['dueDate']),
      periodStart: serializer.fromJson<String?>(json['periodStart']),
      periodEnd: serializer.fromJson<String?>(json['periodEnd']),
      note: serializer.fromJson<String>(json['note']),
      credits: serializer.fromJson<String?>(json['credits']),
      lateFeeFor: serializer.fromJson<String?>(json['lateFeeFor']),
      madeAt: serializer.fromJson<int?>(json['madeAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'leaseId': serializer.toJson<String>(leaseId),
      'kind': serializer.toJson<String>(kind),
      'number': serializer.toJson<String?>(number),
      'amount': serializer.toJson<String>(amount),
      'currency': serializer.toJson<String>(currency),
      'issueDate': serializer.toJson<String>(issueDate),
      'dueDate': serializer.toJson<String>(dueDate),
      'periodStart': serializer.toJson<String?>(periodStart),
      'periodEnd': serializer.toJson<String?>(periodEnd),
      'note': serializer.toJson<String>(note),
      'credits': serializer.toJson<String?>(credits),
      'lateFeeFor': serializer.toJson<String?>(lateFeeFor),
      'madeAt': serializer.toJson<int?>(madeAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalInvoice copyWith({
    String? id,
    String? organisationId,
    String? leaseId,
    String? kind,
    Value<String?> number = const Value.absent(),
    String? amount,
    String? currency,
    String? issueDate,
    String? dueDate,
    Value<String?> periodStart = const Value.absent(),
    Value<String?> periodEnd = const Value.absent(),
    String? note,
    Value<String?> credits = const Value.absent(),
    Value<String?> lateFeeFor = const Value.absent(),
    Value<int?> madeAt = const Value.absent(),
    int? createdAt,
  }) => LocalInvoice(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    leaseId: leaseId ?? this.leaseId,
    kind: kind ?? this.kind,
    number: number.present ? number.value : this.number,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    issueDate: issueDate ?? this.issueDate,
    dueDate: dueDate ?? this.dueDate,
    periodStart: periodStart.present ? periodStart.value : this.periodStart,
    periodEnd: periodEnd.present ? periodEnd.value : this.periodEnd,
    note: note ?? this.note,
    credits: credits.present ? credits.value : this.credits,
    lateFeeFor: lateFeeFor.present ? lateFeeFor.value : this.lateFeeFor,
    madeAt: madeAt.present ? madeAt.value : this.madeAt,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalInvoice copyWithCompanion(InvoicesCompanion data) {
    return LocalInvoice(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      leaseId: data.leaseId.present ? data.leaseId.value : this.leaseId,
      kind: data.kind.present ? data.kind.value : this.kind,
      number: data.number.present ? data.number.value : this.number,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      issueDate: data.issueDate.present ? data.issueDate.value : this.issueDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      note: data.note.present ? data.note.value : this.note,
      credits: data.credits.present ? data.credits.value : this.credits,
      lateFeeFor: data.lateFeeFor.present
          ? data.lateFeeFor.value
          : this.lateFeeFor,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalInvoice(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('kind: $kind, ')
          ..write('number: $number, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('issueDate: $issueDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('note: $note, ')
          ..write('credits: $credits, ')
          ..write('lateFeeFor: $lateFeeFor, ')
          ..write('madeAt: $madeAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    leaseId,
    kind,
    number,
    amount,
    currency,
    issueDate,
    dueDate,
    periodStart,
    periodEnd,
    note,
    credits,
    lateFeeFor,
    madeAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalInvoice &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.leaseId == this.leaseId &&
          other.kind == this.kind &&
          other.number == this.number &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.issueDate == this.issueDate &&
          other.dueDate == this.dueDate &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.note == this.note &&
          other.credits == this.credits &&
          other.lateFeeFor == this.lateFeeFor &&
          other.madeAt == this.madeAt &&
          other.createdAt == this.createdAt);
}

class InvoicesCompanion extends UpdateCompanion<LocalInvoice> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> leaseId;
  final Value<String> kind;
  final Value<String?> number;
  final Value<String> amount;
  final Value<String> currency;
  final Value<String> issueDate;
  final Value<String> dueDate;
  final Value<String?> periodStart;
  final Value<String?> periodEnd;
  final Value<String> note;
  final Value<String?> credits;
  final Value<String?> lateFeeFor;
  final Value<int?> madeAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const InvoicesCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.leaseId = const Value.absent(),
    this.kind = const Value.absent(),
    this.number = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.issueDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.note = const Value.absent(),
    this.credits = const Value.absent(),
    this.lateFeeFor = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoicesCompanion.insert({
    required String id,
    required String organisationId,
    required String leaseId,
    required String kind,
    this.number = const Value.absent(),
    required String amount,
    required String currency,
    required String issueDate,
    required String dueDate,
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.note = const Value.absent(),
    this.credits = const Value.absent(),
    this.lateFeeFor = const Value.absent(),
    this.madeAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       leaseId = Value(leaseId),
       kind = Value(kind),
       amount = Value(amount),
       currency = Value(currency),
       issueDate = Value(issueDate),
       dueDate = Value(dueDate),
       createdAt = Value(createdAt);
  static Insertable<LocalInvoice> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? leaseId,
    Expression<String>? kind,
    Expression<String>? number,
    Expression<String>? amount,
    Expression<String>? currency,
    Expression<String>? issueDate,
    Expression<String>? dueDate,
    Expression<String>? periodStart,
    Expression<String>? periodEnd,
    Expression<String>? note,
    Expression<String>? credits,
    Expression<String>? lateFeeFor,
    Expression<int>? madeAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (leaseId != null) 'lease_id': leaseId,
      if (kind != null) 'kind': kind,
      if (number != null) 'number': number,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (issueDate != null) 'issue_date': issueDate,
      if (dueDate != null) 'due_date': dueDate,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (note != null) 'note': note,
      if (credits != null) 'credits': credits,
      if (lateFeeFor != null) 'late_fee_for': lateFeeFor,
      if (madeAt != null) 'made_at': madeAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoicesCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? leaseId,
    Value<String>? kind,
    Value<String?>? number,
    Value<String>? amount,
    Value<String>? currency,
    Value<String>? issueDate,
    Value<String>? dueDate,
    Value<String?>? periodStart,
    Value<String?>? periodEnd,
    Value<String>? note,
    Value<String?>? credits,
    Value<String?>? lateFeeFor,
    Value<int?>? madeAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return InvoicesCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      leaseId: leaseId ?? this.leaseId,
      kind: kind ?? this.kind,
      number: number ?? this.number,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      note: note ?? this.note,
      credits: credits ?? this.credits,
      lateFeeFor: lateFeeFor ?? this.lateFeeFor,
      madeAt: madeAt ?? this.madeAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (leaseId.present) {
      map['lease_id'] = Variable<String>(leaseId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (issueDate.present) {
      map['issue_date'] = Variable<String>(issueDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(dueDate.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<String>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<String>(periodEnd.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (credits.present) {
      map['credits'] = Variable<String>(credits.value);
    }
    if (lateFeeFor.present) {
      map['late_fee_for'] = Variable<String>(lateFeeFor.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoicesCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('kind: $kind, ')
          ..write('number: $number, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('issueDate: $issueDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('note: $note, ')
          ..write('credits: $credits, ')
          ..write('lateFeeFor: $lateFeeFor, ')
          ..write('madeAt: $madeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments
    with TableInfo<$PaymentsTable, LocalPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leaseIdMeta = const VerificationMeta(
    'leaseId',
  );
  @override
  late final GeneratedColumn<String> leaseId = GeneratedColumn<String>(
    'lease_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidOnMeta = const VerificationMeta('paidOn');
  @override
  late final GeneratedColumn<String> paidOn = GeneratedColumn<String>(
    'paid_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _channelMeta = const VerificationMeta(
    'channel',
  );
  @override
  late final GeneratedColumn<String> channel = GeneratedColumn<String>(
    'channel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('by_hand'),
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  @override
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    leaseId,
    amount,
    currency,
    paidOn,
    method,
    reference,
    note,
    channel,
    madeAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('lease_id')) {
      context.handle(
        _leaseIdMeta,
        leaseId.isAcceptableOrUnknown(data['lease_id']!, _leaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_leaseIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('paid_on')) {
      context.handle(
        _paidOnMeta,
        paidOn.isAcceptableOrUnknown(data['paid_on']!, _paidOnMeta),
      );
    } else if (isInserting) {
      context.missing(_paidOnMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('channel')) {
      context.handle(
        _channelMeta,
        channel.isAcceptableOrUnknown(data['channel']!, _channelMeta),
      );
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      leaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lease_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      paidOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_on'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      channel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }
}

class LocalPayment extends DataClass implements Insertable<LocalPayment> {
  final String id;
  final String organisationId;
  final String leaseId;
  final String amount;
  final String currency;
  final String paidOn;
  final String method;
  final String reference;
  final String note;
  final String channel;
  final int? madeAt;
  final int createdAt;
  const LocalPayment({
    required this.id,
    required this.organisationId,
    required this.leaseId,
    required this.amount,
    required this.currency,
    required this.paidOn,
    required this.method,
    required this.reference,
    required this.note,
    required this.channel,
    this.madeAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['lease_id'] = Variable<String>(leaseId);
    map['amount'] = Variable<String>(amount);
    map['currency'] = Variable<String>(currency);
    map['paid_on'] = Variable<String>(paidOn);
    map['method'] = Variable<String>(method);
    map['reference'] = Variable<String>(reference);
    map['note'] = Variable<String>(note);
    map['channel'] = Variable<String>(channel);
    if (!nullToAbsent || madeAt != null) {
      map['made_at'] = Variable<int>(madeAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      leaseId: Value(leaseId),
      amount: Value(amount),
      currency: Value(currency),
      paidOn: Value(paidOn),
      method: Value(method),
      reference: Value(reference),
      note: Value(note),
      channel: Value(channel),
      madeAt: madeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(madeAt),
      createdAt: Value(createdAt),
    );
  }

  factory LocalPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPayment(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      leaseId: serializer.fromJson<String>(json['leaseId']),
      amount: serializer.fromJson<String>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      paidOn: serializer.fromJson<String>(json['paidOn']),
      method: serializer.fromJson<String>(json['method']),
      reference: serializer.fromJson<String>(json['reference']),
      note: serializer.fromJson<String>(json['note']),
      channel: serializer.fromJson<String>(json['channel']),
      madeAt: serializer.fromJson<int?>(json['madeAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'leaseId': serializer.toJson<String>(leaseId),
      'amount': serializer.toJson<String>(amount),
      'currency': serializer.toJson<String>(currency),
      'paidOn': serializer.toJson<String>(paidOn),
      'method': serializer.toJson<String>(method),
      'reference': serializer.toJson<String>(reference),
      'note': serializer.toJson<String>(note),
      'channel': serializer.toJson<String>(channel),
      'madeAt': serializer.toJson<int?>(madeAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalPayment copyWith({
    String? id,
    String? organisationId,
    String? leaseId,
    String? amount,
    String? currency,
    String? paidOn,
    String? method,
    String? reference,
    String? note,
    String? channel,
    Value<int?> madeAt = const Value.absent(),
    int? createdAt,
  }) => LocalPayment(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    leaseId: leaseId ?? this.leaseId,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    paidOn: paidOn ?? this.paidOn,
    method: method ?? this.method,
    reference: reference ?? this.reference,
    note: note ?? this.note,
    channel: channel ?? this.channel,
    madeAt: madeAt.present ? madeAt.value : this.madeAt,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalPayment copyWithCompanion(PaymentsCompanion data) {
    return LocalPayment(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      leaseId: data.leaseId.present ? data.leaseId.value : this.leaseId,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      paidOn: data.paidOn.present ? data.paidOn.value : this.paidOn,
      method: data.method.present ? data.method.value : this.method,
      reference: data.reference.present ? data.reference.value : this.reference,
      note: data.note.present ? data.note.value : this.note,
      channel: data.channel.present ? data.channel.value : this.channel,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPayment(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('paidOn: $paidOn, ')
          ..write('method: $method, ')
          ..write('reference: $reference, ')
          ..write('note: $note, ')
          ..write('channel: $channel, ')
          ..write('madeAt: $madeAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    leaseId,
    amount,
    currency,
    paidOn,
    method,
    reference,
    note,
    channel,
    madeAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPayment &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.leaseId == this.leaseId &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.paidOn == this.paidOn &&
          other.method == this.method &&
          other.reference == this.reference &&
          other.note == this.note &&
          other.channel == this.channel &&
          other.madeAt == this.madeAt &&
          other.createdAt == this.createdAt);
}

class PaymentsCompanion extends UpdateCompanion<LocalPayment> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> leaseId;
  final Value<String> amount;
  final Value<String> currency;
  final Value<String> paidOn;
  final Value<String> method;
  final Value<String> reference;
  final Value<String> note;
  final Value<String> channel;
  final Value<int?> madeAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.leaseId = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.paidOn = const Value.absent(),
    this.method = const Value.absent(),
    this.reference = const Value.absent(),
    this.note = const Value.absent(),
    this.channel = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    required String id,
    required String organisationId,
    required String leaseId,
    required String amount,
    required String currency,
    required String paidOn,
    required String method,
    this.reference = const Value.absent(),
    this.note = const Value.absent(),
    this.channel = const Value.absent(),
    this.madeAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       leaseId = Value(leaseId),
       amount = Value(amount),
       currency = Value(currency),
       paidOn = Value(paidOn),
       method = Value(method),
       createdAt = Value(createdAt);
  static Insertable<LocalPayment> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? leaseId,
    Expression<String>? amount,
    Expression<String>? currency,
    Expression<String>? paidOn,
    Expression<String>? method,
    Expression<String>? reference,
    Expression<String>? note,
    Expression<String>? channel,
    Expression<int>? madeAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (leaseId != null) 'lease_id': leaseId,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (paidOn != null) 'paid_on': paidOn,
      if (method != null) 'method': method,
      if (reference != null) 'reference': reference,
      if (note != null) 'note': note,
      if (channel != null) 'channel': channel,
      if (madeAt != null) 'made_at': madeAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? leaseId,
    Value<String>? amount,
    Value<String>? currency,
    Value<String>? paidOn,
    Value<String>? method,
    Value<String>? reference,
    Value<String>? note,
    Value<String>? channel,
    Value<int?>? madeAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      leaseId: leaseId ?? this.leaseId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paidOn: paidOn ?? this.paidOn,
      method: method ?? this.method,
      reference: reference ?? this.reference,
      note: note ?? this.note,
      channel: channel ?? this.channel,
      madeAt: madeAt ?? this.madeAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (leaseId.present) {
      map['lease_id'] = Variable<String>(leaseId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (paidOn.present) {
      map['paid_on'] = Variable<String>(paidOn.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (channel.present) {
      map['channel'] = Variable<String>(channel.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('leaseId: $leaseId, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('paidOn: $paidOn, ')
          ..write('method: $method, ')
          ..write('reference: $reference, ')
          ..write('note: $note, ')
          ..write('channel: $channel, ')
          ..write('madeAt: $madeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceiptsTable extends Receipts
    with TableInfo<$ReceiptsTable, LocalReceipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<String> paymentId = GeneratedColumn<String>(
    'payment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _leaseIdMeta = const VerificationMeta(
    'leaseId',
  );
  @override
  late final GeneratedColumn<String> leaseId = GeneratedColumn<String>(
    'lease_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceAfterMeta = const VerificationMeta(
    'balanceAfter',
  );
  @override
  late final GeneratedColumn<String> balanceAfter = GeneratedColumn<String>(
    'balance_after',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _issuedOnMeta = const VerificationMeta(
    'issuedOn',
  );
  @override
  late final GeneratedColumn<String> issuedOn = GeneratedColumn<String>(
    'issued_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    paymentId,
    leaseId,
    number,
    balanceAfter,
    currency,
    issuedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReceipt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_paymentIdMeta);
    }
    if (data.containsKey('lease_id')) {
      context.handle(
        _leaseIdMeta,
        leaseId.isAcceptableOrUnknown(data['lease_id']!, _leaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_leaseIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('balance_after')) {
      context.handle(
        _balanceAfterMeta,
        balanceAfter.isAcceptableOrUnknown(
          data['balance_after']!,
          _balanceAfterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balanceAfterMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('issued_on')) {
      context.handle(
        _issuedOnMeta,
        issuedOn.isAcceptableOrUnknown(data['issued_on']!, _issuedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_issuedOnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReceipt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReceipt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_id'],
      )!,
      leaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lease_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      balanceAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}balance_after'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      issuedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}issued_on'],
      )!,
    );
  }

  @override
  $ReceiptsTable createAlias(String alias) {
    return $ReceiptsTable(attachedDatabase, alias);
  }
}

class LocalReceipt extends DataClass implements Insertable<LocalReceipt> {
  final String id;
  final String organisationId;
  final String paymentId;
  final String leaseId;
  final String number;
  final String balanceAfter;
  final String currency;
  final String issuedOn;
  const LocalReceipt({
    required this.id,
    required this.organisationId,
    required this.paymentId,
    required this.leaseId,
    required this.number,
    required this.balanceAfter,
    required this.currency,
    required this.issuedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['payment_id'] = Variable<String>(paymentId);
    map['lease_id'] = Variable<String>(leaseId);
    map['number'] = Variable<String>(number);
    map['balance_after'] = Variable<String>(balanceAfter);
    map['currency'] = Variable<String>(currency);
    map['issued_on'] = Variable<String>(issuedOn);
    return map;
  }

  ReceiptsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      paymentId: Value(paymentId),
      leaseId: Value(leaseId),
      number: Value(number),
      balanceAfter: Value(balanceAfter),
      currency: Value(currency),
      issuedOn: Value(issuedOn),
    );
  }

  factory LocalReceipt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReceipt(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      paymentId: serializer.fromJson<String>(json['paymentId']),
      leaseId: serializer.fromJson<String>(json['leaseId']),
      number: serializer.fromJson<String>(json['number']),
      balanceAfter: serializer.fromJson<String>(json['balanceAfter']),
      currency: serializer.fromJson<String>(json['currency']),
      issuedOn: serializer.fromJson<String>(json['issuedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'paymentId': serializer.toJson<String>(paymentId),
      'leaseId': serializer.toJson<String>(leaseId),
      'number': serializer.toJson<String>(number),
      'balanceAfter': serializer.toJson<String>(balanceAfter),
      'currency': serializer.toJson<String>(currency),
      'issuedOn': serializer.toJson<String>(issuedOn),
    };
  }

  LocalReceipt copyWith({
    String? id,
    String? organisationId,
    String? paymentId,
    String? leaseId,
    String? number,
    String? balanceAfter,
    String? currency,
    String? issuedOn,
  }) => LocalReceipt(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    paymentId: paymentId ?? this.paymentId,
    leaseId: leaseId ?? this.leaseId,
    number: number ?? this.number,
    balanceAfter: balanceAfter ?? this.balanceAfter,
    currency: currency ?? this.currency,
    issuedOn: issuedOn ?? this.issuedOn,
  );
  LocalReceipt copyWithCompanion(ReceiptsCompanion data) {
    return LocalReceipt(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      leaseId: data.leaseId.present ? data.leaseId.value : this.leaseId,
      number: data.number.present ? data.number.value : this.number,
      balanceAfter: data.balanceAfter.present
          ? data.balanceAfter.value
          : this.balanceAfter,
      currency: data.currency.present ? data.currency.value : this.currency,
      issuedOn: data.issuedOn.present ? data.issuedOn.value : this.issuedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReceipt(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('paymentId: $paymentId, ')
          ..write('leaseId: $leaseId, ')
          ..write('number: $number, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('currency: $currency, ')
          ..write('issuedOn: $issuedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    paymentId,
    leaseId,
    number,
    balanceAfter,
    currency,
    issuedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReceipt &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.paymentId == this.paymentId &&
          other.leaseId == this.leaseId &&
          other.number == this.number &&
          other.balanceAfter == this.balanceAfter &&
          other.currency == this.currency &&
          other.issuedOn == this.issuedOn);
}

class ReceiptsCompanion extends UpdateCompanion<LocalReceipt> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> paymentId;
  final Value<String> leaseId;
  final Value<String> number;
  final Value<String> balanceAfter;
  final Value<String> currency;
  final Value<String> issuedOn;
  final Value<int> rowid;
  const ReceiptsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.leaseId = const Value.absent(),
    this.number = const Value.absent(),
    this.balanceAfter = const Value.absent(),
    this.currency = const Value.absent(),
    this.issuedOn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptsCompanion.insert({
    required String id,
    required String organisationId,
    required String paymentId,
    required String leaseId,
    required String number,
    required String balanceAfter,
    required String currency,
    required String issuedOn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       paymentId = Value(paymentId),
       leaseId = Value(leaseId),
       number = Value(number),
       balanceAfter = Value(balanceAfter),
       currency = Value(currency),
       issuedOn = Value(issuedOn);
  static Insertable<LocalReceipt> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? paymentId,
    Expression<String>? leaseId,
    Expression<String>? number,
    Expression<String>? balanceAfter,
    Expression<String>? currency,
    Expression<String>? issuedOn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (paymentId != null) 'payment_id': paymentId,
      if (leaseId != null) 'lease_id': leaseId,
      if (number != null) 'number': number,
      if (balanceAfter != null) 'balance_after': balanceAfter,
      if (currency != null) 'currency': currency,
      if (issuedOn != null) 'issued_on': issuedOn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? paymentId,
    Value<String>? leaseId,
    Value<String>? number,
    Value<String>? balanceAfter,
    Value<String>? currency,
    Value<String>? issuedOn,
    Value<int>? rowid,
  }) {
    return ReceiptsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      paymentId: paymentId ?? this.paymentId,
      leaseId: leaseId ?? this.leaseId,
      number: number ?? this.number,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      currency: currency ?? this.currency,
      issuedOn: issuedOn ?? this.issuedOn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<String>(paymentId.value);
    }
    if (leaseId.present) {
      map['lease_id'] = Variable<String>(leaseId.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (balanceAfter.present) {
      map['balance_after'] = Variable<String>(balanceAfter.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (issuedOn.present) {
      map['issued_on'] = Variable<String>(issuedOn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('paymentId: $paymentId, ')
          ..write('leaseId: $leaseId, ')
          ..write('number: $number, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('currency: $currency, ')
          ..write('issuedOn: $issuedOn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReversalsTable extends Reversals
    with TableInfo<$ReversalsTable, LocalReversal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReversalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _invoiceIdMeta = const VerificationMeta(
    'invoiceId',
  );
  @override
  late final GeneratedColumn<String> invoiceId = GeneratedColumn<String>(
    'invoice_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paymentIdMeta = const VerificationMeta(
    'paymentId',
  );
  @override
  late final GeneratedColumn<String> paymentId = GeneratedColumn<String>(
    'payment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reversedOnMeta = const VerificationMeta(
    'reversedOn',
  );
  @override
  late final GeneratedColumn<String> reversedOn = GeneratedColumn<String>(
    'reversed_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  @override
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    invoiceId,
    paymentId,
    reason,
    reversedOn,
    madeAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reversals';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReversal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('invoice_id')) {
      context.handle(
        _invoiceIdMeta,
        invoiceId.isAcceptableOrUnknown(data['invoice_id']!, _invoiceIdMeta),
      );
    }
    if (data.containsKey('payment_id')) {
      context.handle(
        _paymentIdMeta,
        paymentId.isAcceptableOrUnknown(data['payment_id']!, _paymentIdMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('reversed_on')) {
      context.handle(
        _reversedOnMeta,
        reversedOn.isAcceptableOrUnknown(data['reversed_on']!, _reversedOnMeta),
      );
    } else if (isInserting) {
      context.missing(_reversedOnMeta);
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReversal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReversal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      invoiceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_id'],
      ),
      paymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_id'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      reversedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reversed_on'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      ),
    );
  }

  @override
  $ReversalsTable createAlias(String alias) {
    return $ReversalsTable(attachedDatabase, alias);
  }
}

class LocalReversal extends DataClass implements Insertable<LocalReversal> {
  final String id;
  final String organisationId;
  final String? invoiceId;
  final String? paymentId;
  final String reason;
  final String reversedOn;
  final int? madeAt;
  const LocalReversal({
    required this.id,
    required this.organisationId,
    this.invoiceId,
    this.paymentId,
    required this.reason,
    required this.reversedOn,
    this.madeAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    if (!nullToAbsent || invoiceId != null) {
      map['invoice_id'] = Variable<String>(invoiceId);
    }
    if (!nullToAbsent || paymentId != null) {
      map['payment_id'] = Variable<String>(paymentId);
    }
    map['reason'] = Variable<String>(reason);
    map['reversed_on'] = Variable<String>(reversedOn);
    if (!nullToAbsent || madeAt != null) {
      map['made_at'] = Variable<int>(madeAt);
    }
    return map;
  }

  ReversalsCompanion toCompanion(bool nullToAbsent) {
    return ReversalsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      invoiceId: invoiceId == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceId),
      paymentId: paymentId == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentId),
      reason: Value(reason),
      reversedOn: Value(reversedOn),
      madeAt: madeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(madeAt),
    );
  }

  factory LocalReversal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReversal(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      invoiceId: serializer.fromJson<String?>(json['invoiceId']),
      paymentId: serializer.fromJson<String?>(json['paymentId']),
      reason: serializer.fromJson<String>(json['reason']),
      reversedOn: serializer.fromJson<String>(json['reversedOn']),
      madeAt: serializer.fromJson<int?>(json['madeAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'invoiceId': serializer.toJson<String?>(invoiceId),
      'paymentId': serializer.toJson<String?>(paymentId),
      'reason': serializer.toJson<String>(reason),
      'reversedOn': serializer.toJson<String>(reversedOn),
      'madeAt': serializer.toJson<int?>(madeAt),
    };
  }

  LocalReversal copyWith({
    String? id,
    String? organisationId,
    Value<String?> invoiceId = const Value.absent(),
    Value<String?> paymentId = const Value.absent(),
    String? reason,
    String? reversedOn,
    Value<int?> madeAt = const Value.absent(),
  }) => LocalReversal(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    invoiceId: invoiceId.present ? invoiceId.value : this.invoiceId,
    paymentId: paymentId.present ? paymentId.value : this.paymentId,
    reason: reason ?? this.reason,
    reversedOn: reversedOn ?? this.reversedOn,
    madeAt: madeAt.present ? madeAt.value : this.madeAt,
  );
  LocalReversal copyWithCompanion(ReversalsCompanion data) {
    return LocalReversal(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      invoiceId: data.invoiceId.present ? data.invoiceId.value : this.invoiceId,
      paymentId: data.paymentId.present ? data.paymentId.value : this.paymentId,
      reason: data.reason.present ? data.reason.value : this.reason,
      reversedOn: data.reversedOn.present
          ? data.reversedOn.value
          : this.reversedOn,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReversal(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('paymentId: $paymentId, ')
          ..write('reason: $reason, ')
          ..write('reversedOn: $reversedOn, ')
          ..write('madeAt: $madeAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    invoiceId,
    paymentId,
    reason,
    reversedOn,
    madeAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReversal &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.invoiceId == this.invoiceId &&
          other.paymentId == this.paymentId &&
          other.reason == this.reason &&
          other.reversedOn == this.reversedOn &&
          other.madeAt == this.madeAt);
}

class ReversalsCompanion extends UpdateCompanion<LocalReversal> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String?> invoiceId;
  final Value<String?> paymentId;
  final Value<String> reason;
  final Value<String> reversedOn;
  final Value<int?> madeAt;
  final Value<int> rowid;
  const ReversalsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.invoiceId = const Value.absent(),
    this.paymentId = const Value.absent(),
    this.reason = const Value.absent(),
    this.reversedOn = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReversalsCompanion.insert({
    required String id,
    required String organisationId,
    this.invoiceId = const Value.absent(),
    this.paymentId = const Value.absent(),
    required String reason,
    required String reversedOn,
    this.madeAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       reason = Value(reason),
       reversedOn = Value(reversedOn);
  static Insertable<LocalReversal> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? invoiceId,
    Expression<String>? paymentId,
    Expression<String>? reason,
    Expression<String>? reversedOn,
    Expression<int>? madeAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (invoiceId != null) 'invoice_id': invoiceId,
      if (paymentId != null) 'payment_id': paymentId,
      if (reason != null) 'reason': reason,
      if (reversedOn != null) 'reversed_on': reversedOn,
      if (madeAt != null) 'made_at': madeAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReversalsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String?>? invoiceId,
    Value<String?>? paymentId,
    Value<String>? reason,
    Value<String>? reversedOn,
    Value<int?>? madeAt,
    Value<int>? rowid,
  }) {
    return ReversalsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      invoiceId: invoiceId ?? this.invoiceId,
      paymentId: paymentId ?? this.paymentId,
      reason: reason ?? this.reason,
      reversedOn: reversedOn ?? this.reversedOn,
      madeAt: madeAt ?? this.madeAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (invoiceId.present) {
      map['invoice_id'] = Variable<String>(invoiceId.value);
    }
    if (paymentId.present) {
      map['payment_id'] = Variable<String>(paymentId.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (reversedOn.present) {
      map['reversed_on'] = Variable<String>(reversedOn.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReversalsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('invoiceId: $invoiceId, ')
          ..write('paymentId: $paymentId, ')
          ..write('reason: $reason, ')
          ..write('reversedOn: $reversedOn, ')
          ..write('madeAt: $madeAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTable extends Notifications
    with TableInfo<$NotificationsTable, LocalNotification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetEntityMeta = const VerificationMeta(
    'targetEntity',
  );
  @override
  late final GeneratedColumn<String> targetEntity = GeneratedColumn<String>(
    'target_entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _targetIdMeta = const VerificationMeta(
    'targetId',
  );
  @override
  late final GeneratedColumn<String> targetId = GeneratedColumn<String>(
    'target_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _refusedMeta = const VerificationMeta(
    'refused',
  );
  @override
  late final GeneratedColumn<String> refused = GeneratedColumn<String>(
    'refused',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readAtMeta = const VerificationMeta('readAt');
  @override
  late final GeneratedColumn<int> readAt = GeneratedColumn<int>(
    'read_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    category,
    organisationId,
    details,
    targetEntity,
    targetId,
    refused,
    createdAt,
    readAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalNotification> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    } else if (isInserting) {
      context.missing(_detailsMeta);
    }
    if (data.containsKey('target_entity')) {
      context.handle(
        _targetEntityMeta,
        targetEntity.isAcceptableOrUnknown(
          data['target_entity']!,
          _targetEntityMeta,
        ),
      );
    }
    if (data.containsKey('target_id')) {
      context.handle(
        _targetIdMeta,
        targetId.isAcceptableOrUnknown(data['target_id']!, _targetIdMeta),
      );
    }
    if (data.containsKey('refused')) {
      context.handle(
        _refusedMeta,
        refused.isAcceptableOrUnknown(data['refused']!, _refusedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('read_at')) {
      context.handle(
        _readAtMeta,
        readAt.isAcceptableOrUnknown(data['read_at']!, _readAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalNotification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalNotification(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      ),
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      )!,
      targetEntity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_entity'],
      )!,
      targetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_id'],
      )!,
      refused: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}refused'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      readAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}read_at'],
      ),
    );
  }

  @override
  $NotificationsTable createAlias(String alias) {
    return $NotificationsTable(attachedDatabase, alias);
  }
}

class LocalNotification extends DataClass
    implements Insertable<LocalNotification> {
  final String id;
  final String kind;

  /// Its notification channel on the phone (money, reminders, ...).
  final String category;
  final String? organisationId;

  /// The values the text is written from, as the server sends them (JSON).
  final String details;

  /// The record a tap opens, as sync names it.
  final String targetEntity;
  final String targetId;

  /// For a change of this person's that the server refused: what they typed
  /// and what the server had (JSON), while the server keeps it (50 days).
  final String? refused;

  /// When it was made and read, in milliseconds since 1970.
  final int createdAt;
  final int? readAt;
  const LocalNotification({
    required this.id,
    required this.kind,
    required this.category,
    this.organisationId,
    required this.details,
    required this.targetEntity,
    required this.targetId,
    this.refused,
    required this.createdAt,
    this.readAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || organisationId != null) {
      map['organisation_id'] = Variable<String>(organisationId);
    }
    map['details'] = Variable<String>(details);
    map['target_entity'] = Variable<String>(targetEntity);
    map['target_id'] = Variable<String>(targetId);
    if (!nullToAbsent || refused != null) {
      map['refused'] = Variable<String>(refused);
    }
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || readAt != null) {
      map['read_at'] = Variable<int>(readAt);
    }
    return map;
  }

  NotificationsCompanion toCompanion(bool nullToAbsent) {
    return NotificationsCompanion(
      id: Value(id),
      kind: Value(kind),
      category: Value(category),
      organisationId: organisationId == null && nullToAbsent
          ? const Value.absent()
          : Value(organisationId),
      details: Value(details),
      targetEntity: Value(targetEntity),
      targetId: Value(targetId),
      refused: refused == null && nullToAbsent
          ? const Value.absent()
          : Value(refused),
      createdAt: Value(createdAt),
      readAt: readAt == null && nullToAbsent
          ? const Value.absent()
          : Value(readAt),
    );
  }

  factory LocalNotification.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalNotification(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      category: serializer.fromJson<String>(json['category']),
      organisationId: serializer.fromJson<String?>(json['organisationId']),
      details: serializer.fromJson<String>(json['details']),
      targetEntity: serializer.fromJson<String>(json['targetEntity']),
      targetId: serializer.fromJson<String>(json['targetId']),
      refused: serializer.fromJson<String?>(json['refused']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      readAt: serializer.fromJson<int?>(json['readAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'category': serializer.toJson<String>(category),
      'organisationId': serializer.toJson<String?>(organisationId),
      'details': serializer.toJson<String>(details),
      'targetEntity': serializer.toJson<String>(targetEntity),
      'targetId': serializer.toJson<String>(targetId),
      'refused': serializer.toJson<String?>(refused),
      'createdAt': serializer.toJson<int>(createdAt),
      'readAt': serializer.toJson<int?>(readAt),
    };
  }

  LocalNotification copyWith({
    String? id,
    String? kind,
    String? category,
    Value<String?> organisationId = const Value.absent(),
    String? details,
    String? targetEntity,
    String? targetId,
    Value<String?> refused = const Value.absent(),
    int? createdAt,
    Value<int?> readAt = const Value.absent(),
  }) => LocalNotification(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    category: category ?? this.category,
    organisationId: organisationId.present
        ? organisationId.value
        : this.organisationId,
    details: details ?? this.details,
    targetEntity: targetEntity ?? this.targetEntity,
    targetId: targetId ?? this.targetId,
    refused: refused.present ? refused.value : this.refused,
    createdAt: createdAt ?? this.createdAt,
    readAt: readAt.present ? readAt.value : this.readAt,
  );
  LocalNotification copyWithCompanion(NotificationsCompanion data) {
    return LocalNotification(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      category: data.category.present ? data.category.value : this.category,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      details: data.details.present ? data.details.value : this.details,
      targetEntity: data.targetEntity.present
          ? data.targetEntity.value
          : this.targetEntity,
      targetId: data.targetId.present ? data.targetId.value : this.targetId,
      refused: data.refused.present ? data.refused.value : this.refused,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      readAt: data.readAt.present ? data.readAt.value : this.readAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalNotification(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('category: $category, ')
          ..write('organisationId: $organisationId, ')
          ..write('details: $details, ')
          ..write('targetEntity: $targetEntity, ')
          ..write('targetId: $targetId, ')
          ..write('refused: $refused, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    category,
    organisationId,
    details,
    targetEntity,
    targetId,
    refused,
    createdAt,
    readAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalNotification &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.category == this.category &&
          other.organisationId == this.organisationId &&
          other.details == this.details &&
          other.targetEntity == this.targetEntity &&
          other.targetId == this.targetId &&
          other.refused == this.refused &&
          other.createdAt == this.createdAt &&
          other.readAt == this.readAt);
}

class NotificationsCompanion extends UpdateCompanion<LocalNotification> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> category;
  final Value<String?> organisationId;
  final Value<String> details;
  final Value<String> targetEntity;
  final Value<String> targetId;
  final Value<String?> refused;
  final Value<int> createdAt;
  final Value<int?> readAt;
  final Value<int> rowid;
  const NotificationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.category = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.details = const Value.absent(),
    this.targetEntity = const Value.absent(),
    this.targetId = const Value.absent(),
    this.refused = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsCompanion.insert({
    required String id,
    required String kind,
    required String category,
    this.organisationId = const Value.absent(),
    required String details,
    this.targetEntity = const Value.absent(),
    this.targetId = const Value.absent(),
    this.refused = const Value.absent(),
    required int createdAt,
    this.readAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       category = Value(category),
       details = Value(details),
       createdAt = Value(createdAt);
  static Insertable<LocalNotification> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? category,
    Expression<String>? organisationId,
    Expression<String>? details,
    Expression<String>? targetEntity,
    Expression<String>? targetId,
    Expression<String>? refused,
    Expression<int>? createdAt,
    Expression<int>? readAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (category != null) 'category': category,
      if (organisationId != null) 'organisation_id': organisationId,
      if (details != null) 'details': details,
      if (targetEntity != null) 'target_entity': targetEntity,
      if (targetId != null) 'target_id': targetId,
      if (refused != null) 'refused': refused,
      if (createdAt != null) 'created_at': createdAt,
      if (readAt != null) 'read_at': readAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? category,
    Value<String?>? organisationId,
    Value<String>? details,
    Value<String>? targetEntity,
    Value<String>? targetId,
    Value<String?>? refused,
    Value<int>? createdAt,
    Value<int?>? readAt,
    Value<int>? rowid,
  }) {
    return NotificationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      category: category ?? this.category,
      organisationId: organisationId ?? this.organisationId,
      details: details ?? this.details,
      targetEntity: targetEntity ?? this.targetEntity,
      targetId: targetId ?? this.targetId,
      refused: refused ?? this.refused,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (targetEntity.present) {
      map['target_entity'] = Variable<String>(targetEntity.value);
    }
    if (targetId.present) {
      map['target_id'] = Variable<String>(targetId.value);
    }
    if (refused.present) {
      map['refused'] = Variable<String>(refused.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (readAt.present) {
      map['read_at'] = Variable<int>(readAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('category: $category, ')
          ..write('organisationId: $organisationId, ')
          ..write('details: $details, ')
          ..write('targetEntity: $targetEntity, ')
          ..write('targetId: $targetId, ')
          ..write('refused: $refused, ')
          ..write('createdAt: $createdAt, ')
          ..write('readAt: $readAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepairRequestsTable extends RepairRequests
    with TableInfo<$RepairRequestsTable, LocalRepair> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leaseIdMeta = const VerificationMeta(
    'leaseId',
  );
  @override
  late final GeneratedColumn<String> leaseId = GeneratedColumn<String>(
    'lease_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportedByIdMeta = const VerificationMeta(
    'reportedById',
  );
  @override
  late final GeneratedColumn<String> reportedById = GeneratedColumn<String>(
    'reported_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportedByNameMeta = const VerificationMeta(
    'reportedByName',
  );
  @override
  late final GeneratedColumn<String> reportedByName = GeneratedColumn<String>(
    'reported_by_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urgencyMeta = const VerificationMeta(
    'urgency',
  );
  @override
  late final GeneratedColumn<String> urgency = GeneratedColumn<String>(
    'urgency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mayEnterMeta = const VerificationMeta(
    'mayEnter',
  );
  @override
  late final GeneratedColumn<bool> mayEnter = GeneratedColumn<bool>(
    'may_enter',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("may_enter" IN (0, 1))',
    ),
  );
  static const VerificationMeta _visitTimesMeta = const VerificationMeta(
    'visitTimes',
  );
  @override
  late final GeneratedColumn<String> visitTimes = GeneratedColumn<String>(
    'visit_times',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assigneeIdMeta = const VerificationMeta(
    'assigneeId',
  );
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
    'assignee_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _assigneeNameMeta = const VerificationMeta(
    'assigneeName',
  );
  @override
  late final GeneratedColumn<String> assigneeName = GeneratedColumn<String>(
    'assignee_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _workerPhoneMeta = const VerificationMeta(
    'workerPhone',
  );
  @override
  late final GeneratedColumn<String> workerPhone = GeneratedColumn<String>(
    'worker_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingCommentMeta = const VerificationMeta(
    'ratingComment',
  );
  @override
  late final GeneratedColumn<String> ratingComment = GeneratedColumn<String>(
    'rating_comment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    buildingId,
    unitId,
    leaseId,
    reportedById,
    reportedByName,
    category,
    urgency,
    description,
    mayEnter,
    visitTimes,
    status,
    assigneeId,
    assigneeName,
    workerPhone,
    rating,
    ratingComment,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repair_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRepair> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buildingIdMeta);
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    }
    if (data.containsKey('lease_id')) {
      context.handle(
        _leaseIdMeta,
        leaseId.isAcceptableOrUnknown(data['lease_id']!, _leaseIdMeta),
      );
    }
    if (data.containsKey('reported_by_id')) {
      context.handle(
        _reportedByIdMeta,
        reportedById.isAcceptableOrUnknown(
          data['reported_by_id']!,
          _reportedByIdMeta,
        ),
      );
    }
    if (data.containsKey('reported_by_name')) {
      context.handle(
        _reportedByNameMeta,
        reportedByName.isAcceptableOrUnknown(
          data['reported_by_name']!,
          _reportedByNameMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('urgency')) {
      context.handle(
        _urgencyMeta,
        urgency.isAcceptableOrUnknown(data['urgency']!, _urgencyMeta),
      );
    } else if (isInserting) {
      context.missing(_urgencyMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('may_enter')) {
      context.handle(
        _mayEnterMeta,
        mayEnter.isAcceptableOrUnknown(data['may_enter']!, _mayEnterMeta),
      );
    }
    if (data.containsKey('visit_times')) {
      context.handle(
        _visitTimesMeta,
        visitTimes.isAcceptableOrUnknown(data['visit_times']!, _visitTimesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
        _assigneeIdMeta,
        assigneeId.isAcceptableOrUnknown(data['assignee_id']!, _assigneeIdMeta),
      );
    }
    if (data.containsKey('assignee_name')) {
      context.handle(
        _assigneeNameMeta,
        assigneeName.isAcceptableOrUnknown(
          data['assignee_name']!,
          _assigneeNameMeta,
        ),
      );
    }
    if (data.containsKey('worker_phone')) {
      context.handle(
        _workerPhoneMeta,
        workerPhone.isAcceptableOrUnknown(
          data['worker_phone']!,
          _workerPhoneMeta,
        ),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('rating_comment')) {
      context.handle(
        _ratingCommentMeta,
        ratingComment.isAcceptableOrUnknown(
          data['rating_comment']!,
          _ratingCommentMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRepair map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRepair(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      ),
      leaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lease_id'],
      ),
      reportedById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_by_id'],
      ),
      reportedByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reported_by_name'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      urgency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}urgency'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      mayEnter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}may_enter'],
      ),
      visitTimes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}visit_times'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      assigneeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_id'],
      ),
      assigneeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_name'],
      )!,
      workerPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}worker_phone'],
      ),
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      ),
      ratingComment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating_comment'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RepairRequestsTable createAlias(String alias) {
    return $RepairRequestsTable(attachedDatabase, alias);
  }
}

class LocalRepair extends DataClass implements Insertable<LocalRepair> {
  final String id;
  final String organisationId;
  final String buildingId;
  final String? unitId;

  /// The lease running in the unit when it was reported; set by the server.
  final String? leaseId;
  final String? reportedById;
  final String reportedByName;
  final String category;
  final String urgency;
  final String description;
  final bool? mayEnter;
  final String visitTimes;
  final String status;

  /// A member's user ID, or none for a worker from outside (named below).
  final String? assigneeId;
  final String assigneeName;
  final String? workerPhone;
  final int? rating;
  final String ratingComment;

  /// When it was reported (ms).
  final int createdAt;
  const LocalRepair({
    required this.id,
    required this.organisationId,
    required this.buildingId,
    this.unitId,
    this.leaseId,
    this.reportedById,
    required this.reportedByName,
    required this.category,
    required this.urgency,
    required this.description,
    this.mayEnter,
    required this.visitTimes,
    required this.status,
    this.assigneeId,
    required this.assigneeName,
    this.workerPhone,
    this.rating,
    required this.ratingComment,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['building_id'] = Variable<String>(buildingId);
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    if (!nullToAbsent || leaseId != null) {
      map['lease_id'] = Variable<String>(leaseId);
    }
    if (!nullToAbsent || reportedById != null) {
      map['reported_by_id'] = Variable<String>(reportedById);
    }
    map['reported_by_name'] = Variable<String>(reportedByName);
    map['category'] = Variable<String>(category);
    map['urgency'] = Variable<String>(urgency);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || mayEnter != null) {
      map['may_enter'] = Variable<bool>(mayEnter);
    }
    map['visit_times'] = Variable<String>(visitTimes);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || assigneeId != null) {
      map['assignee_id'] = Variable<String>(assigneeId);
    }
    map['assignee_name'] = Variable<String>(assigneeName);
    if (!nullToAbsent || workerPhone != null) {
      map['worker_phone'] = Variable<String>(workerPhone);
    }
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<int>(rating);
    }
    map['rating_comment'] = Variable<String>(ratingComment);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  RepairRequestsCompanion toCompanion(bool nullToAbsent) {
    return RepairRequestsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      buildingId: Value(buildingId),
      unitId: unitId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitId),
      leaseId: leaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(leaseId),
      reportedById: reportedById == null && nullToAbsent
          ? const Value.absent()
          : Value(reportedById),
      reportedByName: Value(reportedByName),
      category: Value(category),
      urgency: Value(urgency),
      description: Value(description),
      mayEnter: mayEnter == null && nullToAbsent
          ? const Value.absent()
          : Value(mayEnter),
      visitTimes: Value(visitTimes),
      status: Value(status),
      assigneeId: assigneeId == null && nullToAbsent
          ? const Value.absent()
          : Value(assigneeId),
      assigneeName: Value(assigneeName),
      workerPhone: workerPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(workerPhone),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      ratingComment: Value(ratingComment),
      createdAt: Value(createdAt),
    );
  }

  factory LocalRepair.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRepair(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      buildingId: serializer.fromJson<String>(json['buildingId']),
      unitId: serializer.fromJson<String?>(json['unitId']),
      leaseId: serializer.fromJson<String?>(json['leaseId']),
      reportedById: serializer.fromJson<String?>(json['reportedById']),
      reportedByName: serializer.fromJson<String>(json['reportedByName']),
      category: serializer.fromJson<String>(json['category']),
      urgency: serializer.fromJson<String>(json['urgency']),
      description: serializer.fromJson<String>(json['description']),
      mayEnter: serializer.fromJson<bool?>(json['mayEnter']),
      visitTimes: serializer.fromJson<String>(json['visitTimes']),
      status: serializer.fromJson<String>(json['status']),
      assigneeId: serializer.fromJson<String?>(json['assigneeId']),
      assigneeName: serializer.fromJson<String>(json['assigneeName']),
      workerPhone: serializer.fromJson<String?>(json['workerPhone']),
      rating: serializer.fromJson<int?>(json['rating']),
      ratingComment: serializer.fromJson<String>(json['ratingComment']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'buildingId': serializer.toJson<String>(buildingId),
      'unitId': serializer.toJson<String?>(unitId),
      'leaseId': serializer.toJson<String?>(leaseId),
      'reportedById': serializer.toJson<String?>(reportedById),
      'reportedByName': serializer.toJson<String>(reportedByName),
      'category': serializer.toJson<String>(category),
      'urgency': serializer.toJson<String>(urgency),
      'description': serializer.toJson<String>(description),
      'mayEnter': serializer.toJson<bool?>(mayEnter),
      'visitTimes': serializer.toJson<String>(visitTimes),
      'status': serializer.toJson<String>(status),
      'assigneeId': serializer.toJson<String?>(assigneeId),
      'assigneeName': serializer.toJson<String>(assigneeName),
      'workerPhone': serializer.toJson<String?>(workerPhone),
      'rating': serializer.toJson<int?>(rating),
      'ratingComment': serializer.toJson<String>(ratingComment),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalRepair copyWith({
    String? id,
    String? organisationId,
    String? buildingId,
    Value<String?> unitId = const Value.absent(),
    Value<String?> leaseId = const Value.absent(),
    Value<String?> reportedById = const Value.absent(),
    String? reportedByName,
    String? category,
    String? urgency,
    String? description,
    Value<bool?> mayEnter = const Value.absent(),
    String? visitTimes,
    String? status,
    Value<String?> assigneeId = const Value.absent(),
    String? assigneeName,
    Value<String?> workerPhone = const Value.absent(),
    Value<int?> rating = const Value.absent(),
    String? ratingComment,
    int? createdAt,
  }) => LocalRepair(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    buildingId: buildingId ?? this.buildingId,
    unitId: unitId.present ? unitId.value : this.unitId,
    leaseId: leaseId.present ? leaseId.value : this.leaseId,
    reportedById: reportedById.present ? reportedById.value : this.reportedById,
    reportedByName: reportedByName ?? this.reportedByName,
    category: category ?? this.category,
    urgency: urgency ?? this.urgency,
    description: description ?? this.description,
    mayEnter: mayEnter.present ? mayEnter.value : this.mayEnter,
    visitTimes: visitTimes ?? this.visitTimes,
    status: status ?? this.status,
    assigneeId: assigneeId.present ? assigneeId.value : this.assigneeId,
    assigneeName: assigneeName ?? this.assigneeName,
    workerPhone: workerPhone.present ? workerPhone.value : this.workerPhone,
    rating: rating.present ? rating.value : this.rating,
    ratingComment: ratingComment ?? this.ratingComment,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalRepair copyWithCompanion(RepairRequestsCompanion data) {
    return LocalRepair(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      leaseId: data.leaseId.present ? data.leaseId.value : this.leaseId,
      reportedById: data.reportedById.present
          ? data.reportedById.value
          : this.reportedById,
      reportedByName: data.reportedByName.present
          ? data.reportedByName.value
          : this.reportedByName,
      category: data.category.present ? data.category.value : this.category,
      urgency: data.urgency.present ? data.urgency.value : this.urgency,
      description: data.description.present
          ? data.description.value
          : this.description,
      mayEnter: data.mayEnter.present ? data.mayEnter.value : this.mayEnter,
      visitTimes: data.visitTimes.present
          ? data.visitTimes.value
          : this.visitTimes,
      status: data.status.present ? data.status.value : this.status,
      assigneeId: data.assigneeId.present
          ? data.assigneeId.value
          : this.assigneeId,
      assigneeName: data.assigneeName.present
          ? data.assigneeName.value
          : this.assigneeName,
      workerPhone: data.workerPhone.present
          ? data.workerPhone.value
          : this.workerPhone,
      rating: data.rating.present ? data.rating.value : this.rating,
      ratingComment: data.ratingComment.present
          ? data.ratingComment.value
          : this.ratingComment,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRepair(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('unitId: $unitId, ')
          ..write('leaseId: $leaseId, ')
          ..write('reportedById: $reportedById, ')
          ..write('reportedByName: $reportedByName, ')
          ..write('category: $category, ')
          ..write('urgency: $urgency, ')
          ..write('description: $description, ')
          ..write('mayEnter: $mayEnter, ')
          ..write('visitTimes: $visitTimes, ')
          ..write('status: $status, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('workerPhone: $workerPhone, ')
          ..write('rating: $rating, ')
          ..write('ratingComment: $ratingComment, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    buildingId,
    unitId,
    leaseId,
    reportedById,
    reportedByName,
    category,
    urgency,
    description,
    mayEnter,
    visitTimes,
    status,
    assigneeId,
    assigneeName,
    workerPhone,
    rating,
    ratingComment,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRepair &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.buildingId == this.buildingId &&
          other.unitId == this.unitId &&
          other.leaseId == this.leaseId &&
          other.reportedById == this.reportedById &&
          other.reportedByName == this.reportedByName &&
          other.category == this.category &&
          other.urgency == this.urgency &&
          other.description == this.description &&
          other.mayEnter == this.mayEnter &&
          other.visitTimes == this.visitTimes &&
          other.status == this.status &&
          other.assigneeId == this.assigneeId &&
          other.assigneeName == this.assigneeName &&
          other.workerPhone == this.workerPhone &&
          other.rating == this.rating &&
          other.ratingComment == this.ratingComment &&
          other.createdAt == this.createdAt);
}

class RepairRequestsCompanion extends UpdateCompanion<LocalRepair> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> buildingId;
  final Value<String?> unitId;
  final Value<String?> leaseId;
  final Value<String?> reportedById;
  final Value<String> reportedByName;
  final Value<String> category;
  final Value<String> urgency;
  final Value<String> description;
  final Value<bool?> mayEnter;
  final Value<String> visitTimes;
  final Value<String> status;
  final Value<String?> assigneeId;
  final Value<String> assigneeName;
  final Value<String?> workerPhone;
  final Value<int?> rating;
  final Value<String> ratingComment;
  final Value<int> createdAt;
  final Value<int> rowid;
  const RepairRequestsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.leaseId = const Value.absent(),
    this.reportedById = const Value.absent(),
    this.reportedByName = const Value.absent(),
    this.category = const Value.absent(),
    this.urgency = const Value.absent(),
    this.description = const Value.absent(),
    this.mayEnter = const Value.absent(),
    this.visitTimes = const Value.absent(),
    this.status = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.workerPhone = const Value.absent(),
    this.rating = const Value.absent(),
    this.ratingComment = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepairRequestsCompanion.insert({
    required String id,
    required String organisationId,
    required String buildingId,
    this.unitId = const Value.absent(),
    this.leaseId = const Value.absent(),
    this.reportedById = const Value.absent(),
    this.reportedByName = const Value.absent(),
    required String category,
    required String urgency,
    required String description,
    this.mayEnter = const Value.absent(),
    this.visitTimes = const Value.absent(),
    required String status,
    this.assigneeId = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.workerPhone = const Value.absent(),
    this.rating = const Value.absent(),
    this.ratingComment = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       buildingId = Value(buildingId),
       category = Value(category),
       urgency = Value(urgency),
       description = Value(description),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<LocalRepair> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? buildingId,
    Expression<String>? unitId,
    Expression<String>? leaseId,
    Expression<String>? reportedById,
    Expression<String>? reportedByName,
    Expression<String>? category,
    Expression<String>? urgency,
    Expression<String>? description,
    Expression<bool>? mayEnter,
    Expression<String>? visitTimes,
    Expression<String>? status,
    Expression<String>? assigneeId,
    Expression<String>? assigneeName,
    Expression<String>? workerPhone,
    Expression<int>? rating,
    Expression<String>? ratingComment,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (buildingId != null) 'building_id': buildingId,
      if (unitId != null) 'unit_id': unitId,
      if (leaseId != null) 'lease_id': leaseId,
      if (reportedById != null) 'reported_by_id': reportedById,
      if (reportedByName != null) 'reported_by_name': reportedByName,
      if (category != null) 'category': category,
      if (urgency != null) 'urgency': urgency,
      if (description != null) 'description': description,
      if (mayEnter != null) 'may_enter': mayEnter,
      if (visitTimes != null) 'visit_times': visitTimes,
      if (status != null) 'status': status,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (assigneeName != null) 'assignee_name': assigneeName,
      if (workerPhone != null) 'worker_phone': workerPhone,
      if (rating != null) 'rating': rating,
      if (ratingComment != null) 'rating_comment': ratingComment,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepairRequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? buildingId,
    Value<String?>? unitId,
    Value<String?>? leaseId,
    Value<String?>? reportedById,
    Value<String>? reportedByName,
    Value<String>? category,
    Value<String>? urgency,
    Value<String>? description,
    Value<bool?>? mayEnter,
    Value<String>? visitTimes,
    Value<String>? status,
    Value<String?>? assigneeId,
    Value<String>? assigneeName,
    Value<String?>? workerPhone,
    Value<int?>? rating,
    Value<String>? ratingComment,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return RepairRequestsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      buildingId: buildingId ?? this.buildingId,
      unitId: unitId ?? this.unitId,
      leaseId: leaseId ?? this.leaseId,
      reportedById: reportedById ?? this.reportedById,
      reportedByName: reportedByName ?? this.reportedByName,
      category: category ?? this.category,
      urgency: urgency ?? this.urgency,
      description: description ?? this.description,
      mayEnter: mayEnter ?? this.mayEnter,
      visitTimes: visitTimes ?? this.visitTimes,
      status: status ?? this.status,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeName: assigneeName ?? this.assigneeName,
      workerPhone: workerPhone ?? this.workerPhone,
      rating: rating ?? this.rating,
      ratingComment: ratingComment ?? this.ratingComment,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (leaseId.present) {
      map['lease_id'] = Variable<String>(leaseId.value);
    }
    if (reportedById.present) {
      map['reported_by_id'] = Variable<String>(reportedById.value);
    }
    if (reportedByName.present) {
      map['reported_by_name'] = Variable<String>(reportedByName.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (urgency.present) {
      map['urgency'] = Variable<String>(urgency.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (mayEnter.present) {
      map['may_enter'] = Variable<bool>(mayEnter.value);
    }
    if (visitTimes.present) {
      map['visit_times'] = Variable<String>(visitTimes.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (assigneeName.present) {
      map['assignee_name'] = Variable<String>(assigneeName.value);
    }
    if (workerPhone.present) {
      map['worker_phone'] = Variable<String>(workerPhone.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (ratingComment.present) {
      map['rating_comment'] = Variable<String>(ratingComment.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairRequestsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('unitId: $unitId, ')
          ..write('leaseId: $leaseId, ')
          ..write('reportedById: $reportedById, ')
          ..write('reportedByName: $reportedByName, ')
          ..write('category: $category, ')
          ..write('urgency: $urgency, ')
          ..write('description: $description, ')
          ..write('mayEnter: $mayEnter, ')
          ..write('visitTimes: $visitTimes, ')
          ..write('status: $status, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('workerPhone: $workerPhone, ')
          ..write('rating: $rating, ')
          ..write('ratingComment: $ratingComment, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepairUpdatesTable extends RepairUpdates
    with TableInfo<$RepairUpdatesTable, LocalRepairUpdate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairUpdatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repairIdMeta = const VerificationMeta(
    'repairId',
  );
  @override
  late final GeneratedColumn<String> repairId = GeneratedColumn<String>(
    'repair_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _changesMeta = const VerificationMeta(
    'changes',
  );
  @override
  late final GeneratedColumn<String> changes = GeneratedColumn<String>(
    'changes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _assigneeNameMeta = const VerificationMeta(
    'assigneeName',
  );
  @override
  late final GeneratedColumn<String> assigneeName = GeneratedColumn<String>(
    'assignee_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _byNameMeta = const VerificationMeta('byName');
  @override
  late final GeneratedColumn<String> byName = GeneratedColumn<String>(
    'by_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    repairId,
    kind,
    note,
    changes,
    assigneeName,
    rating,
    byName,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repair_updates';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRepairUpdate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('repair_id')) {
      context.handle(
        _repairIdMeta,
        repairId.isAcceptableOrUnknown(data['repair_id']!, _repairIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repairIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('changes')) {
      context.handle(
        _changesMeta,
        changes.isAcceptableOrUnknown(data['changes']!, _changesMeta),
      );
    }
    if (data.containsKey('assignee_name')) {
      context.handle(
        _assigneeNameMeta,
        assigneeName.isAcceptableOrUnknown(
          data['assignee_name']!,
          _assigneeNameMeta,
        ),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('by_name')) {
      context.handle(
        _byNameMeta,
        byName.isAcceptableOrUnknown(data['by_name']!, _byNameMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRepairUpdate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRepairUpdate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      repairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repair_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      changes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changes'],
      )!,
      assigneeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_name'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      ),
      byName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}by_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RepairUpdatesTable createAlias(String alias) {
    return $RepairUpdatesTable(attachedDatabase, alias);
  }
}

class LocalRepairUpdate extends DataClass
    implements Insertable<LocalRepairUpdate> {
  final String id;
  final String organisationId;
  final String repairId;
  final String kind;
  final String note;

  /// For "changed": {"field": [before, after]}, as JSON.
  final String changes;
  final String assigneeName;
  final int? rating;
  final String byName;
  final int createdAt;
  const LocalRepairUpdate({
    required this.id,
    required this.organisationId,
    required this.repairId,
    required this.kind,
    required this.note,
    required this.changes,
    required this.assigneeName,
    this.rating,
    required this.byName,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['repair_id'] = Variable<String>(repairId);
    map['kind'] = Variable<String>(kind);
    map['note'] = Variable<String>(note);
    map['changes'] = Variable<String>(changes);
    map['assignee_name'] = Variable<String>(assigneeName);
    if (!nullToAbsent || rating != null) {
      map['rating'] = Variable<int>(rating);
    }
    map['by_name'] = Variable<String>(byName);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  RepairUpdatesCompanion toCompanion(bool nullToAbsent) {
    return RepairUpdatesCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      repairId: Value(repairId),
      kind: Value(kind),
      note: Value(note),
      changes: Value(changes),
      assigneeName: Value(assigneeName),
      rating: rating == null && nullToAbsent
          ? const Value.absent()
          : Value(rating),
      byName: Value(byName),
      createdAt: Value(createdAt),
    );
  }

  factory LocalRepairUpdate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRepairUpdate(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      repairId: serializer.fromJson<String>(json['repairId']),
      kind: serializer.fromJson<String>(json['kind']),
      note: serializer.fromJson<String>(json['note']),
      changes: serializer.fromJson<String>(json['changes']),
      assigneeName: serializer.fromJson<String>(json['assigneeName']),
      rating: serializer.fromJson<int?>(json['rating']),
      byName: serializer.fromJson<String>(json['byName']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'repairId': serializer.toJson<String>(repairId),
      'kind': serializer.toJson<String>(kind),
      'note': serializer.toJson<String>(note),
      'changes': serializer.toJson<String>(changes),
      'assigneeName': serializer.toJson<String>(assigneeName),
      'rating': serializer.toJson<int?>(rating),
      'byName': serializer.toJson<String>(byName),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalRepairUpdate copyWith({
    String? id,
    String? organisationId,
    String? repairId,
    String? kind,
    String? note,
    String? changes,
    String? assigneeName,
    Value<int?> rating = const Value.absent(),
    String? byName,
    int? createdAt,
  }) => LocalRepairUpdate(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    repairId: repairId ?? this.repairId,
    kind: kind ?? this.kind,
    note: note ?? this.note,
    changes: changes ?? this.changes,
    assigneeName: assigneeName ?? this.assigneeName,
    rating: rating.present ? rating.value : this.rating,
    byName: byName ?? this.byName,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalRepairUpdate copyWithCompanion(RepairUpdatesCompanion data) {
    return LocalRepairUpdate(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      repairId: data.repairId.present ? data.repairId.value : this.repairId,
      kind: data.kind.present ? data.kind.value : this.kind,
      note: data.note.present ? data.note.value : this.note,
      changes: data.changes.present ? data.changes.value : this.changes,
      assigneeName: data.assigneeName.present
          ? data.assigneeName.value
          : this.assigneeName,
      rating: data.rating.present ? data.rating.value : this.rating,
      byName: data.byName.present ? data.byName.value : this.byName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRepairUpdate(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('repairId: $repairId, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('changes: $changes, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('rating: $rating, ')
          ..write('byName: $byName, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    repairId,
    kind,
    note,
    changes,
    assigneeName,
    rating,
    byName,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRepairUpdate &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.repairId == this.repairId &&
          other.kind == this.kind &&
          other.note == this.note &&
          other.changes == this.changes &&
          other.assigneeName == this.assigneeName &&
          other.rating == this.rating &&
          other.byName == this.byName &&
          other.createdAt == this.createdAt);
}

class RepairUpdatesCompanion extends UpdateCompanion<LocalRepairUpdate> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> repairId;
  final Value<String> kind;
  final Value<String> note;
  final Value<String> changes;
  final Value<String> assigneeName;
  final Value<int?> rating;
  final Value<String> byName;
  final Value<int> createdAt;
  final Value<int> rowid;
  const RepairUpdatesCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.repairId = const Value.absent(),
    this.kind = const Value.absent(),
    this.note = const Value.absent(),
    this.changes = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.rating = const Value.absent(),
    this.byName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepairUpdatesCompanion.insert({
    required String id,
    required String organisationId,
    required String repairId,
    required String kind,
    this.note = const Value.absent(),
    this.changes = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.rating = const Value.absent(),
    this.byName = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       repairId = Value(repairId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<LocalRepairUpdate> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? repairId,
    Expression<String>? kind,
    Expression<String>? note,
    Expression<String>? changes,
    Expression<String>? assigneeName,
    Expression<int>? rating,
    Expression<String>? byName,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (repairId != null) 'repair_id': repairId,
      if (kind != null) 'kind': kind,
      if (note != null) 'note': note,
      if (changes != null) 'changes': changes,
      if (assigneeName != null) 'assignee_name': assigneeName,
      if (rating != null) 'rating': rating,
      if (byName != null) 'by_name': byName,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepairUpdatesCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? repairId,
    Value<String>? kind,
    Value<String>? note,
    Value<String>? changes,
    Value<String>? assigneeName,
    Value<int?>? rating,
    Value<String>? byName,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return RepairUpdatesCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      repairId: repairId ?? this.repairId,
      kind: kind ?? this.kind,
      note: note ?? this.note,
      changes: changes ?? this.changes,
      assigneeName: assigneeName ?? this.assigneeName,
      rating: rating ?? this.rating,
      byName: byName ?? this.byName,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (repairId.present) {
      map['repair_id'] = Variable<String>(repairId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (changes.present) {
      map['changes'] = Variable<String>(changes.value);
    }
    if (assigneeName.present) {
      map['assignee_name'] = Variable<String>(assigneeName.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (byName.present) {
      map['by_name'] = Variable<String>(byName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairUpdatesCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('repairId: $repairId, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('changes: $changes, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('rating: $rating, ')
          ..write('byName: $byName, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepairPhotosTable extends RepairPhotos
    with TableInfo<$RepairPhotosTable, LocalRepairPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repairIdMeta = const VerificationMeta(
    'repairId',
  );
  @override
  late final GeneratedColumn<String> repairId = GeneratedColumn<String>(
    'repair_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadedByIdMeta = const VerificationMeta(
    'uploadedById',
  );
  @override
  late final GeneratedColumn<String> uploadedById = GeneratedColumn<String>(
    'uploaded_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    repairId,
    stage,
    width,
    height,
    position,
    uploadedById,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repair_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalRepairPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('repair_id')) {
      context.handle(
        _repairIdMeta,
        repairId.isAcceptableOrUnknown(data['repair_id']!, _repairIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repairIdMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('uploaded_by_id')) {
      context.handle(
        _uploadedByIdMeta,
        uploadedById.isAcceptableOrUnknown(
          data['uploaded_by_id']!,
          _uploadedByIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalRepairPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalRepairPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      repairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repair_id'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      uploadedById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uploaded_by_id'],
      ),
    );
  }

  @override
  $RepairPhotosTable createAlias(String alias) {
    return $RepairPhotosTable(attachedDatabase, alias);
  }
}

class LocalRepairPhoto extends DataClass
    implements Insertable<LocalRepairPhoto> {
  final String id;
  final String organisationId;
  final String repairId;
  final String stage;
  final int width;
  final int height;
  final int position;
  final String? uploadedById;
  const LocalRepairPhoto({
    required this.id,
    required this.organisationId,
    required this.repairId,
    required this.stage,
    required this.width,
    required this.height,
    required this.position,
    this.uploadedById,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['repair_id'] = Variable<String>(repairId);
    map['stage'] = Variable<String>(stage);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || uploadedById != null) {
      map['uploaded_by_id'] = Variable<String>(uploadedById);
    }
    return map;
  }

  RepairPhotosCompanion toCompanion(bool nullToAbsent) {
    return RepairPhotosCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      repairId: Value(repairId),
      stage: Value(stage),
      width: Value(width),
      height: Value(height),
      position: Value(position),
      uploadedById: uploadedById == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedById),
    );
  }

  factory LocalRepairPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalRepairPhoto(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      repairId: serializer.fromJson<String>(json['repairId']),
      stage: serializer.fromJson<String>(json['stage']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      position: serializer.fromJson<int>(json['position']),
      uploadedById: serializer.fromJson<String?>(json['uploadedById']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'repairId': serializer.toJson<String>(repairId),
      'stage': serializer.toJson<String>(stage),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'position': serializer.toJson<int>(position),
      'uploadedById': serializer.toJson<String?>(uploadedById),
    };
  }

  LocalRepairPhoto copyWith({
    String? id,
    String? organisationId,
    String? repairId,
    String? stage,
    int? width,
    int? height,
    int? position,
    Value<String?> uploadedById = const Value.absent(),
  }) => LocalRepairPhoto(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    repairId: repairId ?? this.repairId,
    stage: stage ?? this.stage,
    width: width ?? this.width,
    height: height ?? this.height,
    position: position ?? this.position,
    uploadedById: uploadedById.present ? uploadedById.value : this.uploadedById,
  );
  LocalRepairPhoto copyWithCompanion(RepairPhotosCompanion data) {
    return LocalRepairPhoto(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      repairId: data.repairId.present ? data.repairId.value : this.repairId,
      stage: data.stage.present ? data.stage.value : this.stage,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      position: data.position.present ? data.position.value : this.position,
      uploadedById: data.uploadedById.present
          ? data.uploadedById.value
          : this.uploadedById,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalRepairPhoto(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('repairId: $repairId, ')
          ..write('stage: $stage, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position, ')
          ..write('uploadedById: $uploadedById')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    repairId,
    stage,
    width,
    height,
    position,
    uploadedById,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalRepairPhoto &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.repairId == this.repairId &&
          other.stage == this.stage &&
          other.width == this.width &&
          other.height == this.height &&
          other.position == this.position &&
          other.uploadedById == this.uploadedById);
}

class RepairPhotosCompanion extends UpdateCompanion<LocalRepairPhoto> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> repairId;
  final Value<String> stage;
  final Value<int> width;
  final Value<int> height;
  final Value<int> position;
  final Value<String?> uploadedById;
  final Value<int> rowid;
  const RepairPhotosCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.repairId = const Value.absent(),
    this.stage = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.position = const Value.absent(),
    this.uploadedById = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepairPhotosCompanion.insert({
    required String id,
    required String organisationId,
    required String repairId,
    required String stage,
    required int width,
    required int height,
    required int position,
    this.uploadedById = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       repairId = Value(repairId),
       stage = Value(stage),
       width = Value(width),
       height = Value(height),
       position = Value(position);
  static Insertable<LocalRepairPhoto> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? repairId,
    Expression<String>? stage,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? position,
    Expression<String>? uploadedById,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (repairId != null) 'repair_id': repairId,
      if (stage != null) 'stage': stage,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (position != null) 'position': position,
      if (uploadedById != null) 'uploaded_by_id': uploadedById,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepairPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? repairId,
    Value<String>? stage,
    Value<int>? width,
    Value<int>? height,
    Value<int>? position,
    Value<String?>? uploadedById,
    Value<int>? rowid,
  }) {
    return RepairPhotosCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      repairId: repairId ?? this.repairId,
      stage: stage ?? this.stage,
      width: width ?? this.width,
      height: height ?? this.height,
      position: position ?? this.position,
      uploadedById: uploadedById ?? this.uploadedById,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (repairId.present) {
      map['repair_id'] = Variable<String>(repairId.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (uploadedById.present) {
      map['uploaded_by_id'] = Variable<String>(uploadedById.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairPhotosCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('repairId: $repairId, ')
          ..write('stage: $stage, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position, ')
          ..write('uploadedById: $uploadedById, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses
    with TableInfo<$ExpensesTable, LocalExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _repairIdMeta = const VerificationMeta(
    'repairId',
  );
  @override
  late final GeneratedColumn<String> repairId = GeneratedColumn<String>(
    'repair_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<String> amount = GeneratedColumn<String>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidOnMeta = const VerificationMeta('paidOn');
  @override
  late final GeneratedColumn<String> paidOn = GeneratedColumn<String>(
    'paid_on',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidToMeta = const VerificationMeta('paidTo');
  @override
  late final GeneratedColumn<String> paidTo = GeneratedColumn<String>(
    'paid_to',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _reversesMeta = const VerificationMeta(
    'reverses',
  );
  @override
  late final GeneratedColumn<String> reverses = GeneratedColumn<String>(
    'reverses',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _madeAtMeta = const VerificationMeta('madeAt');
  @override
  late final GeneratedColumn<int> madeAt = GeneratedColumn<int>(
    'made_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    buildingId,
    unitId,
    repairId,
    category,
    amount,
    currency,
    paidOn,
    method,
    paidTo,
    note,
    reverses,
    reason,
    madeAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    }
    if (data.containsKey('repair_id')) {
      context.handle(
        _repairIdMeta,
        repairId.isAcceptableOrUnknown(data['repair_id']!, _repairIdMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('paid_on')) {
      context.handle(
        _paidOnMeta,
        paidOn.isAcceptableOrUnknown(data['paid_on']!, _paidOnMeta),
      );
    } else if (isInserting) {
      context.missing(_paidOnMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('paid_to')) {
      context.handle(
        _paidToMeta,
        paidTo.isAcceptableOrUnknown(data['paid_to']!, _paidToMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('reverses')) {
      context.handle(
        _reversesMeta,
        reverses.isAcceptableOrUnknown(data['reverses']!, _reversesMeta),
      );
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('made_at')) {
      context.handle(
        _madeAtMeta,
        madeAt.isAcceptableOrUnknown(data['made_at']!, _madeAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalExpense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      ),
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      ),
      repairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repair_id'],
      ),
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      paidOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_on'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      paidTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_to'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      reverses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses'],
      ),
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      madeAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}made_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class LocalExpense extends DataClass implements Insertable<LocalExpense> {
  final String id;
  final String organisationId;
  final String? buildingId;
  final String? unitId;
  final String? repairId;
  final String category;
  final String amount;
  final String currency;
  final String paidOn;
  final String method;
  final String paidTo;
  final String note;
  final String? reverses;
  final String reason;
  final int? madeAt;
  final int createdAt;
  const LocalExpense({
    required this.id,
    required this.organisationId,
    this.buildingId,
    this.unitId,
    this.repairId,
    required this.category,
    required this.amount,
    required this.currency,
    required this.paidOn,
    required this.method,
    required this.paidTo,
    required this.note,
    this.reverses,
    required this.reason,
    this.madeAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    if (!nullToAbsent || buildingId != null) {
      map['building_id'] = Variable<String>(buildingId);
    }
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    if (!nullToAbsent || repairId != null) {
      map['repair_id'] = Variable<String>(repairId);
    }
    map['category'] = Variable<String>(category);
    map['amount'] = Variable<String>(amount);
    map['currency'] = Variable<String>(currency);
    map['paid_on'] = Variable<String>(paidOn);
    map['method'] = Variable<String>(method);
    map['paid_to'] = Variable<String>(paidTo);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || reverses != null) {
      map['reverses'] = Variable<String>(reverses);
    }
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || madeAt != null) {
      map['made_at'] = Variable<int>(madeAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      buildingId: buildingId == null && nullToAbsent
          ? const Value.absent()
          : Value(buildingId),
      unitId: unitId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitId),
      repairId: repairId == null && nullToAbsent
          ? const Value.absent()
          : Value(repairId),
      category: Value(category),
      amount: Value(amount),
      currency: Value(currency),
      paidOn: Value(paidOn),
      method: Value(method),
      paidTo: Value(paidTo),
      note: Value(note),
      reverses: reverses == null && nullToAbsent
          ? const Value.absent()
          : Value(reverses),
      reason: Value(reason),
      madeAt: madeAt == null && nullToAbsent
          ? const Value.absent()
          : Value(madeAt),
      createdAt: Value(createdAt),
    );
  }

  factory LocalExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalExpense(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      buildingId: serializer.fromJson<String?>(json['buildingId']),
      unitId: serializer.fromJson<String?>(json['unitId']),
      repairId: serializer.fromJson<String?>(json['repairId']),
      category: serializer.fromJson<String>(json['category']),
      amount: serializer.fromJson<String>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      paidOn: serializer.fromJson<String>(json['paidOn']),
      method: serializer.fromJson<String>(json['method']),
      paidTo: serializer.fromJson<String>(json['paidTo']),
      note: serializer.fromJson<String>(json['note']),
      reverses: serializer.fromJson<String?>(json['reverses']),
      reason: serializer.fromJson<String>(json['reason']),
      madeAt: serializer.fromJson<int?>(json['madeAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'buildingId': serializer.toJson<String?>(buildingId),
      'unitId': serializer.toJson<String?>(unitId),
      'repairId': serializer.toJson<String?>(repairId),
      'category': serializer.toJson<String>(category),
      'amount': serializer.toJson<String>(amount),
      'currency': serializer.toJson<String>(currency),
      'paidOn': serializer.toJson<String>(paidOn),
      'method': serializer.toJson<String>(method),
      'paidTo': serializer.toJson<String>(paidTo),
      'note': serializer.toJson<String>(note),
      'reverses': serializer.toJson<String?>(reverses),
      'reason': serializer.toJson<String>(reason),
      'madeAt': serializer.toJson<int?>(madeAt),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalExpense copyWith({
    String? id,
    String? organisationId,
    Value<String?> buildingId = const Value.absent(),
    Value<String?> unitId = const Value.absent(),
    Value<String?> repairId = const Value.absent(),
    String? category,
    String? amount,
    String? currency,
    String? paidOn,
    String? method,
    String? paidTo,
    String? note,
    Value<String?> reverses = const Value.absent(),
    String? reason,
    Value<int?> madeAt = const Value.absent(),
    int? createdAt,
  }) => LocalExpense(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    buildingId: buildingId.present ? buildingId.value : this.buildingId,
    unitId: unitId.present ? unitId.value : this.unitId,
    repairId: repairId.present ? repairId.value : this.repairId,
    category: category ?? this.category,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    paidOn: paidOn ?? this.paidOn,
    method: method ?? this.method,
    paidTo: paidTo ?? this.paidTo,
    note: note ?? this.note,
    reverses: reverses.present ? reverses.value : this.reverses,
    reason: reason ?? this.reason,
    madeAt: madeAt.present ? madeAt.value : this.madeAt,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalExpense copyWithCompanion(ExpensesCompanion data) {
    return LocalExpense(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      repairId: data.repairId.present ? data.repairId.value : this.repairId,
      category: data.category.present ? data.category.value : this.category,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      paidOn: data.paidOn.present ? data.paidOn.value : this.paidOn,
      method: data.method.present ? data.method.value : this.method,
      paidTo: data.paidTo.present ? data.paidTo.value : this.paidTo,
      note: data.note.present ? data.note.value : this.note,
      reverses: data.reverses.present ? data.reverses.value : this.reverses,
      reason: data.reason.present ? data.reason.value : this.reason,
      madeAt: data.madeAt.present ? data.madeAt.value : this.madeAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalExpense(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('unitId: $unitId, ')
          ..write('repairId: $repairId, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('paidOn: $paidOn, ')
          ..write('method: $method, ')
          ..write('paidTo: $paidTo, ')
          ..write('note: $note, ')
          ..write('reverses: $reverses, ')
          ..write('reason: $reason, ')
          ..write('madeAt: $madeAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    buildingId,
    unitId,
    repairId,
    category,
    amount,
    currency,
    paidOn,
    method,
    paidTo,
    note,
    reverses,
    reason,
    madeAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalExpense &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.buildingId == this.buildingId &&
          other.unitId == this.unitId &&
          other.repairId == this.repairId &&
          other.category == this.category &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.paidOn == this.paidOn &&
          other.method == this.method &&
          other.paidTo == this.paidTo &&
          other.note == this.note &&
          other.reverses == this.reverses &&
          other.reason == this.reason &&
          other.madeAt == this.madeAt &&
          other.createdAt == this.createdAt);
}

class ExpensesCompanion extends UpdateCompanion<LocalExpense> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String?> buildingId;
  final Value<String?> unitId;
  final Value<String?> repairId;
  final Value<String> category;
  final Value<String> amount;
  final Value<String> currency;
  final Value<String> paidOn;
  final Value<String> method;
  final Value<String> paidTo;
  final Value<String> note;
  final Value<String?> reverses;
  final Value<String> reason;
  final Value<int?> madeAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.repairId = const Value.absent(),
    this.category = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.paidOn = const Value.absent(),
    this.method = const Value.absent(),
    this.paidTo = const Value.absent(),
    this.note = const Value.absent(),
    this.reverses = const Value.absent(),
    this.reason = const Value.absent(),
    this.madeAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensesCompanion.insert({
    required String id,
    required String organisationId,
    this.buildingId = const Value.absent(),
    this.unitId = const Value.absent(),
    this.repairId = const Value.absent(),
    required String category,
    required String amount,
    required String currency,
    required String paidOn,
    required String method,
    this.paidTo = const Value.absent(),
    this.note = const Value.absent(),
    this.reverses = const Value.absent(),
    this.reason = const Value.absent(),
    this.madeAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       category = Value(category),
       amount = Value(amount),
       currency = Value(currency),
       paidOn = Value(paidOn),
       method = Value(method),
       createdAt = Value(createdAt);
  static Insertable<LocalExpense> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? buildingId,
    Expression<String>? unitId,
    Expression<String>? repairId,
    Expression<String>? category,
    Expression<String>? amount,
    Expression<String>? currency,
    Expression<String>? paidOn,
    Expression<String>? method,
    Expression<String>? paidTo,
    Expression<String>? note,
    Expression<String>? reverses,
    Expression<String>? reason,
    Expression<int>? madeAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (buildingId != null) 'building_id': buildingId,
      if (unitId != null) 'unit_id': unitId,
      if (repairId != null) 'repair_id': repairId,
      if (category != null) 'category': category,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (paidOn != null) 'paid_on': paidOn,
      if (method != null) 'method': method,
      if (paidTo != null) 'paid_to': paidTo,
      if (note != null) 'note': note,
      if (reverses != null) 'reverses': reverses,
      if (reason != null) 'reason': reason,
      if (madeAt != null) 'made_at': madeAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String?>? buildingId,
    Value<String?>? unitId,
    Value<String?>? repairId,
    Value<String>? category,
    Value<String>? amount,
    Value<String>? currency,
    Value<String>? paidOn,
    Value<String>? method,
    Value<String>? paidTo,
    Value<String>? note,
    Value<String?>? reverses,
    Value<String>? reason,
    Value<int?>? madeAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      buildingId: buildingId ?? this.buildingId,
      unitId: unitId ?? this.unitId,
      repairId: repairId ?? this.repairId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paidOn: paidOn ?? this.paidOn,
      method: method ?? this.method,
      paidTo: paidTo ?? this.paidTo,
      note: note ?? this.note,
      reverses: reverses ?? this.reverses,
      reason: reason ?? this.reason,
      madeAt: madeAt ?? this.madeAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (repairId.present) {
      map['repair_id'] = Variable<String>(repairId.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (amount.present) {
      map['amount'] = Variable<String>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (paidOn.present) {
      map['paid_on'] = Variable<String>(paidOn.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (paidTo.present) {
      map['paid_to'] = Variable<String>(paidTo.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (reverses.present) {
      map['reverses'] = Variable<String>(reverses.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (madeAt.present) {
      map['made_at'] = Variable<int>(madeAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('unitId: $unitId, ')
          ..write('repairId: $repairId, ')
          ..write('category: $category, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('paidOn: $paidOn, ')
          ..write('method: $method, ')
          ..write('paidTo: $paidTo, ')
          ..write('note: $note, ')
          ..write('reverses: $reverses, ')
          ..write('reason: $reason, ')
          ..write('madeAt: $madeAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpensePhotosTable extends ExpensePhotos
    with TableInfo<$ExpensePhotosTable, LocalExpensePhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensePhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expenseIdMeta = const VerificationMeta(
    'expenseId',
  );
  @override
  late final GeneratedColumn<String> expenseId = GeneratedColumn<String>(
    'expense_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadedByIdMeta = const VerificationMeta(
    'uploadedById',
  );
  @override
  late final GeneratedColumn<String> uploadedById = GeneratedColumn<String>(
    'uploaded_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    expenseId,
    width,
    height,
    position,
    uploadedById,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalExpensePhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('expense_id')) {
      context.handle(
        _expenseIdMeta,
        expenseId.isAcceptableOrUnknown(data['expense_id']!, _expenseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_expenseIdMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('uploaded_by_id')) {
      context.handle(
        _uploadedByIdMeta,
        uploadedById.isAcceptableOrUnknown(
          data['uploaded_by_id']!,
          _uploadedByIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalExpensePhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalExpensePhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      expenseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expense_id'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      uploadedById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uploaded_by_id'],
      ),
    );
  }

  @override
  $ExpensePhotosTable createAlias(String alias) {
    return $ExpensePhotosTable(attachedDatabase, alias);
  }
}

class LocalExpensePhoto extends DataClass
    implements Insertable<LocalExpensePhoto> {
  final String id;
  final String organisationId;
  final String expenseId;
  final int width;
  final int height;
  final int position;
  final String? uploadedById;
  const LocalExpensePhoto({
    required this.id,
    required this.organisationId,
    required this.expenseId,
    required this.width,
    required this.height,
    required this.position,
    this.uploadedById,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['expense_id'] = Variable<String>(expenseId);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || uploadedById != null) {
      map['uploaded_by_id'] = Variable<String>(uploadedById);
    }
    return map;
  }

  ExpensePhotosCompanion toCompanion(bool nullToAbsent) {
    return ExpensePhotosCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      expenseId: Value(expenseId),
      width: Value(width),
      height: Value(height),
      position: Value(position),
      uploadedById: uploadedById == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedById),
    );
  }

  factory LocalExpensePhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalExpensePhoto(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      expenseId: serializer.fromJson<String>(json['expenseId']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      position: serializer.fromJson<int>(json['position']),
      uploadedById: serializer.fromJson<String?>(json['uploadedById']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'expenseId': serializer.toJson<String>(expenseId),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'position': serializer.toJson<int>(position),
      'uploadedById': serializer.toJson<String?>(uploadedById),
    };
  }

  LocalExpensePhoto copyWith({
    String? id,
    String? organisationId,
    String? expenseId,
    int? width,
    int? height,
    int? position,
    Value<String?> uploadedById = const Value.absent(),
  }) => LocalExpensePhoto(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    expenseId: expenseId ?? this.expenseId,
    width: width ?? this.width,
    height: height ?? this.height,
    position: position ?? this.position,
    uploadedById: uploadedById.present ? uploadedById.value : this.uploadedById,
  );
  LocalExpensePhoto copyWithCompanion(ExpensePhotosCompanion data) {
    return LocalExpensePhoto(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      expenseId: data.expenseId.present ? data.expenseId.value : this.expenseId,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      position: data.position.present ? data.position.value : this.position,
      uploadedById: data.uploadedById.present
          ? data.uploadedById.value
          : this.uploadedById,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalExpensePhoto(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('expenseId: $expenseId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position, ')
          ..write('uploadedById: $uploadedById')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    expenseId,
    width,
    height,
    position,
    uploadedById,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalExpensePhoto &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.expenseId == this.expenseId &&
          other.width == this.width &&
          other.height == this.height &&
          other.position == this.position &&
          other.uploadedById == this.uploadedById);
}

class ExpensePhotosCompanion extends UpdateCompanion<LocalExpensePhoto> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> expenseId;
  final Value<int> width;
  final Value<int> height;
  final Value<int> position;
  final Value<String?> uploadedById;
  final Value<int> rowid;
  const ExpensePhotosCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.expenseId = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.position = const Value.absent(),
    this.uploadedById = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExpensePhotosCompanion.insert({
    required String id,
    required String organisationId,
    required String expenseId,
    required int width,
    required int height,
    required int position,
    this.uploadedById = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       expenseId = Value(expenseId),
       width = Value(width),
       height = Value(height),
       position = Value(position);
  static Insertable<LocalExpensePhoto> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? expenseId,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? position,
    Expression<String>? uploadedById,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (expenseId != null) 'expense_id': expenseId,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (position != null) 'position': position,
      if (uploadedById != null) 'uploaded_by_id': uploadedById,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExpensePhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? expenseId,
    Value<int>? width,
    Value<int>? height,
    Value<int>? position,
    Value<String?>? uploadedById,
    Value<int>? rowid,
  }) {
    return ExpensePhotosCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      expenseId: expenseId ?? this.expenseId,
      width: width ?? this.width,
      height: height ?? this.height,
      position: position ?? this.position,
      uploadedById: uploadedById ?? this.uploadedById,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (expenseId.present) {
      map['expense_id'] = Variable<String>(expenseId.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (uploadedById.present) {
      map['uploaded_by_id'] = Variable<String>(uploadedById.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensePhotosCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('expenseId: $expenseId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position, ')
          ..write('uploadedById: $uploadedById, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasksTable extends Tasks with TableInfo<$TasksTable, LocalTask> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingNameMeta = const VerificationMeta(
    'buildingName',
  );
  @override
  late final GeneratedColumn<String> buildingName = GeneratedColumn<String>(
    'building_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _unitIdMeta = const VerificationMeta('unitId');
  @override
  late final GeneratedColumn<String> unitId = GeneratedColumn<String>(
    'unit_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitNameMeta = const VerificationMeta(
    'unitName',
  );
  @override
  late final GeneratedColumn<String> unitName = GeneratedColumn<String>(
    'unit_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detailsMeta = const VerificationMeta(
    'details',
  );
  @override
  late final GeneratedColumn<String> details = GeneratedColumn<String>(
    'details',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _assigneeIdMeta = const VerificationMeta(
    'assigneeId',
  );
  @override
  late final GeneratedColumn<String> assigneeId = GeneratedColumn<String>(
    'assignee_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assigneeNameMeta = const VerificationMeta(
    'assigneeName',
  );
  @override
  late final GeneratedColumn<String> assigneeName = GeneratedColumn<String>(
    'assignee_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _dueOnMeta = const VerificationMeta('dueOn');
  @override
  late final GeneratedColumn<String> dueOn = GeneratedColumn<String>(
    'due_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoNeededMeta = const VerificationMeta(
    'photoNeeded',
  );
  @override
  late final GeneratedColumn<bool> photoNeeded = GeneratedColumn<bool>(
    'photo_needed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("photo_needed" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdByIdMeta = const VerificationMeta(
    'createdById',
  );
  @override
  late final GeneratedColumn<String> createdById = GeneratedColumn<String>(
    'created_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByNameMeta = const VerificationMeta(
    'createdByName',
  );
  @override
  late final GeneratedColumn<String> createdByName = GeneratedColumn<String>(
    'created_by_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    buildingId,
    buildingName,
    unitId,
    unitName,
    title,
    details,
    assigneeId,
    assigneeName,
    dueOn,
    photoNeeded,
    status,
    createdById,
    createdByName,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tasks';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTask> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buildingIdMeta);
    }
    if (data.containsKey('building_name')) {
      context.handle(
        _buildingNameMeta,
        buildingName.isAcceptableOrUnknown(
          data['building_name']!,
          _buildingNameMeta,
        ),
      );
    }
    if (data.containsKey('unit_id')) {
      context.handle(
        _unitIdMeta,
        unitId.isAcceptableOrUnknown(data['unit_id']!, _unitIdMeta),
      );
    }
    if (data.containsKey('unit_name')) {
      context.handle(
        _unitNameMeta,
        unitName.isAcceptableOrUnknown(data['unit_name']!, _unitNameMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('details')) {
      context.handle(
        _detailsMeta,
        details.isAcceptableOrUnknown(data['details']!, _detailsMeta),
      );
    }
    if (data.containsKey('assignee_id')) {
      context.handle(
        _assigneeIdMeta,
        assigneeId.isAcceptableOrUnknown(data['assignee_id']!, _assigneeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assigneeIdMeta);
    }
    if (data.containsKey('assignee_name')) {
      context.handle(
        _assigneeNameMeta,
        assigneeName.isAcceptableOrUnknown(
          data['assignee_name']!,
          _assigneeNameMeta,
        ),
      );
    }
    if (data.containsKey('due_on')) {
      context.handle(
        _dueOnMeta,
        dueOn.isAcceptableOrUnknown(data['due_on']!, _dueOnMeta),
      );
    }
    if (data.containsKey('photo_needed')) {
      context.handle(
        _photoNeededMeta,
        photoNeeded.isAcceptableOrUnknown(
          data['photo_needed']!,
          _photoNeededMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('created_by_id')) {
      context.handle(
        _createdByIdMeta,
        createdById.isAcceptableOrUnknown(
          data['created_by_id']!,
          _createdByIdMeta,
        ),
      );
    }
    if (data.containsKey('created_by_name')) {
      context.handle(
        _createdByNameMeta,
        createdByName.isAcceptableOrUnknown(
          data['created_by_name']!,
          _createdByNameMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTask map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTask(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      )!,
      buildingName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_name'],
      )!,
      unitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_id'],
      ),
      unitName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      details: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details'],
      )!,
      assigneeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_id'],
      )!,
      assigneeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_name'],
      )!,
      dueOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_on'],
      ),
      photoNeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}photo_needed'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_id'],
      ),
      createdByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TasksTable createAlias(String alias) {
    return $TasksTable(attachedDatabase, alias);
  }
}

class LocalTask extends DataClass implements Insertable<LocalTask> {
  final String id;
  final String organisationId;
  final String buildingId;
  final String buildingName;
  final String? unitId;
  final String unitName;
  final String title;
  final String details;
  final String assigneeId;
  final String assigneeName;

  /// The day it is due (YYYY-MM-DD), if any.
  final String? dueOn;
  final bool photoNeeded;
  final String status;
  final String? createdById;
  final String createdByName;

  /// When it was given (ms).
  final int createdAt;
  const LocalTask({
    required this.id,
    required this.organisationId,
    required this.buildingId,
    required this.buildingName,
    this.unitId,
    required this.unitName,
    required this.title,
    required this.details,
    required this.assigneeId,
    required this.assigneeName,
    this.dueOn,
    required this.photoNeeded,
    required this.status,
    this.createdById,
    required this.createdByName,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['building_id'] = Variable<String>(buildingId);
    map['building_name'] = Variable<String>(buildingName);
    if (!nullToAbsent || unitId != null) {
      map['unit_id'] = Variable<String>(unitId);
    }
    map['unit_name'] = Variable<String>(unitName);
    map['title'] = Variable<String>(title);
    map['details'] = Variable<String>(details);
    map['assignee_id'] = Variable<String>(assigneeId);
    map['assignee_name'] = Variable<String>(assigneeName);
    if (!nullToAbsent || dueOn != null) {
      map['due_on'] = Variable<String>(dueOn);
    }
    map['photo_needed'] = Variable<bool>(photoNeeded);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || createdById != null) {
      map['created_by_id'] = Variable<String>(createdById);
    }
    map['created_by_name'] = Variable<String>(createdByName);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TasksCompanion toCompanion(bool nullToAbsent) {
    return TasksCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      buildingId: Value(buildingId),
      buildingName: Value(buildingName),
      unitId: unitId == null && nullToAbsent
          ? const Value.absent()
          : Value(unitId),
      unitName: Value(unitName),
      title: Value(title),
      details: Value(details),
      assigneeId: Value(assigneeId),
      assigneeName: Value(assigneeName),
      dueOn: dueOn == null && nullToAbsent
          ? const Value.absent()
          : Value(dueOn),
      photoNeeded: Value(photoNeeded),
      status: Value(status),
      createdById: createdById == null && nullToAbsent
          ? const Value.absent()
          : Value(createdById),
      createdByName: Value(createdByName),
      createdAt: Value(createdAt),
    );
  }

  factory LocalTask.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTask(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      buildingId: serializer.fromJson<String>(json['buildingId']),
      buildingName: serializer.fromJson<String>(json['buildingName']),
      unitId: serializer.fromJson<String?>(json['unitId']),
      unitName: serializer.fromJson<String>(json['unitName']),
      title: serializer.fromJson<String>(json['title']),
      details: serializer.fromJson<String>(json['details']),
      assigneeId: serializer.fromJson<String>(json['assigneeId']),
      assigneeName: serializer.fromJson<String>(json['assigneeName']),
      dueOn: serializer.fromJson<String?>(json['dueOn']),
      photoNeeded: serializer.fromJson<bool>(json['photoNeeded']),
      status: serializer.fromJson<String>(json['status']),
      createdById: serializer.fromJson<String?>(json['createdById']),
      createdByName: serializer.fromJson<String>(json['createdByName']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'buildingId': serializer.toJson<String>(buildingId),
      'buildingName': serializer.toJson<String>(buildingName),
      'unitId': serializer.toJson<String?>(unitId),
      'unitName': serializer.toJson<String>(unitName),
      'title': serializer.toJson<String>(title),
      'details': serializer.toJson<String>(details),
      'assigneeId': serializer.toJson<String>(assigneeId),
      'assigneeName': serializer.toJson<String>(assigneeName),
      'dueOn': serializer.toJson<String?>(dueOn),
      'photoNeeded': serializer.toJson<bool>(photoNeeded),
      'status': serializer.toJson<String>(status),
      'createdById': serializer.toJson<String?>(createdById),
      'createdByName': serializer.toJson<String>(createdByName),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalTask copyWith({
    String? id,
    String? organisationId,
    String? buildingId,
    String? buildingName,
    Value<String?> unitId = const Value.absent(),
    String? unitName,
    String? title,
    String? details,
    String? assigneeId,
    String? assigneeName,
    Value<String?> dueOn = const Value.absent(),
    bool? photoNeeded,
    String? status,
    Value<String?> createdById = const Value.absent(),
    String? createdByName,
    int? createdAt,
  }) => LocalTask(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    buildingId: buildingId ?? this.buildingId,
    buildingName: buildingName ?? this.buildingName,
    unitId: unitId.present ? unitId.value : this.unitId,
    unitName: unitName ?? this.unitName,
    title: title ?? this.title,
    details: details ?? this.details,
    assigneeId: assigneeId ?? this.assigneeId,
    assigneeName: assigneeName ?? this.assigneeName,
    dueOn: dueOn.present ? dueOn.value : this.dueOn,
    photoNeeded: photoNeeded ?? this.photoNeeded,
    status: status ?? this.status,
    createdById: createdById.present ? createdById.value : this.createdById,
    createdByName: createdByName ?? this.createdByName,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalTask copyWithCompanion(TasksCompanion data) {
    return LocalTask(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
      buildingName: data.buildingName.present
          ? data.buildingName.value
          : this.buildingName,
      unitId: data.unitId.present ? data.unitId.value : this.unitId,
      unitName: data.unitName.present ? data.unitName.value : this.unitName,
      title: data.title.present ? data.title.value : this.title,
      details: data.details.present ? data.details.value : this.details,
      assigneeId: data.assigneeId.present
          ? data.assigneeId.value
          : this.assigneeId,
      assigneeName: data.assigneeName.present
          ? data.assigneeName.value
          : this.assigneeName,
      dueOn: data.dueOn.present ? data.dueOn.value : this.dueOn,
      photoNeeded: data.photoNeeded.present
          ? data.photoNeeded.value
          : this.photoNeeded,
      status: data.status.present ? data.status.value : this.status,
      createdById: data.createdById.present
          ? data.createdById.value
          : this.createdById,
      createdByName: data.createdByName.present
          ? data.createdByName.value
          : this.createdByName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTask(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('buildingName: $buildingName, ')
          ..write('unitId: $unitId, ')
          ..write('unitName: $unitName, ')
          ..write('title: $title, ')
          ..write('details: $details, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('dueOn: $dueOn, ')
          ..write('photoNeeded: $photoNeeded, ')
          ..write('status: $status, ')
          ..write('createdById: $createdById, ')
          ..write('createdByName: $createdByName, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    buildingId,
    buildingName,
    unitId,
    unitName,
    title,
    details,
    assigneeId,
    assigneeName,
    dueOn,
    photoNeeded,
    status,
    createdById,
    createdByName,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTask &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.buildingId == this.buildingId &&
          other.buildingName == this.buildingName &&
          other.unitId == this.unitId &&
          other.unitName == this.unitName &&
          other.title == this.title &&
          other.details == this.details &&
          other.assigneeId == this.assigneeId &&
          other.assigneeName == this.assigneeName &&
          other.dueOn == this.dueOn &&
          other.photoNeeded == this.photoNeeded &&
          other.status == this.status &&
          other.createdById == this.createdById &&
          other.createdByName == this.createdByName &&
          other.createdAt == this.createdAt);
}

class TasksCompanion extends UpdateCompanion<LocalTask> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> buildingId;
  final Value<String> buildingName;
  final Value<String?> unitId;
  final Value<String> unitName;
  final Value<String> title;
  final Value<String> details;
  final Value<String> assigneeId;
  final Value<String> assigneeName;
  final Value<String?> dueOn;
  final Value<bool> photoNeeded;
  final Value<String> status;
  final Value<String?> createdById;
  final Value<String> createdByName;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TasksCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.buildingName = const Value.absent(),
    this.unitId = const Value.absent(),
    this.unitName = const Value.absent(),
    this.title = const Value.absent(),
    this.details = const Value.absent(),
    this.assigneeId = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.photoNeeded = const Value.absent(),
    this.status = const Value.absent(),
    this.createdById = const Value.absent(),
    this.createdByName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasksCompanion.insert({
    required String id,
    required String organisationId,
    required String buildingId,
    this.buildingName = const Value.absent(),
    this.unitId = const Value.absent(),
    this.unitName = const Value.absent(),
    required String title,
    this.details = const Value.absent(),
    required String assigneeId,
    this.assigneeName = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.photoNeeded = const Value.absent(),
    required String status,
    this.createdById = const Value.absent(),
    this.createdByName = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       buildingId = Value(buildingId),
       title = Value(title),
       assigneeId = Value(assigneeId),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<LocalTask> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? buildingId,
    Expression<String>? buildingName,
    Expression<String>? unitId,
    Expression<String>? unitName,
    Expression<String>? title,
    Expression<String>? details,
    Expression<String>? assigneeId,
    Expression<String>? assigneeName,
    Expression<String>? dueOn,
    Expression<bool>? photoNeeded,
    Expression<String>? status,
    Expression<String>? createdById,
    Expression<String>? createdByName,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (buildingId != null) 'building_id': buildingId,
      if (buildingName != null) 'building_name': buildingName,
      if (unitId != null) 'unit_id': unitId,
      if (unitName != null) 'unit_name': unitName,
      if (title != null) 'title': title,
      if (details != null) 'details': details,
      if (assigneeId != null) 'assignee_id': assigneeId,
      if (assigneeName != null) 'assignee_name': assigneeName,
      if (dueOn != null) 'due_on': dueOn,
      if (photoNeeded != null) 'photo_needed': photoNeeded,
      if (status != null) 'status': status,
      if (createdById != null) 'created_by_id': createdById,
      if (createdByName != null) 'created_by_name': createdByName,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasksCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? buildingId,
    Value<String>? buildingName,
    Value<String?>? unitId,
    Value<String>? unitName,
    Value<String>? title,
    Value<String>? details,
    Value<String>? assigneeId,
    Value<String>? assigneeName,
    Value<String?>? dueOn,
    Value<bool>? photoNeeded,
    Value<String>? status,
    Value<String?>? createdById,
    Value<String>? createdByName,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TasksCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      buildingId: buildingId ?? this.buildingId,
      buildingName: buildingName ?? this.buildingName,
      unitId: unitId ?? this.unitId,
      unitName: unitName ?? this.unitName,
      title: title ?? this.title,
      details: details ?? this.details,
      assigneeId: assigneeId ?? this.assigneeId,
      assigneeName: assigneeName ?? this.assigneeName,
      dueOn: dueOn ?? this.dueOn,
      photoNeeded: photoNeeded ?? this.photoNeeded,
      status: status ?? this.status,
      createdById: createdById ?? this.createdById,
      createdByName: createdByName ?? this.createdByName,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (buildingName.present) {
      map['building_name'] = Variable<String>(buildingName.value);
    }
    if (unitId.present) {
      map['unit_id'] = Variable<String>(unitId.value);
    }
    if (unitName.present) {
      map['unit_name'] = Variable<String>(unitName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (details.present) {
      map['details'] = Variable<String>(details.value);
    }
    if (assigneeId.present) {
      map['assignee_id'] = Variable<String>(assigneeId.value);
    }
    if (assigneeName.present) {
      map['assignee_name'] = Variable<String>(assigneeName.value);
    }
    if (dueOn.present) {
      map['due_on'] = Variable<String>(dueOn.value);
    }
    if (photoNeeded.present) {
      map['photo_needed'] = Variable<bool>(photoNeeded.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdById.present) {
      map['created_by_id'] = Variable<String>(createdById.value);
    }
    if (createdByName.present) {
      map['created_by_name'] = Variable<String>(createdByName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasksCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('buildingId: $buildingId, ')
          ..write('buildingName: $buildingName, ')
          ..write('unitId: $unitId, ')
          ..write('unitName: $unitName, ')
          ..write('title: $title, ')
          ..write('details: $details, ')
          ..write('assigneeId: $assigneeId, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('dueOn: $dueOn, ')
          ..write('photoNeeded: $photoNeeded, ')
          ..write('status: $status, ')
          ..write('createdById: $createdById, ')
          ..write('createdByName: $createdByName, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskUpdatesTable extends TaskUpdates
    with TableInfo<$TaskUpdatesTable, LocalTaskUpdate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskUpdatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _changesMeta = const VerificationMeta(
    'changes',
  );
  @override
  late final GeneratedColumn<String> changes = GeneratedColumn<String>(
    'changes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _assigneeNameMeta = const VerificationMeta(
    'assigneeName',
  );
  @override
  late final GeneratedColumn<String> assigneeName = GeneratedColumn<String>(
    'assignee_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _byNameMeta = const VerificationMeta('byName');
  @override
  late final GeneratedColumn<String> byName = GeneratedColumn<String>(
    'by_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    taskId,
    kind,
    note,
    changes,
    assigneeName,
    byName,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_updates';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTaskUpdate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('changes')) {
      context.handle(
        _changesMeta,
        changes.isAcceptableOrUnknown(data['changes']!, _changesMeta),
      );
    }
    if (data.containsKey('assignee_name')) {
      context.handle(
        _assigneeNameMeta,
        assigneeName.isAcceptableOrUnknown(
          data['assignee_name']!,
          _assigneeNameMeta,
        ),
      );
    }
    if (data.containsKey('by_name')) {
      context.handle(
        _byNameMeta,
        byName.isAcceptableOrUnknown(data['by_name']!, _byNameMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTaskUpdate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTaskUpdate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      changes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}changes'],
      )!,
      assigneeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}assignee_name'],
      )!,
      byName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}by_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TaskUpdatesTable createAlias(String alias) {
    return $TaskUpdatesTable(attachedDatabase, alias);
  }
}

class LocalTaskUpdate extends DataClass implements Insertable<LocalTaskUpdate> {
  final String id;
  final String organisationId;
  final String taskId;
  final String kind;
  final String note;

  /// For "changed": {"field": [before, after]}, as JSON.
  final String changes;
  final String assigneeName;
  final String byName;
  final int createdAt;
  const LocalTaskUpdate({
    required this.id,
    required this.organisationId,
    required this.taskId,
    required this.kind,
    required this.note,
    required this.changes,
    required this.assigneeName,
    required this.byName,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['task_id'] = Variable<String>(taskId);
    map['kind'] = Variable<String>(kind);
    map['note'] = Variable<String>(note);
    map['changes'] = Variable<String>(changes);
    map['assignee_name'] = Variable<String>(assigneeName);
    map['by_name'] = Variable<String>(byName);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  TaskUpdatesCompanion toCompanion(bool nullToAbsent) {
    return TaskUpdatesCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      taskId: Value(taskId),
      kind: Value(kind),
      note: Value(note),
      changes: Value(changes),
      assigneeName: Value(assigneeName),
      byName: Value(byName),
      createdAt: Value(createdAt),
    );
  }

  factory LocalTaskUpdate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTaskUpdate(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      taskId: serializer.fromJson<String>(json['taskId']),
      kind: serializer.fromJson<String>(json['kind']),
      note: serializer.fromJson<String>(json['note']),
      changes: serializer.fromJson<String>(json['changes']),
      assigneeName: serializer.fromJson<String>(json['assigneeName']),
      byName: serializer.fromJson<String>(json['byName']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'taskId': serializer.toJson<String>(taskId),
      'kind': serializer.toJson<String>(kind),
      'note': serializer.toJson<String>(note),
      'changes': serializer.toJson<String>(changes),
      'assigneeName': serializer.toJson<String>(assigneeName),
      'byName': serializer.toJson<String>(byName),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  LocalTaskUpdate copyWith({
    String? id,
    String? organisationId,
    String? taskId,
    String? kind,
    String? note,
    String? changes,
    String? assigneeName,
    String? byName,
    int? createdAt,
  }) => LocalTaskUpdate(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    taskId: taskId ?? this.taskId,
    kind: kind ?? this.kind,
    note: note ?? this.note,
    changes: changes ?? this.changes,
    assigneeName: assigneeName ?? this.assigneeName,
    byName: byName ?? this.byName,
    createdAt: createdAt ?? this.createdAt,
  );
  LocalTaskUpdate copyWithCompanion(TaskUpdatesCompanion data) {
    return LocalTaskUpdate(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      kind: data.kind.present ? data.kind.value : this.kind,
      note: data.note.present ? data.note.value : this.note,
      changes: data.changes.present ? data.changes.value : this.changes,
      assigneeName: data.assigneeName.present
          ? data.assigneeName.value
          : this.assigneeName,
      byName: data.byName.present ? data.byName.value : this.byName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTaskUpdate(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('taskId: $taskId, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('changes: $changes, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('byName: $byName, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    taskId,
    kind,
    note,
    changes,
    assigneeName,
    byName,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTaskUpdate &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.taskId == this.taskId &&
          other.kind == this.kind &&
          other.note == this.note &&
          other.changes == this.changes &&
          other.assigneeName == this.assigneeName &&
          other.byName == this.byName &&
          other.createdAt == this.createdAt);
}

class TaskUpdatesCompanion extends UpdateCompanion<LocalTaskUpdate> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> taskId;
  final Value<String> kind;
  final Value<String> note;
  final Value<String> changes;
  final Value<String> assigneeName;
  final Value<String> byName;
  final Value<int> createdAt;
  final Value<int> rowid;
  const TaskUpdatesCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.kind = const Value.absent(),
    this.note = const Value.absent(),
    this.changes = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.byName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskUpdatesCompanion.insert({
    required String id,
    required String organisationId,
    required String taskId,
    required String kind,
    this.note = const Value.absent(),
    this.changes = const Value.absent(),
    this.assigneeName = const Value.absent(),
    this.byName = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       taskId = Value(taskId),
       kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<LocalTaskUpdate> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? taskId,
    Expression<String>? kind,
    Expression<String>? note,
    Expression<String>? changes,
    Expression<String>? assigneeName,
    Expression<String>? byName,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (taskId != null) 'task_id': taskId,
      if (kind != null) 'kind': kind,
      if (note != null) 'note': note,
      if (changes != null) 'changes': changes,
      if (assigneeName != null) 'assignee_name': assigneeName,
      if (byName != null) 'by_name': byName,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskUpdatesCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? taskId,
    Value<String>? kind,
    Value<String>? note,
    Value<String>? changes,
    Value<String>? assigneeName,
    Value<String>? byName,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return TaskUpdatesCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      taskId: taskId ?? this.taskId,
      kind: kind ?? this.kind,
      note: note ?? this.note,
      changes: changes ?? this.changes,
      assigneeName: assigneeName ?? this.assigneeName,
      byName: byName ?? this.byName,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (changes.present) {
      map['changes'] = Variable<String>(changes.value);
    }
    if (assigneeName.present) {
      map['assignee_name'] = Variable<String>(assigneeName.value);
    }
    if (byName.present) {
      map['by_name'] = Variable<String>(byName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskUpdatesCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('taskId: $taskId, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('changes: $changes, ')
          ..write('assigneeName: $assigneeName, ')
          ..write('byName: $byName, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TaskPhotosTable extends TaskPhotos
    with TableInfo<$TaskPhotosTable, LocalTaskPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TaskPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taskIdMeta = const VerificationMeta('taskId');
  @override
  late final GeneratedColumn<String> taskId = GeneratedColumn<String>(
    'task_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uploadedByIdMeta = const VerificationMeta(
    'uploadedById',
  );
  @override
  late final GeneratedColumn<String> uploadedById = GeneratedColumn<String>(
    'uploaded_by_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    taskId,
    width,
    height,
    position,
    uploadedById,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'task_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalTaskPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('task_id')) {
      context.handle(
        _taskIdMeta,
        taskId.isAcceptableOrUnknown(data['task_id']!, _taskIdMeta),
      );
    } else if (isInserting) {
      context.missing(_taskIdMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('uploaded_by_id')) {
      context.handle(
        _uploadedByIdMeta,
        uploadedById.isAcceptableOrUnknown(
          data['uploaded_by_id']!,
          _uploadedByIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalTaskPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalTaskPhoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      taskId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}task_id'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      uploadedById: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uploaded_by_id'],
      ),
    );
  }

  @override
  $TaskPhotosTable createAlias(String alias) {
    return $TaskPhotosTable(attachedDatabase, alias);
  }
}

class LocalTaskPhoto extends DataClass implements Insertable<LocalTaskPhoto> {
  final String id;
  final String organisationId;
  final String taskId;
  final int width;
  final int height;
  final int position;
  final String? uploadedById;
  const LocalTaskPhoto({
    required this.id,
    required this.organisationId,
    required this.taskId,
    required this.width,
    required this.height,
    required this.position,
    this.uploadedById,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['task_id'] = Variable<String>(taskId);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || uploadedById != null) {
      map['uploaded_by_id'] = Variable<String>(uploadedById);
    }
    return map;
  }

  TaskPhotosCompanion toCompanion(bool nullToAbsent) {
    return TaskPhotosCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      taskId: Value(taskId),
      width: Value(width),
      height: Value(height),
      position: Value(position),
      uploadedById: uploadedById == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedById),
    );
  }

  factory LocalTaskPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalTaskPhoto(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      taskId: serializer.fromJson<String>(json['taskId']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      position: serializer.fromJson<int>(json['position']),
      uploadedById: serializer.fromJson<String?>(json['uploadedById']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'taskId': serializer.toJson<String>(taskId),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'position': serializer.toJson<int>(position),
      'uploadedById': serializer.toJson<String?>(uploadedById),
    };
  }

  LocalTaskPhoto copyWith({
    String? id,
    String? organisationId,
    String? taskId,
    int? width,
    int? height,
    int? position,
    Value<String?> uploadedById = const Value.absent(),
  }) => LocalTaskPhoto(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    taskId: taskId ?? this.taskId,
    width: width ?? this.width,
    height: height ?? this.height,
    position: position ?? this.position,
    uploadedById: uploadedById.present ? uploadedById.value : this.uploadedById,
  );
  LocalTaskPhoto copyWithCompanion(TaskPhotosCompanion data) {
    return LocalTaskPhoto(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      taskId: data.taskId.present ? data.taskId.value : this.taskId,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      position: data.position.present ? data.position.value : this.position,
      uploadedById: data.uploadedById.present
          ? data.uploadedById.value
          : this.uploadedById,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalTaskPhoto(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('taskId: $taskId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position, ')
          ..write('uploadedById: $uploadedById')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    organisationId,
    taskId,
    width,
    height,
    position,
    uploadedById,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalTaskPhoto &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.taskId == this.taskId &&
          other.width == this.width &&
          other.height == this.height &&
          other.position == this.position &&
          other.uploadedById == this.uploadedById);
}

class TaskPhotosCompanion extends UpdateCompanion<LocalTaskPhoto> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> taskId;
  final Value<int> width;
  final Value<int> height;
  final Value<int> position;
  final Value<String?> uploadedById;
  final Value<int> rowid;
  const TaskPhotosCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.taskId = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.position = const Value.absent(),
    this.uploadedById = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TaskPhotosCompanion.insert({
    required String id,
    required String organisationId,
    required String taskId,
    required int width,
    required int height,
    required int position,
    this.uploadedById = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       taskId = Value(taskId),
       width = Value(width),
       height = Value(height),
       position = Value(position);
  static Insertable<LocalTaskPhoto> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? taskId,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? position,
    Expression<String>? uploadedById,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (taskId != null) 'task_id': taskId,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (position != null) 'position': position,
      if (uploadedById != null) 'uploaded_by_id': uploadedById,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TaskPhotosCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? taskId,
    Value<int>? width,
    Value<int>? height,
    Value<int>? position,
    Value<String?>? uploadedById,
    Value<int>? rowid,
  }) {
    return TaskPhotosCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      taskId: taskId ?? this.taskId,
      width: width ?? this.width,
      height: height ?? this.height,
      position: position ?? this.position,
      uploadedById: uploadedById ?? this.uploadedById,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (taskId.present) {
      map['task_id'] = Variable<String>(taskId.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (uploadedById.present) {
      map['uploaded_by_id'] = Variable<String>(uploadedById.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TaskPhotosCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('taskId: $taskId, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('position: $position, ')
          ..write('uploadedById: $uploadedById, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BuildingAssignmentsTable extends BuildingAssignments
    with TableInfo<$BuildingAssignmentsTable, LocalBuildingAssignment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BuildingAssignmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buildingIdMeta = const VerificationMeta(
    'buildingId',
  );
  @override
  late final GeneratedColumn<String> buildingId = GeneratedColumn<String>(
    'building_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    membershipId,
    buildingId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'building_assignments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalBuildingAssignment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organisationIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('building_id')) {
      context.handle(
        _buildingIdMeta,
        buildingId.isAcceptableOrUnknown(data['building_id']!, _buildingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_buildingIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalBuildingAssignment map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalBuildingAssignment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      buildingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}building_id'],
      )!,
    );
  }

  @override
  $BuildingAssignmentsTable createAlias(String alias) {
    return $BuildingAssignmentsTable(attachedDatabase, alias);
  }
}

class LocalBuildingAssignment extends DataClass
    implements Insertable<LocalBuildingAssignment> {
  final String id;
  final String organisationId;
  final String membershipId;
  final String buildingId;
  const LocalBuildingAssignment({
    required this.id,
    required this.organisationId,
    required this.membershipId,
    required this.buildingId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['organisation_id'] = Variable<String>(organisationId);
    map['membership_id'] = Variable<String>(membershipId);
    map['building_id'] = Variable<String>(buildingId);
    return map;
  }

  BuildingAssignmentsCompanion toCompanion(bool nullToAbsent) {
    return BuildingAssignmentsCompanion(
      id: Value(id),
      organisationId: Value(organisationId),
      membershipId: Value(membershipId),
      buildingId: Value(buildingId),
    );
  }

  factory LocalBuildingAssignment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalBuildingAssignment(
      id: serializer.fromJson<String>(json['id']),
      organisationId: serializer.fromJson<String>(json['organisationId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      buildingId: serializer.fromJson<String>(json['buildingId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'organisationId': serializer.toJson<String>(organisationId),
      'membershipId': serializer.toJson<String>(membershipId),
      'buildingId': serializer.toJson<String>(buildingId),
    };
  }

  LocalBuildingAssignment copyWith({
    String? id,
    String? organisationId,
    String? membershipId,
    String? buildingId,
  }) => LocalBuildingAssignment(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    membershipId: membershipId ?? this.membershipId,
    buildingId: buildingId ?? this.buildingId,
  );
  LocalBuildingAssignment copyWithCompanion(BuildingAssignmentsCompanion data) {
    return LocalBuildingAssignment(
      id: data.id.present ? data.id.value : this.id,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      buildingId: data.buildingId.present
          ? data.buildingId.value
          : this.buildingId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalBuildingAssignment(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('membershipId: $membershipId, ')
          ..write('buildingId: $buildingId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, organisationId, membershipId, buildingId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalBuildingAssignment &&
          other.id == this.id &&
          other.organisationId == this.organisationId &&
          other.membershipId == this.membershipId &&
          other.buildingId == this.buildingId);
}

class BuildingAssignmentsCompanion
    extends UpdateCompanion<LocalBuildingAssignment> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String> membershipId;
  final Value<String> buildingId;
  final Value<int> rowid;
  const BuildingAssignmentsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.buildingId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BuildingAssignmentsCompanion.insert({
    required String id,
    required String organisationId,
    required String membershipId,
    required String buildingId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       organisationId = Value(organisationId),
       membershipId = Value(membershipId),
       buildingId = Value(buildingId);
  static Insertable<LocalBuildingAssignment> custom({
    Expression<String>? id,
    Expression<String>? organisationId,
    Expression<String>? membershipId,
    Expression<String>? buildingId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (organisationId != null) 'organisation_id': organisationId,
      if (membershipId != null) 'membership_id': membershipId,
      if (buildingId != null) 'building_id': buildingId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BuildingAssignmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? organisationId,
    Value<String>? membershipId,
    Value<String>? buildingId,
    Value<int>? rowid,
  }) {
    return BuildingAssignmentsCompanion(
      id: id ?? this.id,
      organisationId: organisationId ?? this.organisationId,
      membershipId: membershipId ?? this.membershipId,
      buildingId: buildingId ?? this.buildingId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (buildingId.present) {
      map['building_id'] = Variable<String>(buildingId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BuildingAssignmentsCompanion(')
          ..write('id: $id, ')
          ..write('organisationId: $organisationId, ')
          ..write('membershipId: $membershipId, ')
          ..write('buildingId: $buildingId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, QueuedChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _changeIdMeta = const VerificationMeta(
    'changeId',
  );
  @override
  late final GeneratedColumn<String> changeId = GeneratedColumn<String>(
    'change_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
    'fields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<int> editedAt = GeneratedColumn<int>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sequence,
    changeId,
    entity,
    operation,
    recordId,
    organisationId,
    fields,
    editedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<QueuedChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    }
    if (data.containsKey('change_id')) {
      context.handle(
        _changeIdMeta,
        changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_changeIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    }
    if (data.containsKey('fields')) {
      context.handle(
        _fieldsMeta,
        fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sequence};
  @override
  QueuedChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueuedChange(
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      ),
      fields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edited_at'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class QueuedChange extends DataClass implements Insertable<QueuedChange> {
  final int sequence;
  final String changeId;
  final String entity;
  final String operation;
  final String recordId;
  final String? organisationId;
  final String fields;
  final int editedAt;
  const QueuedChange({
    required this.sequence,
    required this.changeId,
    required this.entity,
    required this.operation,
    required this.recordId,
    this.organisationId,
    required this.fields,
    required this.editedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sequence'] = Variable<int>(sequence);
    map['change_id'] = Variable<String>(changeId);
    map['entity'] = Variable<String>(entity);
    map['operation'] = Variable<String>(operation);
    map['record_id'] = Variable<String>(recordId);
    if (!nullToAbsent || organisationId != null) {
      map['organisation_id'] = Variable<String>(organisationId);
    }
    map['fields'] = Variable<String>(fields);
    map['edited_at'] = Variable<int>(editedAt);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      sequence: Value(sequence),
      changeId: Value(changeId),
      entity: Value(entity),
      operation: Value(operation),
      recordId: Value(recordId),
      organisationId: organisationId == null && nullToAbsent
          ? const Value.absent()
          : Value(organisationId),
      fields: Value(fields),
      editedAt: Value(editedAt),
    );
  }

  factory QueuedChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueuedChange(
      sequence: serializer.fromJson<int>(json['sequence']),
      changeId: serializer.fromJson<String>(json['changeId']),
      entity: serializer.fromJson<String>(json['entity']),
      operation: serializer.fromJson<String>(json['operation']),
      recordId: serializer.fromJson<String>(json['recordId']),
      organisationId: serializer.fromJson<String?>(json['organisationId']),
      fields: serializer.fromJson<String>(json['fields']),
      editedAt: serializer.fromJson<int>(json['editedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sequence': serializer.toJson<int>(sequence),
      'changeId': serializer.toJson<String>(changeId),
      'entity': serializer.toJson<String>(entity),
      'operation': serializer.toJson<String>(operation),
      'recordId': serializer.toJson<String>(recordId),
      'organisationId': serializer.toJson<String?>(organisationId),
      'fields': serializer.toJson<String>(fields),
      'editedAt': serializer.toJson<int>(editedAt),
    };
  }

  QueuedChange copyWith({
    int? sequence,
    String? changeId,
    String? entity,
    String? operation,
    String? recordId,
    Value<String?> organisationId = const Value.absent(),
    String? fields,
    int? editedAt,
  }) => QueuedChange(
    sequence: sequence ?? this.sequence,
    changeId: changeId ?? this.changeId,
    entity: entity ?? this.entity,
    operation: operation ?? this.operation,
    recordId: recordId ?? this.recordId,
    organisationId: organisationId.present
        ? organisationId.value
        : this.organisationId,
    fields: fields ?? this.fields,
    editedAt: editedAt ?? this.editedAt,
  );
  QueuedChange copyWithCompanion(OutboxCompanion data) {
    return QueuedChange(
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      entity: data.entity.present ? data.entity.value : this.entity,
      operation: data.operation.present ? data.operation.value : this.operation,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      fields: data.fields.present ? data.fields.value : this.fields,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueuedChange(')
          ..write('sequence: $sequence, ')
          ..write('changeId: $changeId, ')
          ..write('entity: $entity, ')
          ..write('operation: $operation, ')
          ..write('recordId: $recordId, ')
          ..write('organisationId: $organisationId, ')
          ..write('fields: $fields, ')
          ..write('editedAt: $editedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sequence,
    changeId,
    entity,
    operation,
    recordId,
    organisationId,
    fields,
    editedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueuedChange &&
          other.sequence == this.sequence &&
          other.changeId == this.changeId &&
          other.entity == this.entity &&
          other.operation == this.operation &&
          other.recordId == this.recordId &&
          other.organisationId == this.organisationId &&
          other.fields == this.fields &&
          other.editedAt == this.editedAt);
}

class OutboxCompanion extends UpdateCompanion<QueuedChange> {
  final Value<int> sequence;
  final Value<String> changeId;
  final Value<String> entity;
  final Value<String> operation;
  final Value<String> recordId;
  final Value<String?> organisationId;
  final Value<String> fields;
  final Value<int> editedAt;
  const OutboxCompanion({
    this.sequence = const Value.absent(),
    this.changeId = const Value.absent(),
    this.entity = const Value.absent(),
    this.operation = const Value.absent(),
    this.recordId = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.fields = const Value.absent(),
    this.editedAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.sequence = const Value.absent(),
    required String changeId,
    required String entity,
    required String operation,
    required String recordId,
    this.organisationId = const Value.absent(),
    required String fields,
    required int editedAt,
  }) : changeId = Value(changeId),
       entity = Value(entity),
       operation = Value(operation),
       recordId = Value(recordId),
       fields = Value(fields),
       editedAt = Value(editedAt);
  static Insertable<QueuedChange> custom({
    Expression<int>? sequence,
    Expression<String>? changeId,
    Expression<String>? entity,
    Expression<String>? operation,
    Expression<String>? recordId,
    Expression<String>? organisationId,
    Expression<String>? fields,
    Expression<int>? editedAt,
  }) {
    return RawValuesInsertable({
      if (sequence != null) 'sequence': sequence,
      if (changeId != null) 'change_id': changeId,
      if (entity != null) 'entity': entity,
      if (operation != null) 'operation': operation,
      if (recordId != null) 'record_id': recordId,
      if (organisationId != null) 'organisation_id': organisationId,
      if (fields != null) 'fields': fields,
      if (editedAt != null) 'edited_at': editedAt,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? sequence,
    Value<String>? changeId,
    Value<String>? entity,
    Value<String>? operation,
    Value<String>? recordId,
    Value<String?>? organisationId,
    Value<String>? fields,
    Value<int>? editedAt,
  }) {
    return OutboxCompanion(
      sequence: sequence ?? this.sequence,
      changeId: changeId ?? this.changeId,
      entity: entity ?? this.entity,
      operation: operation ?? this.operation,
      recordId: recordId ?? this.recordId,
      organisationId: organisationId ?? this.organisationId,
      fields: fields ?? this.fields,
      editedAt: editedAt ?? this.editedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (changeId.present) {
      map['change_id'] = Variable<String>(changeId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<int>(editedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('sequence: $sequence, ')
          ..write('changeId: $changeId, ')
          ..write('entity: $entity, ')
          ..write('operation: $operation, ')
          ..write('recordId: $recordId, ')
          ..write('organisationId: $organisationId, ')
          ..write('fields: $fields, ')
          ..write('editedAt: $editedAt')
          ..write(')'))
        .toString();
  }
}

class $ParkedChangesTable extends ParkedChanges
    with TableInfo<$ParkedChangesTable, ParkedChange> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ParkedChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeIdMeta = const VerificationMeta(
    'changeId',
  );
  @override
  late final GeneratedColumn<String> changeId = GeneratedColumn<String>(
    'change_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _organisationIdMeta = const VerificationMeta(
    'organisationId',
  );
  @override
  late final GeneratedColumn<String> organisationId = GeneratedColumn<String>(
    'organisation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
    'fields',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _editedAtMeta = const VerificationMeta(
    'editedAt',
  );
  @override
  late final GeneratedColumn<int> editedAt = GeneratedColumn<int>(
    'edited_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sequence,
    accountId,
    changeId,
    entity,
    operation,
    recordId,
    organisationId,
    fields,
    editedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parked_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<ParkedChange> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('change_id')) {
      context.handle(
        _changeIdMeta,
        changeId.isAcceptableOrUnknown(data['change_id']!, _changeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_changeIdMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('organisation_id')) {
      context.handle(
        _organisationIdMeta,
        organisationId.isAcceptableOrUnknown(
          data['organisation_id']!,
          _organisationIdMeta,
        ),
      );
    }
    if (data.containsKey('fields')) {
      context.handle(
        _fieldsMeta,
        fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsMeta);
    }
    if (data.containsKey('edited_at')) {
      context.handle(
        _editedAtMeta,
        editedAt.isAcceptableOrUnknown(data['edited_at']!, _editedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_editedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sequence};
  @override
  ParkedChange map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ParkedChange(
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      changeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}change_id'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      organisationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}organisation_id'],
      ),
      fields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields'],
      )!,
      editedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edited_at'],
      )!,
    );
  }

  @override
  $ParkedChangesTable createAlias(String alias) {
    return $ParkedChangesTable(attachedDatabase, alias);
  }
}

class ParkedChange extends DataClass implements Insertable<ParkedChange> {
  final int sequence;
  final String accountId;
  final String changeId;
  final String entity;
  final String operation;
  final String recordId;
  final String? organisationId;
  final String fields;
  final int editedAt;
  const ParkedChange({
    required this.sequence,
    required this.accountId,
    required this.changeId,
    required this.entity,
    required this.operation,
    required this.recordId,
    this.organisationId,
    required this.fields,
    required this.editedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sequence'] = Variable<int>(sequence);
    map['account_id'] = Variable<String>(accountId);
    map['change_id'] = Variable<String>(changeId);
    map['entity'] = Variable<String>(entity);
    map['operation'] = Variable<String>(operation);
    map['record_id'] = Variable<String>(recordId);
    if (!nullToAbsent || organisationId != null) {
      map['organisation_id'] = Variable<String>(organisationId);
    }
    map['fields'] = Variable<String>(fields);
    map['edited_at'] = Variable<int>(editedAt);
    return map;
  }

  ParkedChangesCompanion toCompanion(bool nullToAbsent) {
    return ParkedChangesCompanion(
      sequence: Value(sequence),
      accountId: Value(accountId),
      changeId: Value(changeId),
      entity: Value(entity),
      operation: Value(operation),
      recordId: Value(recordId),
      organisationId: organisationId == null && nullToAbsent
          ? const Value.absent()
          : Value(organisationId),
      fields: Value(fields),
      editedAt: Value(editedAt),
    );
  }

  factory ParkedChange.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ParkedChange(
      sequence: serializer.fromJson<int>(json['sequence']),
      accountId: serializer.fromJson<String>(json['accountId']),
      changeId: serializer.fromJson<String>(json['changeId']),
      entity: serializer.fromJson<String>(json['entity']),
      operation: serializer.fromJson<String>(json['operation']),
      recordId: serializer.fromJson<String>(json['recordId']),
      organisationId: serializer.fromJson<String?>(json['organisationId']),
      fields: serializer.fromJson<String>(json['fields']),
      editedAt: serializer.fromJson<int>(json['editedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sequence': serializer.toJson<int>(sequence),
      'accountId': serializer.toJson<String>(accountId),
      'changeId': serializer.toJson<String>(changeId),
      'entity': serializer.toJson<String>(entity),
      'operation': serializer.toJson<String>(operation),
      'recordId': serializer.toJson<String>(recordId),
      'organisationId': serializer.toJson<String?>(organisationId),
      'fields': serializer.toJson<String>(fields),
      'editedAt': serializer.toJson<int>(editedAt),
    };
  }

  ParkedChange copyWith({
    int? sequence,
    String? accountId,
    String? changeId,
    String? entity,
    String? operation,
    String? recordId,
    Value<String?> organisationId = const Value.absent(),
    String? fields,
    int? editedAt,
  }) => ParkedChange(
    sequence: sequence ?? this.sequence,
    accountId: accountId ?? this.accountId,
    changeId: changeId ?? this.changeId,
    entity: entity ?? this.entity,
    operation: operation ?? this.operation,
    recordId: recordId ?? this.recordId,
    organisationId: organisationId.present
        ? organisationId.value
        : this.organisationId,
    fields: fields ?? this.fields,
    editedAt: editedAt ?? this.editedAt,
  );
  ParkedChange copyWithCompanion(ParkedChangesCompanion data) {
    return ParkedChange(
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      changeId: data.changeId.present ? data.changeId.value : this.changeId,
      entity: data.entity.present ? data.entity.value : this.entity,
      operation: data.operation.present ? data.operation.value : this.operation,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      organisationId: data.organisationId.present
          ? data.organisationId.value
          : this.organisationId,
      fields: data.fields.present ? data.fields.value : this.fields,
      editedAt: data.editedAt.present ? data.editedAt.value : this.editedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ParkedChange(')
          ..write('sequence: $sequence, ')
          ..write('accountId: $accountId, ')
          ..write('changeId: $changeId, ')
          ..write('entity: $entity, ')
          ..write('operation: $operation, ')
          ..write('recordId: $recordId, ')
          ..write('organisationId: $organisationId, ')
          ..write('fields: $fields, ')
          ..write('editedAt: $editedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sequence,
    accountId,
    changeId,
    entity,
    operation,
    recordId,
    organisationId,
    fields,
    editedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ParkedChange &&
          other.sequence == this.sequence &&
          other.accountId == this.accountId &&
          other.changeId == this.changeId &&
          other.entity == this.entity &&
          other.operation == this.operation &&
          other.recordId == this.recordId &&
          other.organisationId == this.organisationId &&
          other.fields == this.fields &&
          other.editedAt == this.editedAt);
}

class ParkedChangesCompanion extends UpdateCompanion<ParkedChange> {
  final Value<int> sequence;
  final Value<String> accountId;
  final Value<String> changeId;
  final Value<String> entity;
  final Value<String> operation;
  final Value<String> recordId;
  final Value<String?> organisationId;
  final Value<String> fields;
  final Value<int> editedAt;
  const ParkedChangesCompanion({
    this.sequence = const Value.absent(),
    this.accountId = const Value.absent(),
    this.changeId = const Value.absent(),
    this.entity = const Value.absent(),
    this.operation = const Value.absent(),
    this.recordId = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.fields = const Value.absent(),
    this.editedAt = const Value.absent(),
  });
  ParkedChangesCompanion.insert({
    this.sequence = const Value.absent(),
    required String accountId,
    required String changeId,
    required String entity,
    required String operation,
    required String recordId,
    this.organisationId = const Value.absent(),
    required String fields,
    required int editedAt,
  }) : accountId = Value(accountId),
       changeId = Value(changeId),
       entity = Value(entity),
       operation = Value(operation),
       recordId = Value(recordId),
       fields = Value(fields),
       editedAt = Value(editedAt);
  static Insertable<ParkedChange> custom({
    Expression<int>? sequence,
    Expression<String>? accountId,
    Expression<String>? changeId,
    Expression<String>? entity,
    Expression<String>? operation,
    Expression<String>? recordId,
    Expression<String>? organisationId,
    Expression<String>? fields,
    Expression<int>? editedAt,
  }) {
    return RawValuesInsertable({
      if (sequence != null) 'sequence': sequence,
      if (accountId != null) 'account_id': accountId,
      if (changeId != null) 'change_id': changeId,
      if (entity != null) 'entity': entity,
      if (operation != null) 'operation': operation,
      if (recordId != null) 'record_id': recordId,
      if (organisationId != null) 'organisation_id': organisationId,
      if (fields != null) 'fields': fields,
      if (editedAt != null) 'edited_at': editedAt,
    });
  }

  ParkedChangesCompanion copyWith({
    Value<int>? sequence,
    Value<String>? accountId,
    Value<String>? changeId,
    Value<String>? entity,
    Value<String>? operation,
    Value<String>? recordId,
    Value<String?>? organisationId,
    Value<String>? fields,
    Value<int>? editedAt,
  }) {
    return ParkedChangesCompanion(
      sequence: sequence ?? this.sequence,
      accountId: accountId ?? this.accountId,
      changeId: changeId ?? this.changeId,
      entity: entity ?? this.entity,
      operation: operation ?? this.operation,
      recordId: recordId ?? this.recordId,
      organisationId: organisationId ?? this.organisationId,
      fields: fields ?? this.fields,
      editedAt: editedAt ?? this.editedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (changeId.present) {
      map['change_id'] = Variable<String>(changeId.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (organisationId.present) {
      map['organisation_id'] = Variable<String>(organisationId.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (editedAt.present) {
      map['edited_at'] = Variable<int>(editedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ParkedChangesCompanion(')
          ..write('sequence: $sequence, ')
          ..write('accountId: $accountId, ')
          ..write('changeId: $changeId, ')
          ..write('entity: $entity, ')
          ..write('operation: $operation, ')
          ..write('recordId: $recordId, ')
          ..write('organisationId: $organisationId, ')
          ..write('fields: $fields, ')
          ..write('editedAt: $editedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CountriesTable countries = $CountriesTable(this);
  late final $OrganisationsTable organisations = $OrganisationsTable(this);
  late final $MembershipsTable memberships = $MembershipsTable(this);
  late final $BuildingsTable buildings = $BuildingsTable(this);
  late final $FloorsTable floors = $FloorsTable(this);
  late final $UnitsTable units = $UnitsTable(this);
  late final $PropertyPhotosTable propertyPhotos = $PropertyPhotosTable(this);
  late final $ReplacedIdsTable replacedIds = $ReplacedIdsTable(this);
  late final $TenantsTable tenants = $TenantsTable(this);
  late final $LeasesTable leases = $LeasesTable(this);
  late final $DepositEntriesTable depositEntries = $DepositEntriesTable(this);
  late final $LeaseDocumentsTable leaseDocuments = $LeaseDocumentsTable(this);
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $ReceiptsTable receipts = $ReceiptsTable(this);
  late final $ReversalsTable reversals = $ReversalsTable(this);
  late final $NotificationsTable notifications = $NotificationsTable(this);
  late final $RepairRequestsTable repairRequests = $RepairRequestsTable(this);
  late final $RepairUpdatesTable repairUpdates = $RepairUpdatesTable(this);
  late final $RepairPhotosTable repairPhotos = $RepairPhotosTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $ExpensePhotosTable expensePhotos = $ExpensePhotosTable(this);
  late final $TasksTable tasks = $TasksTable(this);
  late final $TaskUpdatesTable taskUpdates = $TaskUpdatesTable(this);
  late final $TaskPhotosTable taskPhotos = $TaskPhotosTable(this);
  late final $BuildingAssignmentsTable buildingAssignments =
      $BuildingAssignmentsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $ParkedChangesTable parkedChanges = $ParkedChangesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    countries,
    organisations,
    memberships,
    buildings,
    floors,
    units,
    propertyPhotos,
    replacedIds,
    tenants,
    leases,
    depositEntries,
    leaseDocuments,
    invoices,
    payments,
    receipts,
    reversals,
    notifications,
    repairRequests,
    repairUpdates,
    repairPhotos,
    expenses,
    expensePhotos,
    tasks,
    taskUpdates,
    taskPhotos,
    buildingAssignments,
    outbox,
    parkedChanges,
    settings,
  ];
}

typedef $$CountriesTableCreateCompanionBuilder = CountriesCompanion Function({
  required String code,
  required String name,
  required String currency,
  required String callingCode,
  required String trunkPrefix,
  required int nationalNumberLength,
  required List<String> mobilePrefixes,
  required List<String> languages,
  required String defaultLanguage,
  required String timezone,
  required String dateFormat,
  Value<int> rowid,
});
typedef $$CountriesTableUpdateCompanionBuilder = CountriesCompanion Function({
  Value<String> code,
  Value<String> name,
  Value<String> currency,
  Value<String> callingCode,
  Value<String> trunkPrefix,
  Value<int> nationalNumberLength,
  Value<List<String>> mobilePrefixes,
  Value<List<String>> languages,
  Value<String> defaultLanguage,
  Value<String> timezone,
  Value<String> dateFormat,
  Value<int> rowid,
});

class $$CountriesTableFilterComposer
    extends Composer<_$AppDatabase, $CountriesTable> {
  $$CountriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get callingCode => $composableBuilder(
    column: $table.callingCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trunkPrefix => $composableBuilder(
    column: $table.trunkPrefix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nationalNumberLength => $composableBuilder(
    column: $table.nationalNumberLength,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get mobilePrefixes => $composableBuilder(
    column: $table.mobilePrefixes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get languages => $composableBuilder(
    column: $table.languages,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get defaultLanguage => $composableBuilder(
    column: $table.defaultLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dateFormat => $composableBuilder(
    column: $table.dateFormat,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CountriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CountriesTable> {
  $$CountriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get callingCode => $composableBuilder(
    column: $table.callingCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trunkPrefix => $composableBuilder(
    column: $table.trunkPrefix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nationalNumberLength => $composableBuilder(
    column: $table.nationalNumberLength,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobilePrefixes => $composableBuilder(
    column: $table.mobilePrefixes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languages => $composableBuilder(
    column: $table.languages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultLanguage => $composableBuilder(
    column: $table.defaultLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dateFormat => $composableBuilder(
    column: $table.dateFormat,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CountriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CountriesTable> {
  $$CountriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get callingCode => $composableBuilder(
    column: $table.callingCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trunkPrefix => $composableBuilder(
    column: $table.trunkPrefix,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nationalNumberLength => $composableBuilder(
    column: $table.nationalNumberLength,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<String>, String> get mobilePrefixes =>
      $composableBuilder(
        column: $table.mobilePrefixes,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<String>, String> get languages =>
      $composableBuilder(column: $table.languages, builder: (column) => column);

  GeneratedColumn<String> get defaultLanguage => $composableBuilder(
    column: $table.defaultLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get dateFormat => $composableBuilder(
    column: $table.dateFormat,
    builder: (column) => column,
  );
}

class $$CountriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CountriesTable,
          LocalCountry,
          $$CountriesTableFilterComposer,
          $$CountriesTableOrderingComposer,
          $$CountriesTableAnnotationComposer,
          $$CountriesTableCreateCompanionBuilder,
          $$CountriesTableUpdateCompanionBuilder,
          (
            LocalCountry,
            BaseReferences<_$AppDatabase, $CountriesTable, LocalCountry>,
          ),
          LocalCountry,
          PrefetchHooks Function()
        > {
  $$CountriesTableTableManager(_$AppDatabase db, $CountriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CountriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CountriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CountriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> code = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> callingCode = const Value.absent(),
                Value<String> trunkPrefix = const Value.absent(),
                Value<int> nationalNumberLength = const Value.absent(),
                Value<List<String>> mobilePrefixes = const Value.absent(),
                Value<List<String>> languages = const Value.absent(),
                Value<String> defaultLanguage = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> dateFormat = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CountriesCompanion(
                code: code,
                name: name,
                currency: currency,
                callingCode: callingCode,
                trunkPrefix: trunkPrefix,
                nationalNumberLength: nationalNumberLength,
                mobilePrefixes: mobilePrefixes,
                languages: languages,
                defaultLanguage: defaultLanguage,
                timezone: timezone,
                dateFormat: dateFormat,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String code,
                required String name,
                required String currency,
                required String callingCode,
                required String trunkPrefix,
                required int nationalNumberLength,
                required List<String> mobilePrefixes,
                required List<String> languages,
                required String defaultLanguage,
                required String timezone,
                required String dateFormat,
                Value<int> rowid = const Value.absent(),
              }) => CountriesCompanion.insert(
                code: code,
                name: name,
                currency: currency,
                callingCode: callingCode,
                trunkPrefix: trunkPrefix,
                nationalNumberLength: nationalNumberLength,
                mobilePrefixes: mobilePrefixes,
                languages: languages,
                defaultLanguage: defaultLanguage,
                timezone: timezone,
                dateFormat: dateFormat,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CountriesTable, LocalCountry>(table),
                  BaseReferences<_$AppDatabase, $CountriesTable, LocalCountry>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CountriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CountriesTable,
      LocalCountry,
      $$CountriesTableFilterComposer,
      $$CountriesTableOrderingComposer,
      $$CountriesTableAnnotationComposer,
      $$CountriesTableCreateCompanionBuilder,
      $$CountriesTableUpdateCompanionBuilder,
      (
        LocalCountry,
        BaseReferences<_$AppDatabase, $CountriesTable, LocalCountry>,
      ),
      LocalCountry,
      PrefetchHooks Function()
    >;
typedef $$OrganisationsTableCreateCompanionBuilder =
    OrganisationsCompanion Function({
      required String id,
      required String name,
      required String country,
      Value<String?> role,
      Value<int> rowid,
    });
typedef $$OrganisationsTableUpdateCompanionBuilder =
    OrganisationsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> country,
      Value<String?> role,
      Value<int> rowid,
    });

class $$OrganisationsTableFilterComposer
    extends Composer<_$AppDatabase, $OrganisationsTable> {
  $$OrganisationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OrganisationsTableOrderingComposer
    extends Composer<_$AppDatabase, $OrganisationsTable> {
  $$OrganisationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OrganisationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrganisationsTable> {
  $$OrganisationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);
}

class $$OrganisationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrganisationsTable,
          LocalOrganisation,
          $$OrganisationsTableFilterComposer,
          $$OrganisationsTableOrderingComposer,
          $$OrganisationsTableAnnotationComposer,
          $$OrganisationsTableCreateCompanionBuilder,
          $$OrganisationsTableUpdateCompanionBuilder,
          (
            LocalOrganisation,
            BaseReferences<
              _$AppDatabase,
              $OrganisationsTable,
              LocalOrganisation
            >,
          ),
          LocalOrganisation,
          PrefetchHooks Function()
        > {
  $$OrganisationsTableTableManager(_$AppDatabase db, $OrganisationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrganisationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrganisationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrganisationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrganisationsCompanion(
                id: id,
                name: name,
                country: country,
                role: role,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String country,
                Value<String?> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrganisationsCompanion.insert(
                id: id,
                name: name,
                country: country,
                role: role,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrganisationsTable, LocalOrganisation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OrganisationsTable,
                    LocalOrganisation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OrganisationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrganisationsTable,
      LocalOrganisation,
      $$OrganisationsTableFilterComposer,
      $$OrganisationsTableOrderingComposer,
      $$OrganisationsTableAnnotationComposer,
      $$OrganisationsTableCreateCompanionBuilder,
      $$OrganisationsTableUpdateCompanionBuilder,
      (
        LocalOrganisation,
        BaseReferences<_$AppDatabase, $OrganisationsTable, LocalOrganisation>,
      ),
      LocalOrganisation,
      PrefetchHooks Function()
    >;
typedef $$MembershipsTableCreateCompanionBuilder =
    MembershipsCompanion Function({
      required String id,
      required String organisationId,
      Value<String?> userId,
      Value<String?> phone,
      Value<String?> email,
      Value<String> fullName,
      required String role,
      Value<String> jobTitle,
      Value<int> rowid,
    });
typedef $$MembershipsTableUpdateCompanionBuilder =
    MembershipsCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String?> userId,
      Value<String?> phone,
      Value<String?> email,
      Value<String> fullName,
      Value<String> role,
      Value<String> jobTitle,
      Value<int> rowid,
    });

class $$MembershipsTableFilterComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MembershipsTableOrderingComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jobTitle => $composableBuilder(
    column: $table.jobTitle,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembershipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembershipsTable> {
  $$MembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get jobTitle =>
      $composableBuilder(column: $table.jobTitle, builder: (column) => column);
}

class $$MembershipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembershipsTable,
          LocalMembership,
          $$MembershipsTableFilterComposer,
          $$MembershipsTableOrderingComposer,
          $$MembershipsTableAnnotationComposer,
          $$MembershipsTableCreateCompanionBuilder,
          $$MembershipsTableUpdateCompanionBuilder,
          (
            LocalMembership,
            BaseReferences<_$AppDatabase, $MembershipsTable, LocalMembership>,
          ),
          LocalMembership,
          PrefetchHooks Function()
        > {
  $$MembershipsTableTableManager(_$AppDatabase db, $MembershipsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembershipsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<String> jobTitle = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion(
                id: id,
                organisationId: organisationId,
                userId: userId,
                phone: phone,
                email: email,
                fullName: fullName,
                role: role,
                jobTitle: jobTitle,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                Value<String?> userId = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                required String role,
                Value<String> jobTitle = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion.insert(
                id: id,
                organisationId: organisationId,
                userId: userId,
                phone: phone,
                email: email,
                fullName: fullName,
                role: role,
                jobTitle: jobTitle,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembershipsTable, LocalMembership>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MembershipsTable,
                    LocalMembership
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembershipsTable,
      LocalMembership,
      $$MembershipsTableFilterComposer,
      $$MembershipsTableOrderingComposer,
      $$MembershipsTableAnnotationComposer,
      $$MembershipsTableCreateCompanionBuilder,
      $$MembershipsTableUpdateCompanionBuilder,
      (
        LocalMembership,
        BaseReferences<_$AppDatabase, $MembershipsTable, LocalMembership>,
      ),
      LocalMembership,
      PrefetchHooks Function()
    >;
typedef $$BuildingsTableCreateCompanionBuilder = BuildingsCompanion Function({
  required String id,
  required String organisationId,
  required String name,
  Value<String> address,
  Value<String> landmark,
  Value<String?> latitude,
  Value<String?> longitude,
  Value<bool> archived,
  Value<int> rowid,
});
typedef $$BuildingsTableUpdateCompanionBuilder = BuildingsCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> name,
  Value<String> address,
  Value<String> landmark,
  Value<String?> latitude,
  Value<String?> longitude,
  Value<bool> archived,
  Value<int> rowid,
});

class $$BuildingsTableFilterComposer
    extends Composer<_$AppDatabase, $BuildingsTable> {
  $$BuildingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get landmark => $composableBuilder(
    column: $table.landmark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BuildingsTableOrderingComposer
    extends Composer<_$AppDatabase, $BuildingsTable> {
  $$BuildingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get landmark => $composableBuilder(
    column: $table.landmark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BuildingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BuildingsTable> {
  $$BuildingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get landmark =>
      $composableBuilder(column: $table.landmark, builder: (column) => column);

  GeneratedColumn<String> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<String> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);
}

class $$BuildingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BuildingsTable,
          LocalBuilding,
          $$BuildingsTableFilterComposer,
          $$BuildingsTableOrderingComposer,
          $$BuildingsTableAnnotationComposer,
          $$BuildingsTableCreateCompanionBuilder,
          $$BuildingsTableUpdateCompanionBuilder,
          (
            LocalBuilding,
            BaseReferences<_$AppDatabase, $BuildingsTable, LocalBuilding>,
          ),
          LocalBuilding,
          PrefetchHooks Function()
        > {
  $$BuildingsTableTableManager(_$AppDatabase db, $BuildingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BuildingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BuildingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BuildingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> address = const Value.absent(),
                Value<String> landmark = const Value.absent(),
                Value<String?> latitude = const Value.absent(),
                Value<String?> longitude = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BuildingsCompanion(
                id: id,
                organisationId: organisationId,
                name: name,
                address: address,
                landmark: landmark,
                latitude: latitude,
                longitude: longitude,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String name,
                Value<String> address = const Value.absent(),
                Value<String> landmark = const Value.absent(),
                Value<String?> latitude = const Value.absent(),
                Value<String?> longitude = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BuildingsCompanion.insert(
                id: id,
                organisationId: organisationId,
                name: name,
                address: address,
                landmark: landmark,
                latitude: latitude,
                longitude: longitude,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BuildingsTable, LocalBuilding>(table),
                  BaseReferences<_$AppDatabase, $BuildingsTable, LocalBuilding>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BuildingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BuildingsTable,
      LocalBuilding,
      $$BuildingsTableFilterComposer,
      $$BuildingsTableOrderingComposer,
      $$BuildingsTableAnnotationComposer,
      $$BuildingsTableCreateCompanionBuilder,
      $$BuildingsTableUpdateCompanionBuilder,
      (
        LocalBuilding,
        BaseReferences<_$AppDatabase, $BuildingsTable, LocalBuilding>,
      ),
      LocalBuilding,
      PrefetchHooks Function()
    >;
typedef $$FloorsTableCreateCompanionBuilder = FloorsCompanion Function({
  required String id,
  required String organisationId,
  required String buildingId,
  required String name,
  required int level,
  Value<int> rowid,
});
typedef $$FloorsTableUpdateCompanionBuilder = FloorsCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> buildingId,
  Value<String> name,
  Value<int> level,
  Value<int> rowid,
});

class $$FloorsTableFilterComposer
    extends Composer<_$AppDatabase, $FloorsTable> {
  $$FloorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FloorsTableOrderingComposer
    extends Composer<_$AppDatabase, $FloorsTable> {
  $$FloorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FloorsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FloorsTable> {
  $$FloorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);
}

class $$FloorsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FloorsTable,
          LocalFloor,
          $$FloorsTableFilterComposer,
          $$FloorsTableOrderingComposer,
          $$FloorsTableAnnotationComposer,
          $$FloorsTableCreateCompanionBuilder,
          $$FloorsTableUpdateCompanionBuilder,
          (LocalFloor, BaseReferences<_$AppDatabase, $FloorsTable, LocalFloor>),
          LocalFloor,
          PrefetchHooks Function()
        > {
  $$FloorsTableTableManager(_$AppDatabase db, $FloorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FloorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FloorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FloorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> buildingId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FloorsCompanion(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                name: name,
                level: level,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String buildingId,
                required String name,
                required int level,
                Value<int> rowid = const Value.absent(),
              }) => FloorsCompanion.insert(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                name: name,
                level: level,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FloorsTable, LocalFloor>(table),
                  BaseReferences<_$AppDatabase, $FloorsTable, LocalFloor>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FloorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FloorsTable,
      LocalFloor,
      $$FloorsTableFilterComposer,
      $$FloorsTableOrderingComposer,
      $$FloorsTableAnnotationComposer,
      $$FloorsTableCreateCompanionBuilder,
      $$FloorsTableUpdateCompanionBuilder,
      (LocalFloor, BaseReferences<_$AppDatabase, $FloorsTable, LocalFloor>),
      LocalFloor,
      PrefetchHooks Function()
    >;
typedef $$UnitsTableCreateCompanionBuilder = UnitsCompanion Function({
  required String id,
  required String organisationId,
  required String buildingId,
  Value<String?> floorId,
  required String name,
  required String unitType,
  Value<String?> sizeM2,
  Value<int?> bedrooms,
  Value<int?> bathrooms,
  Value<bool?> furnished,
  Value<bool?> privateBathroom,
  Value<bool?> streetFacing,
  Value<bool?> covered,
  Value<String> notes,
  Value<bool> archived,
  Value<int> rowid,
});
typedef $$UnitsTableUpdateCompanionBuilder = UnitsCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> buildingId,
  Value<String?> floorId,
  Value<String> name,
  Value<String> unitType,
  Value<String?> sizeM2,
  Value<int?> bedrooms,
  Value<int?> bathrooms,
  Value<bool?> furnished,
  Value<bool?> privateBathroom,
  Value<bool?> streetFacing,
  Value<bool?> covered,
  Value<String> notes,
  Value<bool> archived,
  Value<int> rowid,
});

class $$UnitsTableFilterComposer extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get floorId => $composableBuilder(
    column: $table.floorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitType => $composableBuilder(
    column: $table.unitType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sizeM2 => $composableBuilder(
    column: $table.sizeM2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bedrooms => $composableBuilder(
    column: $table.bedrooms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bathrooms => $composableBuilder(
    column: $table.bathrooms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get furnished => $composableBuilder(
    column: $table.furnished,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get privateBathroom => $composableBuilder(
    column: $table.privateBathroom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get streetFacing => $composableBuilder(
    column: $table.streetFacing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get covered => $composableBuilder(
    column: $table.covered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get floorId => $composableBuilder(
    column: $table.floorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitType => $composableBuilder(
    column: $table.unitType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sizeM2 => $composableBuilder(
    column: $table.sizeM2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bedrooms => $composableBuilder(
    column: $table.bedrooms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bathrooms => $composableBuilder(
    column: $table.bathrooms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get furnished => $composableBuilder(
    column: $table.furnished,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get privateBathroom => $composableBuilder(
    column: $table.privateBathroom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get streetFacing => $composableBuilder(
    column: $table.streetFacing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get covered => $composableBuilder(
    column: $table.covered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UnitsTable> {
  $$UnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get floorId =>
      $composableBuilder(column: $table.floorId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get unitType =>
      $composableBuilder(column: $table.unitType, builder: (column) => column);

  GeneratedColumn<String> get sizeM2 =>
      $composableBuilder(column: $table.sizeM2, builder: (column) => column);

  GeneratedColumn<int> get bedrooms =>
      $composableBuilder(column: $table.bedrooms, builder: (column) => column);

  GeneratedColumn<int> get bathrooms =>
      $composableBuilder(column: $table.bathrooms, builder: (column) => column);

  GeneratedColumn<bool> get furnished =>
      $composableBuilder(column: $table.furnished, builder: (column) => column);

  GeneratedColumn<bool> get privateBathroom => $composableBuilder(
    column: $table.privateBathroom,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get streetFacing => $composableBuilder(
    column: $table.streetFacing,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get covered =>
      $composableBuilder(column: $table.covered, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);
}

class $$UnitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UnitsTable,
          LocalUnit,
          $$UnitsTableFilterComposer,
          $$UnitsTableOrderingComposer,
          $$UnitsTableAnnotationComposer,
          $$UnitsTableCreateCompanionBuilder,
          $$UnitsTableUpdateCompanionBuilder,
          (LocalUnit, BaseReferences<_$AppDatabase, $UnitsTable, LocalUnit>),
          LocalUnit,
          PrefetchHooks Function()
        > {
  $$UnitsTableTableManager(_$AppDatabase db, $UnitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UnitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> buildingId = const Value.absent(),
                Value<String?> floorId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> unitType = const Value.absent(),
                Value<String?> sizeM2 = const Value.absent(),
                Value<int?> bedrooms = const Value.absent(),
                Value<int?> bathrooms = const Value.absent(),
                Value<bool?> furnished = const Value.absent(),
                Value<bool?> privateBathroom = const Value.absent(),
                Value<bool?> streetFacing = const Value.absent(),
                Value<bool?> covered = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                floorId: floorId,
                name: name,
                unitType: unitType,
                sizeM2: sizeM2,
                bedrooms: bedrooms,
                bathrooms: bathrooms,
                furnished: furnished,
                privateBathroom: privateBathroom,
                streetFacing: streetFacing,
                covered: covered,
                notes: notes,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String buildingId,
                Value<String?> floorId = const Value.absent(),
                required String name,
                required String unitType,
                Value<String?> sizeM2 = const Value.absent(),
                Value<int?> bedrooms = const Value.absent(),
                Value<int?> bathrooms = const Value.absent(),
                Value<bool?> furnished = const Value.absent(),
                Value<bool?> privateBathroom = const Value.absent(),
                Value<bool?> streetFacing = const Value.absent(),
                Value<bool?> covered = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UnitsCompanion.insert(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                floorId: floorId,
                name: name,
                unitType: unitType,
                sizeM2: sizeM2,
                bedrooms: bedrooms,
                bathrooms: bathrooms,
                furnished: furnished,
                privateBathroom: privateBathroom,
                streetFacing: streetFacing,
                covered: covered,
                notes: notes,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UnitsTable, LocalUnit>(table),
                  BaseReferences<_$AppDatabase, $UnitsTable, LocalUnit>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UnitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UnitsTable,
      LocalUnit,
      $$UnitsTableFilterComposer,
      $$UnitsTableOrderingComposer,
      $$UnitsTableAnnotationComposer,
      $$UnitsTableCreateCompanionBuilder,
      $$UnitsTableUpdateCompanionBuilder,
      (LocalUnit, BaseReferences<_$AppDatabase, $UnitsTable, LocalUnit>),
      LocalUnit,
      PrefetchHooks Function()
    >;
typedef $$PropertyPhotosTableCreateCompanionBuilder =
    PropertyPhotosCompanion Function({
      required String id,
      required String organisationId,
      Value<String?> buildingId,
      Value<String?> unitId,
      required int width,
      required int height,
      required int position,
      Value<int> rowid,
    });
typedef $$PropertyPhotosTableUpdateCompanionBuilder =
    PropertyPhotosCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String?> buildingId,
      Value<String?> unitId,
      Value<int> width,
      Value<int> height,
      Value<int> position,
      Value<int> rowid,
    });

class $$PropertyPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $PropertyPhotosTable> {
  $$PropertyPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PropertyPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $PropertyPhotosTable> {
  $$PropertyPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PropertyPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $PropertyPhotosTable> {
  $$PropertyPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$PropertyPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PropertyPhotosTable,
          LocalPropertyPhoto,
          $$PropertyPhotosTableFilterComposer,
          $$PropertyPhotosTableOrderingComposer,
          $$PropertyPhotosTableAnnotationComposer,
          $$PropertyPhotosTableCreateCompanionBuilder,
          $$PropertyPhotosTableUpdateCompanionBuilder,
          (
            LocalPropertyPhoto,
            BaseReferences<
              _$AppDatabase,
              $PropertyPhotosTable,
              LocalPropertyPhoto
            >,
          ),
          LocalPropertyPhoto,
          PrefetchHooks Function()
        > {
  $$PropertyPhotosTableTableManager(
    _$AppDatabase db,
    $PropertyPhotosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PropertyPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PropertyPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PropertyPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String?> buildingId = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PropertyPhotosCompanion(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                unitId: unitId,
                width: width,
                height: height,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                Value<String?> buildingId = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                required int width,
                required int height,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => PropertyPhotosCompanion.insert(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                unitId: unitId,
                width: width,
                height: height,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PropertyPhotosTable, LocalPropertyPhoto>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PropertyPhotosTable,
                    LocalPropertyPhoto
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PropertyPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PropertyPhotosTable,
      LocalPropertyPhoto,
      $$PropertyPhotosTableFilterComposer,
      $$PropertyPhotosTableOrderingComposer,
      $$PropertyPhotosTableAnnotationComposer,
      $$PropertyPhotosTableCreateCompanionBuilder,
      $$PropertyPhotosTableUpdateCompanionBuilder,
      (
        LocalPropertyPhoto,
        BaseReferences<_$AppDatabase, $PropertyPhotosTable, LocalPropertyPhoto>,
      ),
      LocalPropertyPhoto,
      PrefetchHooks Function()
    >;
typedef $$ReplacedIdsTableCreateCompanionBuilder =
    ReplacedIdsCompanion Function({
      required String temporaryId,
      required String realId,
      Value<int> rowid,
    });
typedef $$ReplacedIdsTableUpdateCompanionBuilder =
    ReplacedIdsCompanion Function({
      Value<String> temporaryId,
      Value<String> realId,
      Value<int> rowid,
    });

class $$ReplacedIdsTableFilterComposer
    extends Composer<_$AppDatabase, $ReplacedIdsTable> {
  $$ReplacedIdsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get temporaryId => $composableBuilder(
    column: $table.temporaryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get realId => $composableBuilder(
    column: $table.realId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReplacedIdsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReplacedIdsTable> {
  $$ReplacedIdsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get temporaryId => $composableBuilder(
    column: $table.temporaryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get realId => $composableBuilder(
    column: $table.realId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReplacedIdsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReplacedIdsTable> {
  $$ReplacedIdsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get temporaryId => $composableBuilder(
    column: $table.temporaryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get realId =>
      $composableBuilder(column: $table.realId, builder: (column) => column);
}

class $$ReplacedIdsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReplacedIdsTable,
          ReplacedId,
          $$ReplacedIdsTableFilterComposer,
          $$ReplacedIdsTableOrderingComposer,
          $$ReplacedIdsTableAnnotationComposer,
          $$ReplacedIdsTableCreateCompanionBuilder,
          $$ReplacedIdsTableUpdateCompanionBuilder,
          (
            ReplacedId,
            BaseReferences<_$AppDatabase, $ReplacedIdsTable, ReplacedId>,
          ),
          ReplacedId,
          PrefetchHooks Function()
        > {
  $$ReplacedIdsTableTableManager(_$AppDatabase db, $ReplacedIdsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReplacedIdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReplacedIdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReplacedIdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> temporaryId = const Value.absent(),
                Value<String> realId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReplacedIdsCompanion(
                temporaryId: temporaryId,
                realId: realId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String temporaryId,
                required String realId,
                Value<int> rowid = const Value.absent(),
              }) => ReplacedIdsCompanion.insert(
                temporaryId: temporaryId,
                realId: realId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReplacedIdsTable, ReplacedId>(table),
                  BaseReferences<_$AppDatabase, $ReplacedIdsTable, ReplacedId>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReplacedIdsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReplacedIdsTable,
      ReplacedId,
      $$ReplacedIdsTableFilterComposer,
      $$ReplacedIdsTableOrderingComposer,
      $$ReplacedIdsTableAnnotationComposer,
      $$ReplacedIdsTableCreateCompanionBuilder,
      $$ReplacedIdsTableUpdateCompanionBuilder,
      (
        ReplacedId,
        BaseReferences<_$AppDatabase, $ReplacedIdsTable, ReplacedId>,
      ),
      ReplacedId,
      PrefetchHooks Function()
    >;
typedef $$TenantsTableCreateCompanionBuilder = TenantsCompanion Function({
  required String id,
  required String organisationId,
  required String fullName,
  Value<String?> phone,
  Value<String?> email,
  Value<String> notes,
  Value<bool> linked,
  Value<String?> currentUnitId,
  Value<bool> archived,
  Value<int> rowid,
});
typedef $$TenantsTableUpdateCompanionBuilder = TenantsCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> fullName,
  Value<String?> phone,
  Value<String?> email,
  Value<String> notes,
  Value<bool> linked,
  Value<String?> currentUnitId,
  Value<bool> archived,
  Value<int> rowid,
});

class $$TenantsTableFilterComposer
    extends Composer<_$AppDatabase, $TenantsTable> {
  $$TenantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get linked => $composableBuilder(
    column: $table.linked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currentUnitId => $composableBuilder(
    column: $table.currentUnitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TenantsTableOrderingComposer
    extends Composer<_$AppDatabase, $TenantsTable> {
  $$TenantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get linked => $composableBuilder(
    column: $table.linked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currentUnitId => $composableBuilder(
    column: $table.currentUnitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TenantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TenantsTable> {
  $$TenantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get linked =>
      $composableBuilder(column: $table.linked, builder: (column) => column);

  GeneratedColumn<String> get currentUnitId => $composableBuilder(
    column: $table.currentUnitId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);
}

class $$TenantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TenantsTable,
          LocalTenant,
          $$TenantsTableFilterComposer,
          $$TenantsTableOrderingComposer,
          $$TenantsTableAnnotationComposer,
          $$TenantsTableCreateCompanionBuilder,
          $$TenantsTableUpdateCompanionBuilder,
          (
            LocalTenant,
            BaseReferences<_$AppDatabase, $TenantsTable, LocalTenant>,
          ),
          LocalTenant,
          PrefetchHooks Function()
        > {
  $$TenantsTableTableManager(_$AppDatabase db, $TenantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TenantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TenantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TenantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> linked = const Value.absent(),
                Value<String?> currentUnitId = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TenantsCompanion(
                id: id,
                organisationId: organisationId,
                fullName: fullName,
                phone: phone,
                email: email,
                notes: notes,
                linked: linked,
                currentUnitId: currentUnitId,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String fullName,
                Value<String?> phone = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> linked = const Value.absent(),
                Value<String?> currentUnitId = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TenantsCompanion.insert(
                id: id,
                organisationId: organisationId,
                fullName: fullName,
                phone: phone,
                email: email,
                notes: notes,
                linked: linked,
                currentUnitId: currentUnitId,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TenantsTable, LocalTenant>(table),
                  BaseReferences<_$AppDatabase, $TenantsTable, LocalTenant>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TenantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TenantsTable,
      LocalTenant,
      $$TenantsTableFilterComposer,
      $$TenantsTableOrderingComposer,
      $$TenantsTableAnnotationComposer,
      $$TenantsTableCreateCompanionBuilder,
      $$TenantsTableUpdateCompanionBuilder,
      (LocalTenant, BaseReferences<_$AppDatabase, $TenantsTable, LocalTenant>),
      LocalTenant,
      PrefetchHooks Function()
    >;
typedef $$LeasesTableCreateCompanionBuilder = LeasesCompanion Function({
  required String id,
  required String organisationId,
  required String unitId,
  required String tenantId,
  required String startDate,
  Value<String?> endDate,
  required String rentAmount,
  required String rentCurrency,
  required int rentPeriodMonths,
  required int dueDay,
  Value<String?> depositAmount,
  Value<String?> depositCurrency,
  Value<int?> noticeDays,
  Value<String?> lateFeeKind,
  Value<String?> lateFeeAmount,
  Value<String?> lateFeeCurrency,
  Value<String?> lateFeePercent,
  Value<int?> lateFeeGraceDays,
  Value<String?> billingStartsOn,
  Value<String?> endedOn,
  Value<bool> acknowledged,
  Value<int> rowid,
});
typedef $$LeasesTableUpdateCompanionBuilder = LeasesCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> unitId,
  Value<String> tenantId,
  Value<String> startDate,
  Value<String?> endDate,
  Value<String> rentAmount,
  Value<String> rentCurrency,
  Value<int> rentPeriodMonths,
  Value<int> dueDay,
  Value<String?> depositAmount,
  Value<String?> depositCurrency,
  Value<int?> noticeDays,
  Value<String?> lateFeeKind,
  Value<String?> lateFeeAmount,
  Value<String?> lateFeeCurrency,
  Value<String?> lateFeePercent,
  Value<int?> lateFeeGraceDays,
  Value<String?> billingStartsOn,
  Value<String?> endedOn,
  Value<bool> acknowledged,
  Value<int> rowid,
});

class $$LeasesTableFilterComposer
    extends Composer<_$AppDatabase, $LeasesTable> {
  $$LeasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rentAmount => $composableBuilder(
    column: $table.rentAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rentCurrency => $composableBuilder(
    column: $table.rentCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rentPeriodMonths => $composableBuilder(
    column: $table.rentPeriodMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get depositAmount => $composableBuilder(
    column: $table.depositAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get depositCurrency => $composableBuilder(
    column: $table.depositCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noticeDays => $composableBuilder(
    column: $table.noticeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lateFeeKind => $composableBuilder(
    column: $table.lateFeeKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lateFeeAmount => $composableBuilder(
    column: $table.lateFeeAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lateFeeCurrency => $composableBuilder(
    column: $table.lateFeeCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lateFeePercent => $composableBuilder(
    column: $table.lateFeePercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lateFeeGraceDays => $composableBuilder(
    column: $table.lateFeeGraceDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingStartsOn => $composableBuilder(
    column: $table.billingStartsOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endedOn => $composableBuilder(
    column: $table.endedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LeasesTableOrderingComposer
    extends Composer<_$AppDatabase, $LeasesTable> {
  $$LeasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tenantId => $composableBuilder(
    column: $table.tenantId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rentAmount => $composableBuilder(
    column: $table.rentAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rentCurrency => $composableBuilder(
    column: $table.rentCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rentPeriodMonths => $composableBuilder(
    column: $table.rentPeriodMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get depositAmount => $composableBuilder(
    column: $table.depositAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get depositCurrency => $composableBuilder(
    column: $table.depositCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noticeDays => $composableBuilder(
    column: $table.noticeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lateFeeKind => $composableBuilder(
    column: $table.lateFeeKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lateFeeAmount => $composableBuilder(
    column: $table.lateFeeAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lateFeeCurrency => $composableBuilder(
    column: $table.lateFeeCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lateFeePercent => $composableBuilder(
    column: $table.lateFeePercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lateFeeGraceDays => $composableBuilder(
    column: $table.lateFeeGraceDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingStartsOn => $composableBuilder(
    column: $table.billingStartsOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endedOn => $composableBuilder(
    column: $table.endedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LeasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LeasesTable> {
  $$LeasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get tenantId =>
      $composableBuilder(column: $table.tenantId, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get rentAmount => $composableBuilder(
    column: $table.rentAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rentCurrency => $composableBuilder(
    column: $table.rentCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rentPeriodMonths => $composableBuilder(
    column: $table.rentPeriodMonths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<String> get depositAmount => $composableBuilder(
    column: $table.depositAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get depositCurrency => $composableBuilder(
    column: $table.depositCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get noticeDays => $composableBuilder(
    column: $table.noticeDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lateFeeKind => $composableBuilder(
    column: $table.lateFeeKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lateFeeAmount => $composableBuilder(
    column: $table.lateFeeAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lateFeeCurrency => $composableBuilder(
    column: $table.lateFeeCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lateFeePercent => $composableBuilder(
    column: $table.lateFeePercent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lateFeeGraceDays => $composableBuilder(
    column: $table.lateFeeGraceDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billingStartsOn => $composableBuilder(
    column: $table.billingStartsOn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get endedOn =>
      $composableBuilder(column: $table.endedOn, builder: (column) => column);

  GeneratedColumn<bool> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => column,
  );
}

class $$LeasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LeasesTable,
          LocalLease,
          $$LeasesTableFilterComposer,
          $$LeasesTableOrderingComposer,
          $$LeasesTableAnnotationComposer,
          $$LeasesTableCreateCompanionBuilder,
          $$LeasesTableUpdateCompanionBuilder,
          (LocalLease, BaseReferences<_$AppDatabase, $LeasesTable, LocalLease>),
          LocalLease,
          PrefetchHooks Function()
        > {
  $$LeasesTableTableManager(_$AppDatabase db, $LeasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LeasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LeasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LeasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> unitId = const Value.absent(),
                Value<String> tenantId = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<String> rentAmount = const Value.absent(),
                Value<String> rentCurrency = const Value.absent(),
                Value<int> rentPeriodMonths = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<String?> depositAmount = const Value.absent(),
                Value<String?> depositCurrency = const Value.absent(),
                Value<int?> noticeDays = const Value.absent(),
                Value<String?> lateFeeKind = const Value.absent(),
                Value<String?> lateFeeAmount = const Value.absent(),
                Value<String?> lateFeeCurrency = const Value.absent(),
                Value<String?> lateFeePercent = const Value.absent(),
                Value<int?> lateFeeGraceDays = const Value.absent(),
                Value<String?> billingStartsOn = const Value.absent(),
                Value<String?> endedOn = const Value.absent(),
                Value<bool> acknowledged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LeasesCompanion(
                id: id,
                organisationId: organisationId,
                unitId: unitId,
                tenantId: tenantId,
                startDate: startDate,
                endDate: endDate,
                rentAmount: rentAmount,
                rentCurrency: rentCurrency,
                rentPeriodMonths: rentPeriodMonths,
                dueDay: dueDay,
                depositAmount: depositAmount,
                depositCurrency: depositCurrency,
                noticeDays: noticeDays,
                lateFeeKind: lateFeeKind,
                lateFeeAmount: lateFeeAmount,
                lateFeeCurrency: lateFeeCurrency,
                lateFeePercent: lateFeePercent,
                lateFeeGraceDays: lateFeeGraceDays,
                billingStartsOn: billingStartsOn,
                endedOn: endedOn,
                acknowledged: acknowledged,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String unitId,
                required String tenantId,
                required String startDate,
                Value<String?> endDate = const Value.absent(),
                required String rentAmount,
                required String rentCurrency,
                required int rentPeriodMonths,
                required int dueDay,
                Value<String?> depositAmount = const Value.absent(),
                Value<String?> depositCurrency = const Value.absent(),
                Value<int?> noticeDays = const Value.absent(),
                Value<String?> lateFeeKind = const Value.absent(),
                Value<String?> lateFeeAmount = const Value.absent(),
                Value<String?> lateFeeCurrency = const Value.absent(),
                Value<String?> lateFeePercent = const Value.absent(),
                Value<int?> lateFeeGraceDays = const Value.absent(),
                Value<String?> billingStartsOn = const Value.absent(),
                Value<String?> endedOn = const Value.absent(),
                Value<bool> acknowledged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LeasesCompanion.insert(
                id: id,
                organisationId: organisationId,
                unitId: unitId,
                tenantId: tenantId,
                startDate: startDate,
                endDate: endDate,
                rentAmount: rentAmount,
                rentCurrency: rentCurrency,
                rentPeriodMonths: rentPeriodMonths,
                dueDay: dueDay,
                depositAmount: depositAmount,
                depositCurrency: depositCurrency,
                noticeDays: noticeDays,
                lateFeeKind: lateFeeKind,
                lateFeeAmount: lateFeeAmount,
                lateFeeCurrency: lateFeeCurrency,
                lateFeePercent: lateFeePercent,
                lateFeeGraceDays: lateFeeGraceDays,
                billingStartsOn: billingStartsOn,
                endedOn: endedOn,
                acknowledged: acknowledged,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LeasesTable, LocalLease>(table),
                  BaseReferences<_$AppDatabase, $LeasesTable, LocalLease>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LeasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LeasesTable,
      LocalLease,
      $$LeasesTableFilterComposer,
      $$LeasesTableOrderingComposer,
      $$LeasesTableAnnotationComposer,
      $$LeasesTableCreateCompanionBuilder,
      $$LeasesTableUpdateCompanionBuilder,
      (LocalLease, BaseReferences<_$AppDatabase, $LeasesTable, LocalLease>),
      LocalLease,
      PrefetchHooks Function()
    >;
typedef $$DepositEntriesTableCreateCompanionBuilder =
    DepositEntriesCompanion Function({
      required String id,
      required String organisationId,
      required String leaseId,
      required String kind,
      required String amount,
      required String currency,
      required String entryDate,
      Value<String> reason,
      Value<String?> reverses,
      Value<int?> madeAt,
      Value<int> rowid,
    });
typedef $$DepositEntriesTableUpdateCompanionBuilder =
    DepositEntriesCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> leaseId,
      Value<String> kind,
      Value<String> amount,
      Value<String> currency,
      Value<String> entryDate,
      Value<String> reason,
      Value<String?> reverses,
      Value<int?> madeAt,
      Value<int> rowid,
    });

class $$DepositEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $DepositEntriesTable> {
  $$DepositEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entryDate => $composableBuilder(
    column: $table.entryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reverses => $composableBuilder(
    column: $table.reverses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DepositEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $DepositEntriesTable> {
  $$DepositEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entryDate => $composableBuilder(
    column: $table.entryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reverses => $composableBuilder(
    column: $table.reverses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DepositEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DepositEntriesTable> {
  $$DepositEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get leaseId =>
      $composableBuilder(column: $table.leaseId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get entryDate =>
      $composableBuilder(column: $table.entryDate, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get reverses =>
      $composableBuilder(column: $table.reverses, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);
}

class $$DepositEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DepositEntriesTable,
          LocalDepositEntry,
          $$DepositEntriesTableFilterComposer,
          $$DepositEntriesTableOrderingComposer,
          $$DepositEntriesTableAnnotationComposer,
          $$DepositEntriesTableCreateCompanionBuilder,
          $$DepositEntriesTableUpdateCompanionBuilder,
          (
            LocalDepositEntry,
            BaseReferences<
              _$AppDatabase,
              $DepositEntriesTable,
              LocalDepositEntry
            >,
          ),
          LocalDepositEntry,
          PrefetchHooks Function()
        > {
  $$DepositEntriesTableTableManager(
    _$AppDatabase db,
    $DepositEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DepositEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DepositEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DepositEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> leaseId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> entryDate = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> reverses = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DepositEntriesCompanion(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                kind: kind,
                amount: amount,
                currency: currency,
                entryDate: entryDate,
                reason: reason,
                reverses: reverses,
                madeAt: madeAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String leaseId,
                required String kind,
                required String amount,
                required String currency,
                required String entryDate,
                Value<String> reason = const Value.absent(),
                Value<String?> reverses = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DepositEntriesCompanion.insert(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                kind: kind,
                amount: amount,
                currency: currency,
                entryDate: entryDate,
                reason: reason,
                reverses: reverses,
                madeAt: madeAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DepositEntriesTable, LocalDepositEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DepositEntriesTable,
                    LocalDepositEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DepositEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DepositEntriesTable,
      LocalDepositEntry,
      $$DepositEntriesTableFilterComposer,
      $$DepositEntriesTableOrderingComposer,
      $$DepositEntriesTableAnnotationComposer,
      $$DepositEntriesTableCreateCompanionBuilder,
      $$DepositEntriesTableUpdateCompanionBuilder,
      (
        LocalDepositEntry,
        BaseReferences<_$AppDatabase, $DepositEntriesTable, LocalDepositEntry>,
      ),
      LocalDepositEntry,
      PrefetchHooks Function()
    >;
typedef $$LeaseDocumentsTableCreateCompanionBuilder =
    LeaseDocumentsCompanion Function({
      required String id,
      required String organisationId,
      required String leaseId,
      required String kind,
      required int pages,
      required int sizeBytes,
      required int position,
      Value<int> rowid,
    });
typedef $$LeaseDocumentsTableUpdateCompanionBuilder =
    LeaseDocumentsCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> leaseId,
      Value<String> kind,
      Value<int> pages,
      Value<int> sizeBytes,
      Value<int> position,
      Value<int> rowid,
    });

class $$LeaseDocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $LeaseDocumentsTable> {
  $$LeaseDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LeaseDocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LeaseDocumentsTable> {
  $$LeaseDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pages => $composableBuilder(
    column: $table.pages,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LeaseDocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LeaseDocumentsTable> {
  $$LeaseDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get leaseId =>
      $composableBuilder(column: $table.leaseId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get pages =>
      $composableBuilder(column: $table.pages, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);
}

class $$LeaseDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LeaseDocumentsTable,
          LocalLeaseDocument,
          $$LeaseDocumentsTableFilterComposer,
          $$LeaseDocumentsTableOrderingComposer,
          $$LeaseDocumentsTableAnnotationComposer,
          $$LeaseDocumentsTableCreateCompanionBuilder,
          $$LeaseDocumentsTableUpdateCompanionBuilder,
          (
            LocalLeaseDocument,
            BaseReferences<
              _$AppDatabase,
              $LeaseDocumentsTable,
              LocalLeaseDocument
            >,
          ),
          LocalLeaseDocument,
          PrefetchHooks Function()
        > {
  $$LeaseDocumentsTableTableManager(
    _$AppDatabase db,
    $LeaseDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LeaseDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LeaseDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LeaseDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> leaseId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> pages = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LeaseDocumentsCompanion(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                kind: kind,
                pages: pages,
                sizeBytes: sizeBytes,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String leaseId,
                required String kind,
                required int pages,
                required int sizeBytes,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => LeaseDocumentsCompanion.insert(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                kind: kind,
                pages: pages,
                sizeBytes: sizeBytes,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LeaseDocumentsTable, LocalLeaseDocument>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LeaseDocumentsTable,
                    LocalLeaseDocument
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LeaseDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LeaseDocumentsTable,
      LocalLeaseDocument,
      $$LeaseDocumentsTableFilterComposer,
      $$LeaseDocumentsTableOrderingComposer,
      $$LeaseDocumentsTableAnnotationComposer,
      $$LeaseDocumentsTableCreateCompanionBuilder,
      $$LeaseDocumentsTableUpdateCompanionBuilder,
      (
        LocalLeaseDocument,
        BaseReferences<_$AppDatabase, $LeaseDocumentsTable, LocalLeaseDocument>,
      ),
      LocalLeaseDocument,
      PrefetchHooks Function()
    >;
typedef $$InvoicesTableCreateCompanionBuilder = InvoicesCompanion Function({
  required String id,
  required String organisationId,
  required String leaseId,
  required String kind,
  Value<String?> number,
  required String amount,
  required String currency,
  required String issueDate,
  required String dueDate,
  Value<String?> periodStart,
  Value<String?> periodEnd,
  Value<String> note,
  Value<String?> credits,
  Value<String?> lateFeeFor,
  Value<int?> madeAt,
  required int createdAt,
  Value<int> rowid,
});
typedef $$InvoicesTableUpdateCompanionBuilder = InvoicesCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> leaseId,
  Value<String> kind,
  Value<String?> number,
  Value<String> amount,
  Value<String> currency,
  Value<String> issueDate,
  Value<String> dueDate,
  Value<String?> periodStart,
  Value<String?> periodEnd,
  Value<String> note,
  Value<String?> credits,
  Value<String?> lateFeeFor,
  Value<int?> madeAt,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$InvoicesTableFilterComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issueDate => $composableBuilder(
    column: $table.issueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lateFeeFor => $composableBuilder(
    column: $table.lateFeeFor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issueDate => $composableBuilder(
    column: $table.issueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lateFeeFor => $composableBuilder(
    column: $table.lateFeeFor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get leaseId =>
      $composableBuilder(column: $table.leaseId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get issueDate =>
      $composableBuilder(column: $table.issueDate, builder: (column) => column);

  GeneratedColumn<String> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get credits =>
      $composableBuilder(column: $table.credits, builder: (column) => column);

  GeneratedColumn<String> get lateFeeFor => $composableBuilder(
    column: $table.lateFeeFor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$InvoicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvoicesTable,
          LocalInvoice,
          $$InvoicesTableFilterComposer,
          $$InvoicesTableOrderingComposer,
          $$InvoicesTableAnnotationComposer,
          $$InvoicesTableCreateCompanionBuilder,
          $$InvoicesTableUpdateCompanionBuilder,
          (
            LocalInvoice,
            BaseReferences<_$AppDatabase, $InvoicesTable, LocalInvoice>,
          ),
          LocalInvoice,
          PrefetchHooks Function()
        > {
  $$InvoicesTableTableManager(_$AppDatabase db, $InvoicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> leaseId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> number = const Value.absent(),
                Value<String> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> issueDate = const Value.absent(),
                Value<String> dueDate = const Value.absent(),
                Value<String?> periodStart = const Value.absent(),
                Value<String?> periodEnd = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> credits = const Value.absent(),
                Value<String?> lateFeeFor = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvoicesCompanion(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                kind: kind,
                number: number,
                amount: amount,
                currency: currency,
                issueDate: issueDate,
                dueDate: dueDate,
                periodStart: periodStart,
                periodEnd: periodEnd,
                note: note,
                credits: credits,
                lateFeeFor: lateFeeFor,
                madeAt: madeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String leaseId,
                required String kind,
                Value<String?> number = const Value.absent(),
                required String amount,
                required String currency,
                required String issueDate,
                required String dueDate,
                Value<String?> periodStart = const Value.absent(),
                Value<String?> periodEnd = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> credits = const Value.absent(),
                Value<String?> lateFeeFor = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => InvoicesCompanion.insert(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                kind: kind,
                number: number,
                amount: amount,
                currency: currency,
                issueDate: issueDate,
                dueDate: dueDate,
                periodStart: periodStart,
                periodEnd: periodEnd,
                note: note,
                credits: credits,
                lateFeeFor: lateFeeFor,
                madeAt: madeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvoicesTable, LocalInvoice>(table),
                  BaseReferences<_$AppDatabase, $InvoicesTable, LocalInvoice>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvoicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvoicesTable,
      LocalInvoice,
      $$InvoicesTableFilterComposer,
      $$InvoicesTableOrderingComposer,
      $$InvoicesTableAnnotationComposer,
      $$InvoicesTableCreateCompanionBuilder,
      $$InvoicesTableUpdateCompanionBuilder,
      (
        LocalInvoice,
        BaseReferences<_$AppDatabase, $InvoicesTable, LocalInvoice>,
      ),
      LocalInvoice,
      PrefetchHooks Function()
    >;
typedef $$PaymentsTableCreateCompanionBuilder = PaymentsCompanion Function({
  required String id,
  required String organisationId,
  required String leaseId,
  required String amount,
  required String currency,
  required String paidOn,
  required String method,
  Value<String> reference,
  Value<String> note,
  Value<String> channel,
  Value<int?> madeAt,
  required int createdAt,
  Value<int> rowid,
});
typedef $$PaymentsTableUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> leaseId,
  Value<String> amount,
  Value<String> currency,
  Value<String> paidOn,
  Value<String> method,
  Value<String> reference,
  Value<String> note,
  Value<String> channel,
  Value<int?> madeAt,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$PaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channel => $composableBuilder(
    column: $table.channel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get leaseId =>
      $composableBuilder(column: $table.leaseId, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get paidOn =>
      $composableBuilder(column: $table.paidOn, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get channel =>
      $composableBuilder(column: $table.channel, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentsTable,
          LocalPayment,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (
            LocalPayment,
            BaseReferences<_$AppDatabase, $PaymentsTable, LocalPayment>,
          ),
          LocalPayment,
          PrefetchHooks Function()
        > {
  $$PaymentsTableTableManager(_$AppDatabase db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> leaseId = const Value.absent(),
                Value<String> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> paidOn = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                amount: amount,
                currency: currency,
                paidOn: paidOn,
                method: method,
                reference: reference,
                note: note,
                channel: channel,
                madeAt: madeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String leaseId,
                required String amount,
                required String currency,
                required String paidOn,
                required String method,
                Value<String> reference = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> channel = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                organisationId: organisationId,
                leaseId: leaseId,
                amount: amount,
                currency: currency,
                paidOn: paidOn,
                method: method,
                reference: reference,
                note: note,
                channel: channel,
                madeAt: madeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentsTable, LocalPayment>(table),
                  BaseReferences<_$AppDatabase, $PaymentsTable, LocalPayment>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentsTable,
      LocalPayment,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (
        LocalPayment,
        BaseReferences<_$AppDatabase, $PaymentsTable, LocalPayment>,
      ),
      LocalPayment,
      PrefetchHooks Function()
    >;
typedef $$ReceiptsTableCreateCompanionBuilder = ReceiptsCompanion Function({
  required String id,
  required String organisationId,
  required String paymentId,
  required String leaseId,
  required String number,
  required String balanceAfter,
  required String currency,
  required String issuedOn,
  Value<int> rowid,
});
typedef $$ReceiptsTableUpdateCompanionBuilder = ReceiptsCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> paymentId,
  Value<String> leaseId,
  Value<String> number,
  Value<String> balanceAfter,
  Value<String> currency,
  Value<String> issuedOn,
  Value<int> rowid,
});

class $$ReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get balanceAfter => $composableBuilder(
    column: $table.balanceAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get issuedOn => $composableBuilder(
    column: $table.issuedOn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get balanceAfter => $composableBuilder(
    column: $table.balanceAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get issuedOn => $composableBuilder(
    column: $table.issuedOn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentId =>
      $composableBuilder(column: $table.paymentId, builder: (column) => column);

  GeneratedColumn<String> get leaseId =>
      $composableBuilder(column: $table.leaseId, builder: (column) => column);

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get balanceAfter => $composableBuilder(
    column: $table.balanceAfter,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get issuedOn =>
      $composableBuilder(column: $table.issuedOn, builder: (column) => column);
}

class $$ReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptsTable,
          LocalReceipt,
          $$ReceiptsTableFilterComposer,
          $$ReceiptsTableOrderingComposer,
          $$ReceiptsTableAnnotationComposer,
          $$ReceiptsTableCreateCompanionBuilder,
          $$ReceiptsTableUpdateCompanionBuilder,
          (
            LocalReceipt,
            BaseReferences<_$AppDatabase, $ReceiptsTable, LocalReceipt>,
          ),
          LocalReceipt,
          PrefetchHooks Function()
        > {
  $$ReceiptsTableTableManager(_$AppDatabase db, $ReceiptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> paymentId = const Value.absent(),
                Value<String> leaseId = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<String> balanceAfter = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> issuedOn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion(
                id: id,
                organisationId: organisationId,
                paymentId: paymentId,
                leaseId: leaseId,
                number: number,
                balanceAfter: balanceAfter,
                currency: currency,
                issuedOn: issuedOn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String paymentId,
                required String leaseId,
                required String number,
                required String balanceAfter,
                required String currency,
                required String issuedOn,
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion.insert(
                id: id,
                organisationId: organisationId,
                paymentId: paymentId,
                leaseId: leaseId,
                number: number,
                balanceAfter: balanceAfter,
                currency: currency,
                issuedOn: issuedOn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptsTable, LocalReceipt>(table),
                  BaseReferences<_$AppDatabase, $ReceiptsTable, LocalReceipt>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptsTable,
      LocalReceipt,
      $$ReceiptsTableFilterComposer,
      $$ReceiptsTableOrderingComposer,
      $$ReceiptsTableAnnotationComposer,
      $$ReceiptsTableCreateCompanionBuilder,
      $$ReceiptsTableUpdateCompanionBuilder,
      (
        LocalReceipt,
        BaseReferences<_$AppDatabase, $ReceiptsTable, LocalReceipt>,
      ),
      LocalReceipt,
      PrefetchHooks Function()
    >;
typedef $$ReversalsTableCreateCompanionBuilder = ReversalsCompanion Function({
  required String id,
  required String organisationId,
  Value<String?> invoiceId,
  Value<String?> paymentId,
  required String reason,
  required String reversedOn,
  Value<int?> madeAt,
  Value<int> rowid,
});
typedef $$ReversalsTableUpdateCompanionBuilder = ReversalsCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String?> invoiceId,
  Value<String?> paymentId,
  Value<String> reason,
  Value<String> reversedOn,
  Value<int?> madeAt,
  Value<int> rowid,
});

class $$ReversalsTableFilterComposer
    extends Composer<_$AppDatabase, $ReversalsTable> {
  $$ReversalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceId => $composableBuilder(
    column: $table.invoiceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversedOn => $composableBuilder(
    column: $table.reversedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReversalsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReversalsTable> {
  $$ReversalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceId => $composableBuilder(
    column: $table.invoiceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentId => $composableBuilder(
    column: $table.paymentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversedOn => $composableBuilder(
    column: $table.reversedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReversalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReversalsTable> {
  $$ReversalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceId =>
      $composableBuilder(column: $table.invoiceId, builder: (column) => column);

  GeneratedColumn<String> get paymentId =>
      $composableBuilder(column: $table.paymentId, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get reversedOn => $composableBuilder(
    column: $table.reversedOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);
}

class $$ReversalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReversalsTable,
          LocalReversal,
          $$ReversalsTableFilterComposer,
          $$ReversalsTableOrderingComposer,
          $$ReversalsTableAnnotationComposer,
          $$ReversalsTableCreateCompanionBuilder,
          $$ReversalsTableUpdateCompanionBuilder,
          (
            LocalReversal,
            BaseReferences<_$AppDatabase, $ReversalsTable, LocalReversal>,
          ),
          LocalReversal,
          PrefetchHooks Function()
        > {
  $$ReversalsTableTableManager(_$AppDatabase db, $ReversalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReversalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReversalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReversalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String?> invoiceId = const Value.absent(),
                Value<String?> paymentId = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String> reversedOn = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReversalsCompanion(
                id: id,
                organisationId: organisationId,
                invoiceId: invoiceId,
                paymentId: paymentId,
                reason: reason,
                reversedOn: reversedOn,
                madeAt: madeAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                Value<String?> invoiceId = const Value.absent(),
                Value<String?> paymentId = const Value.absent(),
                required String reason,
                required String reversedOn,
                Value<int?> madeAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReversalsCompanion.insert(
                id: id,
                organisationId: organisationId,
                invoiceId: invoiceId,
                paymentId: paymentId,
                reason: reason,
                reversedOn: reversedOn,
                madeAt: madeAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReversalsTable, LocalReversal>(table),
                  BaseReferences<_$AppDatabase, $ReversalsTable, LocalReversal>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReversalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReversalsTable,
      LocalReversal,
      $$ReversalsTableFilterComposer,
      $$ReversalsTableOrderingComposer,
      $$ReversalsTableAnnotationComposer,
      $$ReversalsTableCreateCompanionBuilder,
      $$ReversalsTableUpdateCompanionBuilder,
      (
        LocalReversal,
        BaseReferences<_$AppDatabase, $ReversalsTable, LocalReversal>,
      ),
      LocalReversal,
      PrefetchHooks Function()
    >;
typedef $$NotificationsTableCreateCompanionBuilder =
    NotificationsCompanion Function({
      required String id,
      required String kind,
      required String category,
      Value<String?> organisationId,
      required String details,
      Value<String> targetEntity,
      Value<String> targetId,
      Value<String?> refused,
      required int createdAt,
      Value<int?> readAt,
      Value<int> rowid,
    });
typedef $$NotificationsTableUpdateCompanionBuilder =
    NotificationsCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> category,
      Value<String?> organisationId,
      Value<String> details,
      Value<String> targetEntity,
      Value<String> targetId,
      Value<String?> refused,
      Value<int> createdAt,
      Value<int?> readAt,
      Value<int> rowid,
    });

class $$NotificationsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetEntity => $composableBuilder(
    column: $table.targetEntity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refused => $composableBuilder(
    column: $table.refused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetEntity => $composableBuilder(
    column: $table.targetEntity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetId => $composableBuilder(
    column: $table.targetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refused => $composableBuilder(
    column: $table.refused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readAt => $composableBuilder(
    column: $table.readAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationsTable> {
  $$NotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<String> get targetEntity => $composableBuilder(
    column: $table.targetEntity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetId =>
      $composableBuilder(column: $table.targetId, builder: (column) => column);

  GeneratedColumn<String> get refused =>
      $composableBuilder(column: $table.refused, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get readAt =>
      $composableBuilder(column: $table.readAt, builder: (column) => column);
}

class $$NotificationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationsTable,
          LocalNotification,
          $$NotificationsTableFilterComposer,
          $$NotificationsTableOrderingComposer,
          $$NotificationsTableAnnotationComposer,
          $$NotificationsTableCreateCompanionBuilder,
          $$NotificationsTableUpdateCompanionBuilder,
          (
            LocalNotification,
            BaseReferences<
              _$AppDatabase,
              $NotificationsTable,
              LocalNotification
            >,
          ),
          LocalNotification,
          PrefetchHooks Function()
        > {
  $$NotificationsTableTableManager(_$AppDatabase db, $NotificationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> organisationId = const Value.absent(),
                Value<String> details = const Value.absent(),
                Value<String> targetEntity = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String?> refused = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationsCompanion(
                id: id,
                kind: kind,
                category: category,
                organisationId: organisationId,
                details: details,
                targetEntity: targetEntity,
                targetId: targetId,
                refused: refused,
                createdAt: createdAt,
                readAt: readAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String category,
                Value<String?> organisationId = const Value.absent(),
                required String details,
                Value<String> targetEntity = const Value.absent(),
                Value<String> targetId = const Value.absent(),
                Value<String?> refused = const Value.absent(),
                required int createdAt,
                Value<int?> readAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationsCompanion.insert(
                id: id,
                kind: kind,
                category: category,
                organisationId: organisationId,
                details: details,
                targetEntity: targetEntity,
                targetId: targetId,
                refused: refused,
                createdAt: createdAt,
                readAt: readAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotificationsTable, LocalNotification>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NotificationsTable,
                    LocalNotification
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationsTable,
      LocalNotification,
      $$NotificationsTableFilterComposer,
      $$NotificationsTableOrderingComposer,
      $$NotificationsTableAnnotationComposer,
      $$NotificationsTableCreateCompanionBuilder,
      $$NotificationsTableUpdateCompanionBuilder,
      (
        LocalNotification,
        BaseReferences<_$AppDatabase, $NotificationsTable, LocalNotification>,
      ),
      LocalNotification,
      PrefetchHooks Function()
    >;
typedef $$RepairRequestsTableCreateCompanionBuilder =
    RepairRequestsCompanion Function({
      required String id,
      required String organisationId,
      required String buildingId,
      Value<String?> unitId,
      Value<String?> leaseId,
      Value<String?> reportedById,
      Value<String> reportedByName,
      required String category,
      required String urgency,
      required String description,
      Value<bool?> mayEnter,
      Value<String> visitTimes,
      required String status,
      Value<String?> assigneeId,
      Value<String> assigneeName,
      Value<String?> workerPhone,
      Value<int?> rating,
      Value<String> ratingComment,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$RepairRequestsTableUpdateCompanionBuilder =
    RepairRequestsCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> buildingId,
      Value<String?> unitId,
      Value<String?> leaseId,
      Value<String?> reportedById,
      Value<String> reportedByName,
      Value<String> category,
      Value<String> urgency,
      Value<String> description,
      Value<bool?> mayEnter,
      Value<String> visitTimes,
      Value<String> status,
      Value<String?> assigneeId,
      Value<String> assigneeName,
      Value<String?> workerPhone,
      Value<int?> rating,
      Value<String> ratingComment,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$RepairRequestsTableFilterComposer
    extends Composer<_$AppDatabase, $RepairRequestsTable> {
  $$RepairRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedById => $composableBuilder(
    column: $table.reportedById,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reportedByName => $composableBuilder(
    column: $table.reportedByName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urgency => $composableBuilder(
    column: $table.urgency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get mayEnter => $composableBuilder(
    column: $table.mayEnter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visitTimes => $composableBuilder(
    column: $table.visitTimes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workerPhone => $composableBuilder(
    column: $table.workerPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ratingComment => $composableBuilder(
    column: $table.ratingComment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RepairRequestsTableOrderingComposer
    extends Composer<_$AppDatabase, $RepairRequestsTable> {
  $$RepairRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leaseId => $composableBuilder(
    column: $table.leaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedById => $composableBuilder(
    column: $table.reportedById,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reportedByName => $composableBuilder(
    column: $table.reportedByName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urgency => $composableBuilder(
    column: $table.urgency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get mayEnter => $composableBuilder(
    column: $table.mayEnter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visitTimes => $composableBuilder(
    column: $table.visitTimes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workerPhone => $composableBuilder(
    column: $table.workerPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ratingComment => $composableBuilder(
    column: $table.ratingComment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RepairRequestsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepairRequestsTable> {
  $$RepairRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get leaseId =>
      $composableBuilder(column: $table.leaseId, builder: (column) => column);

  GeneratedColumn<String> get reportedById => $composableBuilder(
    column: $table.reportedById,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reportedByName => $composableBuilder(
    column: $table.reportedByName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get urgency =>
      $composableBuilder(column: $table.urgency, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get mayEnter =>
      $composableBuilder(column: $table.mayEnter, builder: (column) => column);

  GeneratedColumn<String> get visitTimes => $composableBuilder(
    column: $table.visitTimes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workerPhone => $composableBuilder(
    column: $table.workerPhone,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get ratingComment => $composableBuilder(
    column: $table.ratingComment,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RepairRequestsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RepairRequestsTable,
          LocalRepair,
          $$RepairRequestsTableFilterComposer,
          $$RepairRequestsTableOrderingComposer,
          $$RepairRequestsTableAnnotationComposer,
          $$RepairRequestsTableCreateCompanionBuilder,
          $$RepairRequestsTableUpdateCompanionBuilder,
          (
            LocalRepair,
            BaseReferences<_$AppDatabase, $RepairRequestsTable, LocalRepair>,
          ),
          LocalRepair,
          PrefetchHooks Function()
        > {
  $$RepairRequestsTableTableManager(
    _$AppDatabase db,
    $RepairRequestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> buildingId = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<String?> leaseId = const Value.absent(),
                Value<String?> reportedById = const Value.absent(),
                Value<String> reportedByName = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> urgency = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<bool?> mayEnter = const Value.absent(),
                Value<String> visitTimes = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> assigneeId = const Value.absent(),
                Value<String> assigneeName = const Value.absent(),
                Value<String?> workerPhone = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<String> ratingComment = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepairRequestsCompanion(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                unitId: unitId,
                leaseId: leaseId,
                reportedById: reportedById,
                reportedByName: reportedByName,
                category: category,
                urgency: urgency,
                description: description,
                mayEnter: mayEnter,
                visitTimes: visitTimes,
                status: status,
                assigneeId: assigneeId,
                assigneeName: assigneeName,
                workerPhone: workerPhone,
                rating: rating,
                ratingComment: ratingComment,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String buildingId,
                Value<String?> unitId = const Value.absent(),
                Value<String?> leaseId = const Value.absent(),
                Value<String?> reportedById = const Value.absent(),
                Value<String> reportedByName = const Value.absent(),
                required String category,
                required String urgency,
                required String description,
                Value<bool?> mayEnter = const Value.absent(),
                Value<String> visitTimes = const Value.absent(),
                required String status,
                Value<String?> assigneeId = const Value.absent(),
                Value<String> assigneeName = const Value.absent(),
                Value<String?> workerPhone = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<String> ratingComment = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RepairRequestsCompanion.insert(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                unitId: unitId,
                leaseId: leaseId,
                reportedById: reportedById,
                reportedByName: reportedByName,
                category: category,
                urgency: urgency,
                description: description,
                mayEnter: mayEnter,
                visitTimes: visitTimes,
                status: status,
                assigneeId: assigneeId,
                assigneeName: assigneeName,
                workerPhone: workerPhone,
                rating: rating,
                ratingComment: ratingComment,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepairRequestsTable, LocalRepair>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RepairRequestsTable,
                    LocalRepair
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RepairRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RepairRequestsTable,
      LocalRepair,
      $$RepairRequestsTableFilterComposer,
      $$RepairRequestsTableOrderingComposer,
      $$RepairRequestsTableAnnotationComposer,
      $$RepairRequestsTableCreateCompanionBuilder,
      $$RepairRequestsTableUpdateCompanionBuilder,
      (
        LocalRepair,
        BaseReferences<_$AppDatabase, $RepairRequestsTable, LocalRepair>,
      ),
      LocalRepair,
      PrefetchHooks Function()
    >;
typedef $$RepairUpdatesTableCreateCompanionBuilder =
    RepairUpdatesCompanion Function({
      required String id,
      required String organisationId,
      required String repairId,
      required String kind,
      Value<String> note,
      Value<String> changes,
      Value<String> assigneeName,
      Value<int?> rating,
      Value<String> byName,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$RepairUpdatesTableUpdateCompanionBuilder =
    RepairUpdatesCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> repairId,
      Value<String> kind,
      Value<String> note,
      Value<String> changes,
      Value<String> assigneeName,
      Value<int?> rating,
      Value<String> byName,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$RepairUpdatesTableFilterComposer
    extends Composer<_$AppDatabase, $RepairUpdatesTable> {
  $$RepairUpdatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repairId => $composableBuilder(
    column: $table.repairId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changes => $composableBuilder(
    column: $table.changes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get byName => $composableBuilder(
    column: $table.byName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RepairUpdatesTableOrderingComposer
    extends Composer<_$AppDatabase, $RepairUpdatesTable> {
  $$RepairUpdatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repairId => $composableBuilder(
    column: $table.repairId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changes => $composableBuilder(
    column: $table.changes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get byName => $composableBuilder(
    column: $table.byName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RepairUpdatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepairUpdatesTable> {
  $$RepairUpdatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repairId =>
      $composableBuilder(column: $table.repairId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get changes =>
      $composableBuilder(column: $table.changes, builder: (column) => column);

  GeneratedColumn<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<String> get byName =>
      $composableBuilder(column: $table.byName, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RepairUpdatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RepairUpdatesTable,
          LocalRepairUpdate,
          $$RepairUpdatesTableFilterComposer,
          $$RepairUpdatesTableOrderingComposer,
          $$RepairUpdatesTableAnnotationComposer,
          $$RepairUpdatesTableCreateCompanionBuilder,
          $$RepairUpdatesTableUpdateCompanionBuilder,
          (
            LocalRepairUpdate,
            BaseReferences<
              _$AppDatabase,
              $RepairUpdatesTable,
              LocalRepairUpdate
            >,
          ),
          LocalRepairUpdate,
          PrefetchHooks Function()
        > {
  $$RepairUpdatesTableTableManager(_$AppDatabase db, $RepairUpdatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairUpdatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairUpdatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairUpdatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> repairId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> changes = const Value.absent(),
                Value<String> assigneeName = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<String> byName = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepairUpdatesCompanion(
                id: id,
                organisationId: organisationId,
                repairId: repairId,
                kind: kind,
                note: note,
                changes: changes,
                assigneeName: assigneeName,
                rating: rating,
                byName: byName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String repairId,
                required String kind,
                Value<String> note = const Value.absent(),
                Value<String> changes = const Value.absent(),
                Value<String> assigneeName = const Value.absent(),
                Value<int?> rating = const Value.absent(),
                Value<String> byName = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => RepairUpdatesCompanion.insert(
                id: id,
                organisationId: organisationId,
                repairId: repairId,
                kind: kind,
                note: note,
                changes: changes,
                assigneeName: assigneeName,
                rating: rating,
                byName: byName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepairUpdatesTable, LocalRepairUpdate>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RepairUpdatesTable,
                    LocalRepairUpdate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RepairUpdatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RepairUpdatesTable,
      LocalRepairUpdate,
      $$RepairUpdatesTableFilterComposer,
      $$RepairUpdatesTableOrderingComposer,
      $$RepairUpdatesTableAnnotationComposer,
      $$RepairUpdatesTableCreateCompanionBuilder,
      $$RepairUpdatesTableUpdateCompanionBuilder,
      (
        LocalRepairUpdate,
        BaseReferences<_$AppDatabase, $RepairUpdatesTable, LocalRepairUpdate>,
      ),
      LocalRepairUpdate,
      PrefetchHooks Function()
    >;
typedef $$RepairPhotosTableCreateCompanionBuilder =
    RepairPhotosCompanion Function({
      required String id,
      required String organisationId,
      required String repairId,
      required String stage,
      required int width,
      required int height,
      required int position,
      Value<String?> uploadedById,
      Value<int> rowid,
    });
typedef $$RepairPhotosTableUpdateCompanionBuilder =
    RepairPhotosCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> repairId,
      Value<String> stage,
      Value<int> width,
      Value<int> height,
      Value<int> position,
      Value<String?> uploadedById,
      Value<int> rowid,
    });

class $$RepairPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $RepairPhotosTable> {
  $$RepairPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repairId => $composableBuilder(
    column: $table.repairId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RepairPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $RepairPhotosTable> {
  $$RepairPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repairId => $composableBuilder(
    column: $table.repairId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RepairPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $RepairPhotosTable> {
  $$RepairPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get repairId =>
      $composableBuilder(column: $table.repairId, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => column,
  );
}

class $$RepairPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RepairPhotosTable,
          LocalRepairPhoto,
          $$RepairPhotosTableFilterComposer,
          $$RepairPhotosTableOrderingComposer,
          $$RepairPhotosTableAnnotationComposer,
          $$RepairPhotosTableCreateCompanionBuilder,
          $$RepairPhotosTableUpdateCompanionBuilder,
          (
            LocalRepairPhoto,
            BaseReferences<_$AppDatabase, $RepairPhotosTable, LocalRepairPhoto>,
          ),
          LocalRepairPhoto,
          PrefetchHooks Function()
        > {
  $$RepairPhotosTableTableManager(_$AppDatabase db, $RepairPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> repairId = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> uploadedById = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepairPhotosCompanion(
                id: id,
                organisationId: organisationId,
                repairId: repairId,
                stage: stage,
                width: width,
                height: height,
                position: position,
                uploadedById: uploadedById,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String repairId,
                required String stage,
                required int width,
                required int height,
                required int position,
                Value<String?> uploadedById = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepairPhotosCompanion.insert(
                id: id,
                organisationId: organisationId,
                repairId: repairId,
                stage: stage,
                width: width,
                height: height,
                position: position,
                uploadedById: uploadedById,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepairPhotosTable, LocalRepairPhoto>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RepairPhotosTable,
                    LocalRepairPhoto
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RepairPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RepairPhotosTable,
      LocalRepairPhoto,
      $$RepairPhotosTableFilterComposer,
      $$RepairPhotosTableOrderingComposer,
      $$RepairPhotosTableAnnotationComposer,
      $$RepairPhotosTableCreateCompanionBuilder,
      $$RepairPhotosTableUpdateCompanionBuilder,
      (
        LocalRepairPhoto,
        BaseReferences<_$AppDatabase, $RepairPhotosTable, LocalRepairPhoto>,
      ),
      LocalRepairPhoto,
      PrefetchHooks Function()
    >;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  required String id,
  required String organisationId,
  Value<String?> buildingId,
  Value<String?> unitId,
  Value<String?> repairId,
  required String category,
  required String amount,
  required String currency,
  required String paidOn,
  required String method,
  Value<String> paidTo,
  Value<String> note,
  Value<String?> reverses,
  Value<String> reason,
  Value<int?> madeAt,
  required int createdAt,
  Value<int> rowid,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String?> buildingId,
  Value<String?> unitId,
  Value<String?> repairId,
  Value<String> category,
  Value<String> amount,
  Value<String> currency,
  Value<String> paidOn,
  Value<String> method,
  Value<String> paidTo,
  Value<String> note,
  Value<String?> reverses,
  Value<String> reason,
  Value<int?> madeAt,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get repairId => $composableBuilder(
    column: $table.repairId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidTo => $composableBuilder(
    column: $table.paidTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reverses => $composableBuilder(
    column: $table.reverses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repairId => $composableBuilder(
    column: $table.repairId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidOn => $composableBuilder(
    column: $table.paidOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidTo => $composableBuilder(
    column: $table.paidTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reverses => $composableBuilder(
    column: $table.reverses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get madeAt => $composableBuilder(
    column: $table.madeAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get repairId =>
      $composableBuilder(column: $table.repairId, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get paidOn =>
      $composableBuilder(column: $table.paidOn, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get paidTo =>
      $composableBuilder(column: $table.paidTo, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get reverses =>
      $composableBuilder(column: $table.reverses, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get madeAt =>
      $composableBuilder(column: $table.madeAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          LocalExpense,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (
            LocalExpense,
            BaseReferences<_$AppDatabase, $ExpensesTable, LocalExpense>,
          ),
          LocalExpense,
          PrefetchHooks Function()
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String?> buildingId = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<String?> repairId = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> paidOn = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> paidTo = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> reverses = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                unitId: unitId,
                repairId: repairId,
                category: category,
                amount: amount,
                currency: currency,
                paidOn: paidOn,
                method: method,
                paidTo: paidTo,
                note: note,
                reverses: reverses,
                reason: reason,
                madeAt: madeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                Value<String?> buildingId = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<String?> repairId = const Value.absent(),
                required String category,
                required String amount,
                required String currency,
                required String paidOn,
                required String method,
                Value<String> paidTo = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> reverses = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int?> madeAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                unitId: unitId,
                repairId: repairId,
                category: category,
                amount: amount,
                currency: currency,
                paidOn: paidOn,
                method: method,
                paidTo: paidTo,
                note: note,
                reverses: reverses,
                reason: reason,
                madeAt: madeAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, LocalExpense>(table),
                  BaseReferences<_$AppDatabase, $ExpensesTable, LocalExpense>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      LocalExpense,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (
        LocalExpense,
        BaseReferences<_$AppDatabase, $ExpensesTable, LocalExpense>,
      ),
      LocalExpense,
      PrefetchHooks Function()
    >;
typedef $$ExpensePhotosTableCreateCompanionBuilder =
    ExpensePhotosCompanion Function({
      required String id,
      required String organisationId,
      required String expenseId,
      required int width,
      required int height,
      required int position,
      Value<String?> uploadedById,
      Value<int> rowid,
    });
typedef $$ExpensePhotosTableUpdateCompanionBuilder =
    ExpensePhotosCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> expenseId,
      Value<int> width,
      Value<int> height,
      Value<int> position,
      Value<String?> uploadedById,
      Value<int> rowid,
    });

class $$ExpensePhotosTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensePhotosTable> {
  $$ExpensePhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensePhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensePhotosTable> {
  $$ExpensePhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expenseId => $composableBuilder(
    column: $table.expenseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensePhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensePhotosTable> {
  $$ExpensePhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expenseId =>
      $composableBuilder(column: $table.expenseId, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => column,
  );
}

class $$ExpensePhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensePhotosTable,
          LocalExpensePhoto,
          $$ExpensePhotosTableFilterComposer,
          $$ExpensePhotosTableOrderingComposer,
          $$ExpensePhotosTableAnnotationComposer,
          $$ExpensePhotosTableCreateCompanionBuilder,
          $$ExpensePhotosTableUpdateCompanionBuilder,
          (
            LocalExpensePhoto,
            BaseReferences<
              _$AppDatabase,
              $ExpensePhotosTable,
              LocalExpensePhoto
            >,
          ),
          LocalExpensePhoto,
          PrefetchHooks Function()
        > {
  $$ExpensePhotosTableTableManager(_$AppDatabase db, $ExpensePhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensePhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensePhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensePhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> expenseId = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> uploadedById = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensePhotosCompanion(
                id: id,
                organisationId: organisationId,
                expenseId: expenseId,
                width: width,
                height: height,
                position: position,
                uploadedById: uploadedById,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String expenseId,
                required int width,
                required int height,
                required int position,
                Value<String?> uploadedById = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExpensePhotosCompanion.insert(
                id: id,
                organisationId: organisationId,
                expenseId: expenseId,
                width: width,
                height: height,
                position: position,
                uploadedById: uploadedById,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensePhotosTable, LocalExpensePhoto>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExpensePhotosTable,
                    LocalExpensePhoto
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensePhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensePhotosTable,
      LocalExpensePhoto,
      $$ExpensePhotosTableFilterComposer,
      $$ExpensePhotosTableOrderingComposer,
      $$ExpensePhotosTableAnnotationComposer,
      $$ExpensePhotosTableCreateCompanionBuilder,
      $$ExpensePhotosTableUpdateCompanionBuilder,
      (
        LocalExpensePhoto,
        BaseReferences<_$AppDatabase, $ExpensePhotosTable, LocalExpensePhoto>,
      ),
      LocalExpensePhoto,
      PrefetchHooks Function()
    >;
typedef $$TasksTableCreateCompanionBuilder = TasksCompanion Function({
  required String id,
  required String organisationId,
  required String buildingId,
  Value<String> buildingName,
  Value<String?> unitId,
  Value<String> unitName,
  required String title,
  Value<String> details,
  required String assigneeId,
  Value<String> assigneeName,
  Value<String?> dueOn,
  Value<bool> photoNeeded,
  required String status,
  Value<String?> createdById,
  Value<String> createdByName,
  required int createdAt,
  Value<int> rowid,
});
typedef $$TasksTableUpdateCompanionBuilder = TasksCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> buildingId,
  Value<String> buildingName,
  Value<String?> unitId,
  Value<String> unitName,
  Value<String> title,
  Value<String> details,
  Value<String> assigneeId,
  Value<String> assigneeName,
  Value<String?> dueOn,
  Value<bool> photoNeeded,
  Value<String> status,
  Value<String?> createdById,
  Value<String> createdByName,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$TasksTableFilterComposer extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get photoNeeded => $composableBuilder(
    column: $table.photoNeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdById => $composableBuilder(
    column: $table.createdById,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TasksTableOrderingComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitId => $composableBuilder(
    column: $table.unitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get details => $composableBuilder(
    column: $table.details,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueOn => $composableBuilder(
    column: $table.dueOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get photoNeeded => $composableBuilder(
    column: $table.photoNeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdById => $composableBuilder(
    column: $table.createdById,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TasksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasksTable> {
  $$TasksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingName => $composableBuilder(
    column: $table.buildingName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitId =>
      $composableBuilder(column: $table.unitId, builder: (column) => column);

  GeneratedColumn<String> get unitName =>
      $composableBuilder(column: $table.unitName, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get details =>
      $composableBuilder(column: $table.details, builder: (column) => column);

  GeneratedColumn<String> get assigneeId => $composableBuilder(
    column: $table.assigneeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueOn =>
      $composableBuilder(column: $table.dueOn, builder: (column) => column);

  GeneratedColumn<bool> get photoNeeded => $composableBuilder(
    column: $table.photoNeeded,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get createdById => $composableBuilder(
    column: $table.createdById,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdByName => $composableBuilder(
    column: $table.createdByName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TasksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasksTable,
          LocalTask,
          $$TasksTableFilterComposer,
          $$TasksTableOrderingComposer,
          $$TasksTableAnnotationComposer,
          $$TasksTableCreateCompanionBuilder,
          $$TasksTableUpdateCompanionBuilder,
          (LocalTask, BaseReferences<_$AppDatabase, $TasksTable, LocalTask>),
          LocalTask,
          PrefetchHooks Function()
        > {
  $$TasksTableTableManager(_$AppDatabase db, $TasksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> buildingId = const Value.absent(),
                Value<String> buildingName = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<String> unitName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> details = const Value.absent(),
                Value<String> assigneeId = const Value.absent(),
                Value<String> assigneeName = const Value.absent(),
                Value<String?> dueOn = const Value.absent(),
                Value<bool> photoNeeded = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> createdById = const Value.absent(),
                Value<String> createdByName = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                buildingName: buildingName,
                unitId: unitId,
                unitName: unitName,
                title: title,
                details: details,
                assigneeId: assigneeId,
                assigneeName: assigneeName,
                dueOn: dueOn,
                photoNeeded: photoNeeded,
                status: status,
                createdById: createdById,
                createdByName: createdByName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String buildingId,
                Value<String> buildingName = const Value.absent(),
                Value<String?> unitId = const Value.absent(),
                Value<String> unitName = const Value.absent(),
                required String title,
                Value<String> details = const Value.absent(),
                required String assigneeId,
                Value<String> assigneeName = const Value.absent(),
                Value<String?> dueOn = const Value.absent(),
                Value<bool> photoNeeded = const Value.absent(),
                required String status,
                Value<String?> createdById = const Value.absent(),
                Value<String> createdByName = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TasksCompanion.insert(
                id: id,
                organisationId: organisationId,
                buildingId: buildingId,
                buildingName: buildingName,
                unitId: unitId,
                unitName: unitName,
                title: title,
                details: details,
                assigneeId: assigneeId,
                assigneeName: assigneeName,
                dueOn: dueOn,
                photoNeeded: photoNeeded,
                status: status,
                createdById: createdById,
                createdByName: createdByName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TasksTable, LocalTask>(table),
                  BaseReferences<_$AppDatabase, $TasksTable, LocalTask>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasksTable,
      LocalTask,
      $$TasksTableFilterComposer,
      $$TasksTableOrderingComposer,
      $$TasksTableAnnotationComposer,
      $$TasksTableCreateCompanionBuilder,
      $$TasksTableUpdateCompanionBuilder,
      (LocalTask, BaseReferences<_$AppDatabase, $TasksTable, LocalTask>),
      LocalTask,
      PrefetchHooks Function()
    >;
typedef $$TaskUpdatesTableCreateCompanionBuilder =
    TaskUpdatesCompanion Function({
      required String id,
      required String organisationId,
      required String taskId,
      required String kind,
      Value<String> note,
      Value<String> changes,
      Value<String> assigneeName,
      Value<String> byName,
      required int createdAt,
      Value<int> rowid,
    });
typedef $$TaskUpdatesTableUpdateCompanionBuilder =
    TaskUpdatesCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> taskId,
      Value<String> kind,
      Value<String> note,
      Value<String> changes,
      Value<String> assigneeName,
      Value<String> byName,
      Value<int> createdAt,
      Value<int> rowid,
    });

class $$TaskUpdatesTableFilterComposer
    extends Composer<_$AppDatabase, $TaskUpdatesTable> {
  $$TaskUpdatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changes => $composableBuilder(
    column: $table.changes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get byName => $composableBuilder(
    column: $table.byName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaskUpdatesTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskUpdatesTable> {
  $$TaskUpdatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changes => $composableBuilder(
    column: $table.changes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get byName => $composableBuilder(
    column: $table.byName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskUpdatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskUpdatesTable> {
  $$TaskUpdatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get changes =>
      $composableBuilder(column: $table.changes, builder: (column) => column);

  GeneratedColumn<String> get assigneeName => $composableBuilder(
    column: $table.assigneeName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get byName =>
      $composableBuilder(column: $table.byName, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$TaskUpdatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskUpdatesTable,
          LocalTaskUpdate,
          $$TaskUpdatesTableFilterComposer,
          $$TaskUpdatesTableOrderingComposer,
          $$TaskUpdatesTableAnnotationComposer,
          $$TaskUpdatesTableCreateCompanionBuilder,
          $$TaskUpdatesTableUpdateCompanionBuilder,
          (
            LocalTaskUpdate,
            BaseReferences<_$AppDatabase, $TaskUpdatesTable, LocalTaskUpdate>,
          ),
          LocalTaskUpdate,
          PrefetchHooks Function()
        > {
  $$TaskUpdatesTableTableManager(_$AppDatabase db, $TaskUpdatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskUpdatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskUpdatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskUpdatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String> changes = const Value.absent(),
                Value<String> assigneeName = const Value.absent(),
                Value<String> byName = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskUpdatesCompanion(
                id: id,
                organisationId: organisationId,
                taskId: taskId,
                kind: kind,
                note: note,
                changes: changes,
                assigneeName: assigneeName,
                byName: byName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String taskId,
                required String kind,
                Value<String> note = const Value.absent(),
                Value<String> changes = const Value.absent(),
                Value<String> assigneeName = const Value.absent(),
                Value<String> byName = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => TaskUpdatesCompanion.insert(
                id: id,
                organisationId: organisationId,
                taskId: taskId,
                kind: kind,
                note: note,
                changes: changes,
                assigneeName: assigneeName,
                byName: byName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskUpdatesTable, LocalTaskUpdate>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TaskUpdatesTable,
                    LocalTaskUpdate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaskUpdatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskUpdatesTable,
      LocalTaskUpdate,
      $$TaskUpdatesTableFilterComposer,
      $$TaskUpdatesTableOrderingComposer,
      $$TaskUpdatesTableAnnotationComposer,
      $$TaskUpdatesTableCreateCompanionBuilder,
      $$TaskUpdatesTableUpdateCompanionBuilder,
      (
        LocalTaskUpdate,
        BaseReferences<_$AppDatabase, $TaskUpdatesTable, LocalTaskUpdate>,
      ),
      LocalTaskUpdate,
      PrefetchHooks Function()
    >;
typedef $$TaskPhotosTableCreateCompanionBuilder = TaskPhotosCompanion Function({
  required String id,
  required String organisationId,
  required String taskId,
  required int width,
  required int height,
  required int position,
  Value<String?> uploadedById,
  Value<int> rowid,
});
typedef $$TaskPhotosTableUpdateCompanionBuilder = TaskPhotosCompanion Function({
  Value<String> id,
  Value<String> organisationId,
  Value<String> taskId,
  Value<int> width,
  Value<int> height,
  Value<int> position,
  Value<String?> uploadedById,
  Value<int> rowid,
});

class $$TaskPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $TaskPhotosTable> {
  $$TaskPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TaskPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $TaskPhotosTable> {
  $$TaskPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taskId => $composableBuilder(
    column: $table.taskId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TaskPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $TaskPhotosTable> {
  $$TaskPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taskId =>
      $composableBuilder(column: $table.taskId, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get uploadedById => $composableBuilder(
    column: $table.uploadedById,
    builder: (column) => column,
  );
}

class $$TaskPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TaskPhotosTable,
          LocalTaskPhoto,
          $$TaskPhotosTableFilterComposer,
          $$TaskPhotosTableOrderingComposer,
          $$TaskPhotosTableAnnotationComposer,
          $$TaskPhotosTableCreateCompanionBuilder,
          $$TaskPhotosTableUpdateCompanionBuilder,
          (
            LocalTaskPhoto,
            BaseReferences<_$AppDatabase, $TaskPhotosTable, LocalTaskPhoto>,
          ),
          LocalTaskPhoto,
          PrefetchHooks Function()
        > {
  $$TaskPhotosTableTableManager(_$AppDatabase db, $TaskPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TaskPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TaskPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TaskPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> taskId = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> uploadedById = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskPhotosCompanion(
                id: id,
                organisationId: organisationId,
                taskId: taskId,
                width: width,
                height: height,
                position: position,
                uploadedById: uploadedById,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String taskId,
                required int width,
                required int height,
                required int position,
                Value<String?> uploadedById = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TaskPhotosCompanion.insert(
                id: id,
                organisationId: organisationId,
                taskId: taskId,
                width: width,
                height: height,
                position: position,
                uploadedById: uploadedById,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TaskPhotosTable, LocalTaskPhoto>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $TaskPhotosTable,
                    LocalTaskPhoto
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TaskPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TaskPhotosTable,
      LocalTaskPhoto,
      $$TaskPhotosTableFilterComposer,
      $$TaskPhotosTableOrderingComposer,
      $$TaskPhotosTableAnnotationComposer,
      $$TaskPhotosTableCreateCompanionBuilder,
      $$TaskPhotosTableUpdateCompanionBuilder,
      (
        LocalTaskPhoto,
        BaseReferences<_$AppDatabase, $TaskPhotosTable, LocalTaskPhoto>,
      ),
      LocalTaskPhoto,
      PrefetchHooks Function()
    >;
typedef $$BuildingAssignmentsTableCreateCompanionBuilder =
    BuildingAssignmentsCompanion Function({
      required String id,
      required String organisationId,
      required String membershipId,
      required String buildingId,
      Value<int> rowid,
    });
typedef $$BuildingAssignmentsTableUpdateCompanionBuilder =
    BuildingAssignmentsCompanion Function({
      Value<String> id,
      Value<String> organisationId,
      Value<String> membershipId,
      Value<String> buildingId,
      Value<int> rowid,
    });

class $$BuildingAssignmentsTableFilterComposer
    extends Composer<_$AppDatabase, $BuildingAssignmentsTable> {
  $$BuildingAssignmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BuildingAssignmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $BuildingAssignmentsTable> {
  $$BuildingAssignmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BuildingAssignmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BuildingAssignmentsTable> {
  $$BuildingAssignmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get buildingId => $composableBuilder(
    column: $table.buildingId,
    builder: (column) => column,
  );
}

class $$BuildingAssignmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BuildingAssignmentsTable,
          LocalBuildingAssignment,
          $$BuildingAssignmentsTableFilterComposer,
          $$BuildingAssignmentsTableOrderingComposer,
          $$BuildingAssignmentsTableAnnotationComposer,
          $$BuildingAssignmentsTableCreateCompanionBuilder,
          $$BuildingAssignmentsTableUpdateCompanionBuilder,
          (
            LocalBuildingAssignment,
            BaseReferences<
              _$AppDatabase,
              $BuildingAssignmentsTable,
              LocalBuildingAssignment
            >,
          ),
          LocalBuildingAssignment,
          PrefetchHooks Function()
        > {
  $$BuildingAssignmentsTableTableManager(
    _$AppDatabase db,
    $BuildingAssignmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BuildingAssignmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BuildingAssignmentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BuildingAssignmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> organisationId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String> buildingId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BuildingAssignmentsCompanion(
                id: id,
                organisationId: organisationId,
                membershipId: membershipId,
                buildingId: buildingId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String organisationId,
                required String membershipId,
                required String buildingId,
                Value<int> rowid = const Value.absent(),
              }) => BuildingAssignmentsCompanion.insert(
                id: id,
                organisationId: organisationId,
                membershipId: membershipId,
                buildingId: buildingId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $BuildingAssignmentsTable,
                    LocalBuildingAssignment
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BuildingAssignmentsTable,
                    LocalBuildingAssignment
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BuildingAssignmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BuildingAssignmentsTable,
      LocalBuildingAssignment,
      $$BuildingAssignmentsTableFilterComposer,
      $$BuildingAssignmentsTableOrderingComposer,
      $$BuildingAssignmentsTableAnnotationComposer,
      $$BuildingAssignmentsTableCreateCompanionBuilder,
      $$BuildingAssignmentsTableUpdateCompanionBuilder,
      (
        LocalBuildingAssignment,
        BaseReferences<
          _$AppDatabase,
          $BuildingAssignmentsTable,
          LocalBuildingAssignment
        >,
      ),
      LocalBuildingAssignment,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> sequence,
  required String changeId,
  required String entity,
  required String operation,
  required String recordId,
  Value<String?> organisationId,
  required String fields,
  required int editedAt,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> sequence,
  Value<String> changeId,
  Value<String> entity,
  Value<String> operation,
  Value<String> recordId,
  Value<String?> organisationId,
  Value<String> fields,
  Value<int> editedAt,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get changeId =>
      $composableBuilder(column: $table.changeId, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => column);

  GeneratedColumn<int> get editedAt =>
      $composableBuilder(column: $table.editedAt, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          QueuedChange,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            QueuedChange,
            BaseReferences<_$AppDatabase, $OutboxTable, QueuedChange>,
          ),
          QueuedChange,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sequence = const Value.absent(),
                Value<String> changeId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String?> organisationId = const Value.absent(),
                Value<String> fields = const Value.absent(),
                Value<int> editedAt = const Value.absent(),
              }) => OutboxCompanion(
                sequence: sequence,
                changeId: changeId,
                entity: entity,
                operation: operation,
                recordId: recordId,
                organisationId: organisationId,
                fields: fields,
                editedAt: editedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> sequence = const Value.absent(),
                required String changeId,
                required String entity,
                required String operation,
                required String recordId,
                Value<String?> organisationId = const Value.absent(),
                required String fields,
                required int editedAt,
              }) => OutboxCompanion.insert(
                sequence: sequence,
                changeId: changeId,
                entity: entity,
                operation: operation,
                recordId: recordId,
                organisationId: organisationId,
                fields: fields,
                editedAt: editedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, QueuedChange>(table),
                  BaseReferences<_$AppDatabase, $OutboxTable, QueuedChange>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      QueuedChange,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (QueuedChange, BaseReferences<_$AppDatabase, $OutboxTable, QueuedChange>),
      QueuedChange,
      PrefetchHooks Function()
    >;
typedef $$ParkedChangesTableCreateCompanionBuilder =
    ParkedChangesCompanion Function({
      Value<int> sequence,
      required String accountId,
      required String changeId,
      required String entity,
      required String operation,
      required String recordId,
      Value<String?> organisationId,
      required String fields,
      required int editedAt,
    });
typedef $$ParkedChangesTableUpdateCompanionBuilder =
    ParkedChangesCompanion Function({
      Value<int> sequence,
      Value<String> accountId,
      Value<String> changeId,
      Value<String> entity,
      Value<String> operation,
      Value<String> recordId,
      Value<String?> organisationId,
      Value<String> fields,
      Value<int> editedAt,
    });

class $$ParkedChangesTableFilterComposer
    extends Composer<_$AppDatabase, $ParkedChangesTable> {
  $$ParkedChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ParkedChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $ParkedChangesTable> {
  $$ParkedChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountId => $composableBuilder(
    column: $table.accountId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get changeId => $composableBuilder(
    column: $table.changeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get editedAt => $composableBuilder(
    column: $table.editedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ParkedChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ParkedChangesTable> {
  $$ParkedChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<String> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<String> get changeId =>
      $composableBuilder(column: $table.changeId, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get organisationId => $composableBuilder(
    column: $table.organisationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => column);

  GeneratedColumn<int> get editedAt =>
      $composableBuilder(column: $table.editedAt, builder: (column) => column);
}

class $$ParkedChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ParkedChangesTable,
          ParkedChange,
          $$ParkedChangesTableFilterComposer,
          $$ParkedChangesTableOrderingComposer,
          $$ParkedChangesTableAnnotationComposer,
          $$ParkedChangesTableCreateCompanionBuilder,
          $$ParkedChangesTableUpdateCompanionBuilder,
          (
            ParkedChange,
            BaseReferences<_$AppDatabase, $ParkedChangesTable, ParkedChange>,
          ),
          ParkedChange,
          PrefetchHooks Function()
        > {
  $$ParkedChangesTableTableManager(_$AppDatabase db, $ParkedChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ParkedChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ParkedChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ParkedChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> sequence = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String> changeId = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<String?> organisationId = const Value.absent(),
                Value<String> fields = const Value.absent(),
                Value<int> editedAt = const Value.absent(),
              }) => ParkedChangesCompanion(
                sequence: sequence,
                accountId: accountId,
                changeId: changeId,
                entity: entity,
                operation: operation,
                recordId: recordId,
                organisationId: organisationId,
                fields: fields,
                editedAt: editedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> sequence = const Value.absent(),
                required String accountId,
                required String changeId,
                required String entity,
                required String operation,
                required String recordId,
                Value<String?> organisationId = const Value.absent(),
                required String fields,
                required int editedAt,
              }) => ParkedChangesCompanion.insert(
                sequence: sequence,
                accountId: accountId,
                changeId: changeId,
                entity: entity,
                operation: operation,
                recordId: recordId,
                organisationId: organisationId,
                fields: fields,
                editedAt: editedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ParkedChangesTable, ParkedChange>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ParkedChangesTable,
                    ParkedChange
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ParkedChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ParkedChangesTable,
      ParkedChange,
      $$ParkedChangesTableFilterComposer,
      $$ParkedChangesTableOrderingComposer,
      $$ParkedChangesTableAnnotationComposer,
      $$ParkedChangesTableCreateCompanionBuilder,
      $$ParkedChangesTableUpdateCompanionBuilder,
      (
        ParkedChange,
        BaseReferences<_$AppDatabase, $ParkedChangesTable, ParkedChange>,
      ),
      ParkedChange,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CountriesTableTableManager get countries =>
      $$CountriesTableTableManager(_db, _db.countries);
  $$OrganisationsTableTableManager get organisations =>
      $$OrganisationsTableTableManager(_db, _db.organisations);
  $$MembershipsTableTableManager get memberships =>
      $$MembershipsTableTableManager(_db, _db.memberships);
  $$BuildingsTableTableManager get buildings =>
      $$BuildingsTableTableManager(_db, _db.buildings);
  $$FloorsTableTableManager get floors =>
      $$FloorsTableTableManager(_db, _db.floors);
  $$UnitsTableTableManager get units =>
      $$UnitsTableTableManager(_db, _db.units);
  $$PropertyPhotosTableTableManager get propertyPhotos =>
      $$PropertyPhotosTableTableManager(_db, _db.propertyPhotos);
  $$ReplacedIdsTableTableManager get replacedIds =>
      $$ReplacedIdsTableTableManager(_db, _db.replacedIds);
  $$TenantsTableTableManager get tenants =>
      $$TenantsTableTableManager(_db, _db.tenants);
  $$LeasesTableTableManager get leases =>
      $$LeasesTableTableManager(_db, _db.leases);
  $$DepositEntriesTableTableManager get depositEntries =>
      $$DepositEntriesTableTableManager(_db, _db.depositEntries);
  $$LeaseDocumentsTableTableManager get leaseDocuments =>
      $$LeaseDocumentsTableTableManager(_db, _db.leaseDocuments);
  $$InvoicesTableTableManager get invoices =>
      $$InvoicesTableTableManager(_db, _db.invoices);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$ReceiptsTableTableManager get receipts =>
      $$ReceiptsTableTableManager(_db, _db.receipts);
  $$ReversalsTableTableManager get reversals =>
      $$ReversalsTableTableManager(_db, _db.reversals);
  $$NotificationsTableTableManager get notifications =>
      $$NotificationsTableTableManager(_db, _db.notifications);
  $$RepairRequestsTableTableManager get repairRequests =>
      $$RepairRequestsTableTableManager(_db, _db.repairRequests);
  $$RepairUpdatesTableTableManager get repairUpdates =>
      $$RepairUpdatesTableTableManager(_db, _db.repairUpdates);
  $$RepairPhotosTableTableManager get repairPhotos =>
      $$RepairPhotosTableTableManager(_db, _db.repairPhotos);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$ExpensePhotosTableTableManager get expensePhotos =>
      $$ExpensePhotosTableTableManager(_db, _db.expensePhotos);
  $$TasksTableTableManager get tasks =>
      $$TasksTableTableManager(_db, _db.tasks);
  $$TaskUpdatesTableTableManager get taskUpdates =>
      $$TaskUpdatesTableTableManager(_db, _db.taskUpdates);
  $$TaskPhotosTableTableManager get taskPhotos =>
      $$TaskPhotosTableTableManager(_db, _db.taskPhotos);
  $$BuildingAssignmentsTableTableManager get buildingAssignments =>
      $$BuildingAssignmentsTableTableManager(_db, _db.buildingAssignments);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$ParkedChangesTableTableManager get parkedChanges =>
      $$ParkedChangesTableTableManager(_db, _db.parkedChanges);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
