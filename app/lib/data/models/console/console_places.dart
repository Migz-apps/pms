import 'package:pms/data/models/account.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_support.dart';
import 'package:pms/data/models/money.dart';

/// A record the platform team may undo after the owner's 7 days: an expense
/// or a deposit entry.
class ReversibleRow {
  const new({
    required this.id,
    required this.label,
    required this.amount,
    required this.day,
    required this.reversal,
  });

  final String id;

  /// What it is: an expense's category, a deposit entry's kind.
  final String label;
  final Money amount;
  final DateTime day;
  final ReversalInfo? reversal;
}

class BuildingPage {
  const new({
    required this.summary,
    required this.landmark,
    required this.units,
    required this.unitsLet,
    required this.managers,
    required this.expenses,
  });

  factory fromJson(Json json) => BuildingPage(
    summary: BuildingSummary.fromJson(json),
    landmark: json['landmark'] as String,
    units: json['units'] as int,
    unitsLet: json['units_let'] as int,
    managers: [
      for (final row in (json['managers'] as List<dynamic>).cast<Json>())
        (person: PersonRef.fromJson(row), role: row['role'] as String),
    ],
    expenses: [
      for (final row in (json['expenses'] as List<dynamic>).cast<Json>())
        ReversibleRow(
          id: row['id'] as String,
          label: [row['category'], ?row['unit']].join(' · '),
          amount: Money.fromApi(row['amount'])!,
          day: dayOf(row['paid_on'])!,
          reversal: ReversalInfo.fromJson(row['reversal']),
        ),
    ],
  );

  final BuildingSummary summary;
  final String landmark;
  final int units;
  final int unitsLet;
  final List<({PersonRef person, String role})> managers;

  /// The latest, newest first.
  final List<ReversibleRow> expenses;
}

class LeasePage {
  const new({
    required this.summary,
    required this.organisation,
    required this.rent,
    required this.rentPeriodMonths,
    required this.endDate,
    required this.depositEntries,
  });

  factory fromJson(Json json) => LeasePage(
    summary: LeaseSummary.fromJson(json),
    organisation: OrganisationRef.fromJson(json['organisation'] as Json),
    rent: Money.fromApi(json['rent'])!,
    rentPeriodMonths: json['rent_period_months'] as int,
    endDate: dayOf(json['end_date']),
    depositEntries: [
      for (final row in (json['deposit_entries'] as List<dynamic>).cast<Json>())
        ReversibleRow(
          id: row['id'] as String,
          label: row['kind'] as String,
          amount: Money.fromApi(row['amount'])!,
          day: dayOf(row['entry_date'])!,
          reversal: ReversalInfo.fromJson(row['reversal']),
        ),
    ],
  );

  final LeaseSummary summary;
  final OrganisationRef organisation;
  final Money rent;
  final int rentPeriodMonths;
  final DateTime? endDate;
  final List<ReversibleRow> depositEntries;
}
