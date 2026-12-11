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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    organisationId,
    userId,
    phone,
    email,
    fullName,
    role,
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
  const LocalMembership({
    required this.id,
    required this.organisationId,
    this.userId,
    this.phone,
    this.email,
    required this.fullName,
    required this.role,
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
  }) => LocalMembership(
    id: id ?? this.id,
    organisationId: organisationId ?? this.organisationId,
    userId: userId.present ? userId.value : this.userId,
    phone: phone.present ? phone.value : this.phone,
    email: email.present ? email.value : this.email,
    fullName: fullName ?? this.fullName,
    role: role ?? this.role,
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
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, organisationId, userId, phone, email, fullName, role);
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
          other.role == this.role);
}

class MembershipsCompanion extends UpdateCompanion<LocalMembership> {
  final Value<String> id;
  final Value<String> organisationId;
  final Value<String?> userId;
  final Value<String?> phone;
  final Value<String?> email;
  final Value<String> fullName;
  final Value<String> role;
  final Value<int> rowid;
  const MembershipsCompanion({
    this.id = const Value.absent(),
    this.organisationId = const Value.absent(),
    this.userId = const Value.absent(),
    this.phone = const Value.absent(),
    this.email = const Value.absent(),
    this.fullName = const Value.absent(),
    this.role = const Value.absent(),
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
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion(
                id: id,
                organisationId: organisationId,
                userId: userId,
                phone: phone,
                email: email,
                fullName: fullName,
                role: role,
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
                Value<int> rowid = const Value.absent(),
              }) => MembershipsCompanion.insert(
                id: id,
                organisationId: organisationId,
                userId: userId,
                phone: phone,
                email: email,
                fullName: fullName,
                role: role,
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
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$ParkedChangesTableTableManager get parkedChanges =>
      $$ParkedChangesTableTableManager(_db, _db.parkedChanges);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
