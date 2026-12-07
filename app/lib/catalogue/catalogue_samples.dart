import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/dashboard_template.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/templates/settings_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/core/ui/secondary_button.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/core/ui/stat_card.dart';

// Sample content for the catalogue and the screenshot tests. The data is made
// up and stays in English; the components' own texts follow the language.

const List<(String, String, RentStatus)> _units = [
  ('Unit A1', 'Jean Uwimana', RentStatus.paid),
  ('Unit A2', 'Aline Mukamana', RentStatus.partial),
  ('Unit B3', 'Eric Habimana', RentStatus.late),
  ('Unit B4', '-', RentStatus.vacant),
  ('Shop 1', 'Kigali Fresh Ltd', RentStatus.paid),
];

Widget _unitTile(int index) {
  final (unit, tenant, status) = _units[index];
  return ListTile(
    title: Text(unit),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: Spacing.xs),
      child: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(tenant),
          RentStatusBadge(status: status),
        ],
      ),
    ),
    trailing: const Icon(Icons.chevron_right),
  );
}

Widget _rentCollectedCard() => const StatCard(
  label: 'December rent collected · 79%',
  value: 'RWF 2,450,000',
  progress: 0.79,
  footer: Wrap(
    spacing: Spacing.sm,
    runSpacing: Spacing.sm,
    children: [
      RentStatusBadge(status: RentStatus.paid, count: 11),
      RentStatusBadge(status: RentStatus.partial, count: 2),
      RentStatusBadge(status: RentStatus.late, count: 2),
      RentStatusBadge(status: RentStatus.vacant, count: 1),
    ],
  ),
);

Widget sampleListTemplate() => ListTemplate(
  title: 'Units',
  itemCount: _units.length,
  itemBuilder: (context, index) => _unitTile(index),
  header: const TextField(
    decoration: InputDecoration(
      prefixIcon: Icon(Icons.search),
      hintText: 'Search units',
    ),
  ),
  detail: sampleDetailTemplate(),
);

Widget sampleDetailTemplate() => DetailTemplate(
  title: 'Unit B3',
  header: const Wrap(
    spacing: Spacing.md,
    runSpacing: Spacing.sm,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text('Eric Habimana · RWF 150,000 a month'),
      RentStatusBadge(status: RentStatus.late),
    ],
  ),
  sections: [
    _rentCollectedCard(),
    const Card(
      child: Column(
        children: [
          SectionHeader('Lease'),
          ListTile(title: Text('Start'), trailing: Text('01/02/2026')),
          ListTile(title: Text('Deposit'), trailing: Text('RWF 300,000')),
        ],
      ),
    ),
    const StatCard(label: 'Balance due', value: 'RWF 150,000'),
  ],
);

Widget sampleFormTemplate() => FormTemplate(
  title: 'Record payment',
  fields: [
    const TextField(
      decoration: InputDecoration(labelText: 'Amount received (RWF)'),
    ),
    DateField(label: 'Payment date', onChanged: (_) {}),
    const TextField(
      decoration: InputDecoration(labelText: 'Note'),
      maxLines: 3,
    ),
  ],
  primaryAction: FilledButton(
    onPressed: () {},
    child: const Text('Record payment'),
  ),
  secondaryAction: OutlinedButton(onPressed: () {}, child: const Text('Back')),
);

Widget sampleDashboardTemplate() => DashboardTemplate(
  title: 'Home',
  cards: [
    _rentCollectedCard(),
    const StatCard(label: 'Expected this month', value: 'RWF 3,100,000'),
    const StatCard(label: 'Arrears', value: 'RWF 450,000'),
    const StatCard(label: 'Occupancy', value: '15 of 16', progress: 0.94),
  ],
  sections: [
    Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        FilledButton(onPressed: () {}, child: const Text('Record payment')),
        SecondaryButton(onPressed: () {}, child: const Text('Send reminder')),
      ],
    ),
  ],
);

Widget sampleSettingsTemplate() => SettingsTemplate(
  title: 'Settings',
  children: [
    const SectionHeader('Notifications'),
    SwitchListTile(
      value: true,
      onChanged: (_) {},
      title: const Text('Rent reminders'),
    ),
    SwitchListTile(
      value: false,
      onChanged: (_) {},
      title: const Text('Weekly summary'),
    ),
    const Divider(),
    const SectionHeader('Account'),
    const ListTile(title: Text('Phone'), subtitle: Text('+250 788 000 000')),
  ],
);

/// Every page template with its sample content, by name.
final Map<String, Widget Function()> templateSamples = {
  'List': sampleListTemplate,
  'Detail': sampleDetailTemplate,
  'Form': sampleFormTemplate,
  'Dashboard': sampleDashboardTemplate,
  'Settings': sampleSettingsTemplate,
};
