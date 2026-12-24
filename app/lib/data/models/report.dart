import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/services/sync_api.dart';

/// The days a report or statement covers, both included.
typedef ReportPeriod = ({DateTime start, DateTime end});

/// Longest period the server reports on (backend reports.periods.LONGEST).
const maxReportDays = 366;

/// The periods offered first; [choose] is any other one, up to a year.
enum PeriodPreset {
  thisMonth,
  lastMonth,
  lastThreeMonths,
  thisYear,
  choose;

  /// The days this preset covers on [today]; none for [choose].
  ReportPeriod? on(DateTime today) => switch (this) {
    thisMonth => (
      start: DateTime(today.year, today.month),
      end: DateTime(today.year, today.month + 1, 0),
    ),
    lastMonth => (
      start: DateTime(today.year, today.month - 1),
      end: DateTime(today.year, today.month, 0),
    ),
    lastThreeMonths => (
      start: DateTime(today.year, today.month - 2),
      end: DateTime(today.year, today.month + 1, 0),
    ),
    thisYear => (
      start: DateTime(today.year),
      end: DateTime(today.year, 12, 31),
    ),
    choose => null,
  };
}

/// The query of a report or statement: its days and, when given, its building.
Map<String, String> reportQuery(ReportPeriod period, String? buildingId) => {
  'from': dateText(period.start),
  'to': dateText(period.end),
  'building': ?buildingId,
};

/// An amount and what it is, such as ("rent", RWF 150,000).
typedef NamedAmount = ({String name, Money amount});

/// What was charged, received and paid out over a period, summed by the
/// server from its ledger (backend reports.views.IncomeExpensesView).
class IncomeExpensesReport {
  const new({
    required this.charged,
    required this.chargedTotal,
    required this.received,
    required this.paidOut,
    required this.paidOutTotal,
    required this.net,
  });

  factory fromJson(Json json) {
    List<NamedAmount> amounts(String key) => [
      for (final row in (json[key]! as List).cast<Json>())
        (name: row['name']! as String, amount: Money.fromApi(row['amount'])!),
    ];
    Money money(String key) => Money.fromApi(json[key])!;
    return IncomeExpensesReport(
      charged: amounts('charged'),
      chargedTotal: money('charged_total'),
      received: money('received'),
      paidOut: amounts('paid_out'),
      paidOutTotal: money('paid_out_total'),
      net: money('net'),
    );
  }

  /// By kind of charge (rent, service_charge... deposit_deductions).
  final List<NamedAmount> charged;
  final Money chargedTotal;
  final Money received;

  /// By expense category value.
  final List<NamedAmount> paidOut;
  final Money paidOutTotal;

  /// Money received less money paid out.
  final Money net;
}
