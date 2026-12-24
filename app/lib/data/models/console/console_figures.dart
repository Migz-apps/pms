import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/money.dart';

/// What the platform holds now (backend console.figures.current_figures).
class PlatformFigures {
  const new({
    required this.accounts,
    required this.landlords,
    required this.organisations,
    required this.buildings,
    required this.units,
    required this.unitsLet,
    required this.tenants,
    required this.active1d,
    required this.active7d,
    required this.active30d,
  });

  factory fromJson(Json json) => PlatformFigures(
    accounts: json['accounts'] as int,
    landlords: json['landlords'] as int,
    organisations: json['organisations'] as int,
    buildings: json['buildings'] as int,
    units: json['units'] as int,
    unitsLet: json['units_let'] as int,
    tenants: json['tenants'] as int,
    active1d: json['active_1d'] as int,
    active7d: json['active_7d'] as int,
    active30d: json['active_30d'] as int,
  );

  final int accounts;
  final int landlords;
  final int organisations;
  final int buildings;
  final int units;
  final int unitsLet;
  final int tenants;
  final int active1d;
  final int active7d;
  final int active30d;
}

/// One month of growth: what was added, and who was active (none before the
/// daily counts began).
class GrowthMonth {
  const new({
    required this.month,
    required this.signUps,
    required this.organisations,
    required this.buildings,
    required this.units,
    required this.activePeople,
  });

  factory fromJson(Json json) => GrowthMonth(
    month: DateTime.parse('${json['month']}-01'),
    signUps: json['sign_ups'] as int,
    organisations: json['organisations'] as int,
    buildings: json['buildings'] as int,
    units: json['units'] as int,
    activePeople: json['active_people'] as int?,
  );

  final DateTime month;
  final int signUps;
  final int organisations;
  final int buildings;
  final int units;
  final int? activePeople;
}

class Overview {
  const new({required this.now, required this.months});

  factory fromJson(Json json) => Overview(
    now: PlatformFigures.fromJson(json['now'] as Json),
    months: [
      for (final month in (json['months'] as List<dynamic>).cast<Json>())
        GrowthMonth.fromJson(month),
    ],
  );

  final PlatformFigures now;
  final List<GrowthMonth> months;
}

/// Rent recorded in one currency over a month, less reversed payments.
class CurrencyTotal {
  const new({
    required this.total,
    required this.payments,
    required this.byMethod,
  });

  factory fromJson(Json json) => CurrencyTotal(
    total: Money.fromApi(json['total'])!,
    payments: json['payments'] as int,
    byMethod: {
      for (final MapEntry(:key, :value) in (json['by_method'] as Json).entries)
        key: Money.fromApi(value)!,
    },
  );

  final Money total;
  final int payments;

  /// "cash", "bank" or "mobile_money", each with its total.
  final Map<String, Money> byMethod;
}

class EarningsMonth {
  const new({
    required this.month,
    required this.landlordsRecording,
    required this.currencies,
  });

  factory fromJson(Json json) => EarningsMonth(
    month: DateTime.parse('${json['month']}-01'),
    landlordsRecording: json['landlords_recording'] as int,
    currencies: [
      for (final total in (json['currencies'] as List<dynamic>).cast<Json>())
        CurrencyTotal.fromJson(total),
    ],
  );

  final DateTime month;
  final int landlordsRecording;
  final List<CurrencyTotal> currencies;
}

/// Platform fees and subscriptions start with online payments (roadmap
/// Later); until then, the rent recorded through the platform.
class Earnings {
  const new({required this.inAppPayments, required this.months});

  factory fromJson(Json json) => Earnings(
    inAppPayments: json['in_app_payments'] as int,
    months: [
      for (final month in (json['months'] as List<dynamic>).cast<Json>())
        EarningsMonth.fromJson(month),
    ],
  );

  final int inAppPayments;
  final List<EarningsMonth> months;
}

/// Devices using one app version in a week's count; an empty platform means
/// devices that never said their version.
class VersionCount {
  const new({
    required this.platform,
    required this.version,
    required this.build,
    required this.devices,
  });

  factory fromJson(Json json) => VersionCount(
    platform: json['platform'] as String,
    version: json['version'] as String,
    build: json['build'] as int?,
    devices: json['devices'] as int,
  );

  final String platform;
  final String version;
  final int? build;
  final int devices;
}

class VersionWeek {
  const new({required this.week, required this.counts});

  factory fromJson(Json json) => VersionWeek(
    week: dayOf(json['week'])!,
    counts: [
      for (final count in (json['counts'] as List<dynamic>).cast<Json>())
        VersionCount.fromJson(count),
    ],
  );

  /// The Monday of the week counted.
  final DateTime week;
  final List<VersionCount> counts;
}

/// The oldest build still allowed on a platform.
class MinimumVersion {
  const new({
    required this.build,
    required this.version,
    required this.setAt,
    required this.setBy,
  });

  factory fromJson(Json json) => MinimumVersion(
    build: json['build'] as int,
    version: json['version'] as String,
    setAt: momentOf(json['set_at'])!,
    setBy: json['set_by'] as String?,
  );

  final int build;
  final String version;
  final DateTime setAt;
  final String? setBy;
}

class AppVersions {
  const new({
    required this.history,
    required this.minimums,
    required this.newestBuilds,
  });

  factory fromJson(Json json) => AppVersions(
    history: [
      for (final week in (json['history'] as List<dynamic>).cast<Json>())
        VersionWeek.fromJson(week),
    ],
    minimums: {
      for (final MapEntry(:key, :value) in (json['minimums'] as Json).entries)
        key: value == null ? null : MinimumVersion.fromJson(value as Json),
    },
    newestBuilds: (json['newest_builds'] as Json).cast<String, int>(),
  );

  /// Weekly counts, oldest first; the last is the latest.
  final List<VersionWeek> history;

  /// Per platform ("android", "ios"); null when none is set.
  final Map<String, MinimumVersion?> minimums;

  /// The newest build any device reported, per platform.
  final Map<String, int> newestBuilds;
}
