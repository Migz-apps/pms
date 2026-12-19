import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/import_draft.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/unit_type.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Values for the rows whose document does not give them, such as a
/// register kept for one building without a building column.
class ImportDefaultsCard extends StatelessWidget {
  const new({
    required this.defaults,
    required this.buildings,
    required this.onChanged,
    super.key,
  });

  final ImportDefaults defaults;
  final List<LocalBuilding> buildings;
  final ValueChanged<ImportDefaults> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    Widget dropdown<T>({
      required String label,
      required T? value,
      required String noneLabel,
      required Map<T, String> options,
      required ImportDefaults Function(T?) changed,
    }) => DropdownButtonFormField<T?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem(child: Text(noneLabel)),
        for (final MapEntry(key: option, value: text) in options.entries)
          DropdownMenuItem(value: option, child: Text(text)),
      ],
      onChanged: (option) => onChanged(changed(option)),
    );

    final d = defaults;
    return SectionCard(
      title: texts.importDefaultsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          dropdown<String>(
            label: texts.importDefaultBuilding,
            value: defaults.buildingId,
            noneLabel: texts.importBuildingFromDocument,
            options: {
              for (final building in buildings)
                if (!building.archived) building.id: building.name,
            },
            changed: (id) => ImportDefaults(
              buildingId: id,
              unitType: d.unitType,
              rentPeriodMonths: d.rentPeriodMonths,
              dueDay: d.dueDay,
            ),
          ),
          const SizedBox(height: Spacing.md),
          dropdown<UnitType>(
            label: texts.unitType,
            value: defaults.unitType,
            noneLabel: texts.importNoDefault,
            options: {
              for (final type in UnitType.values)
                type: unitTypeLabel(texts, type),
            },
            changed: (type) => ImportDefaults(
              buildingId: d.buildingId,
              unitType: type,
              rentPeriodMonths: d.rentPeriodMonths,
              dueDay: d.dueDay,
            ),
          ),
          const SizedBox(height: Spacing.md),
          dropdown<int>(
            label: texts.importFieldRentPeriod,
            value: defaults.rentPeriodMonths,
            noneLabel: texts.importNoDefault,
            options: {
              for (final period in RentPeriod.values)
                period.months: rentPeriodLabel(texts, period),
            },
            changed: (months) => ImportDefaults(
              buildingId: d.buildingId,
              unitType: d.unitType,
              rentPeriodMonths: months,
              dueDay: d.dueDay,
            ),
          ),
          const SizedBox(height: Spacing.md),
          dropdown<int>(
            label: texts.leaseDueDay,
            value: defaults.dueDay,
            noneLabel: texts.importNoDefault,
            options: {
              for (var day = 1; day <= lastDueDay; day++)
                day: texts.dueDayValue(day),
            },
            changed: (day) => ImportDefaults(
              buildingId: d.buildingId,
              unitType: d.unitType,
              rentPeriodMonths: d.rentPeriodMonths,
              dueDay: day,
            ),
          ),
        ],
      ),
    );
  }
}
