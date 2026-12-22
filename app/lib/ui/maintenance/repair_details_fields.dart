import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/repair_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/repair_badges.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';

// Long enough for a clear description; the server keeps up to 2000.
const _maxDescription = 2000;
const _maxVisitTimes = 200;

/// The details of a repair being reported or changed, kept between builds by
/// the form that shows them.
class RepairDetailsDraft {
  new([RepairDetails? details])
    : category = details?.category,
      urgency = details?.urgency ?? RepairUrgency.normal,
      description = TextEditingController(text: details?.description),
      mayEnter = details?.mayEnter ?? false,
      visitTimes = TextEditingController(text: details?.visitTimes);

  RepairCategory? category;
  RepairUrgency urgency;
  final TextEditingController description;
  bool mayEnter;
  final TextEditingController visitTimes;

  RepairDetails get details => (
    category: category!,
    urgency: urgency,
    description: description.text,
    mayEnter: mayEnter,
    visitTimes: visitTimes.text,
  );

  void dispose() {
    description.dispose();
    visitTimes.dispose();
  }
}

/// What it is about, how urgent, what is wrong and how to get in. [mine] when
/// the tenant describes their own home.
List<Widget> repairDetailsFields(
  AppLocalizations texts,
  RepairDetailsDraft draft, {
  required VoidCallback onChanged,
  required bool mine,
}) => [
  DropdownButtonFormField<RepairCategory>(
    initialValue: draft.category,
    isExpanded: true,
    decoration: InputDecoration(labelText: texts.repairFieldCategory),
    items: [
      for (final category in RepairCategory.values)
        DropdownMenuItem(
          value: category,
          child: Text(repairCategoryLabel(texts, category)),
        ),
    ],
    onChanged: (category) {
      draft.category = category;
      onChanged();
    },
    validator: (category) => category == null ? texts.fieldRequired : null,
  ),
  ChoiceChipsField<RepairUrgency>(
    label: texts.repairFieldUrgency,
    options: [
      for (final urgency in RepairUrgency.values)
        ChipOption(value: urgency, label: repairUrgencyLabel(texts, urgency)),
    ],
    selected: draft.urgency,
    onSelected: (urgency) {
      draft.urgency = urgency;
      onChanged();
    },
  ),
  Text(repairUrgencyHint(texts, draft.urgency)),
  TextFormField(
    controller: draft.description,
    minLines: 3,
    maxLines: null,
    maxLength: _maxDescription,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      labelText: texts.repairFieldDescription,
      hintText: texts.repairFieldDescriptionHint,
      alignLabelWithHint: true,
    ),
    validator: (value) =>
        (value ?? '').trim().isEmpty ? texts.repairDescriptionNeeded : null,
  ),
  SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(
      mine ? texts.repairFieldMayEnterMine : texts.repairFieldMayEnter,
    ),
    value: draft.mayEnter,
    onChanged: (value) {
      draft.mayEnter = value;
      onChanged();
    },
  ),
  TextFormField(
    controller: draft.visitTimes,
    maxLength: _maxVisitTimes,
    textCapitalization: TextCapitalization.sentences,
    decoration: InputDecoration(
      labelText: texts.repairFieldVisitTimes,
      hintText: texts.repairFieldVisitTimesHint,
    ),
  ),
];
