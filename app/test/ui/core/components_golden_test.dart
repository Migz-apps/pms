import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/core/ui/secondary_button.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/core/ui/stat_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';

import 'golden_screen.dart';

const _sheetSize = Size(390, 1000);

Widget _sheet() => Scaffold(
  body: ListView(
    padding: const EdgeInsets.all(Spacing.lg),
    children: [
      Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          FilledButton(onPressed: () {}, child: const Text('Record payment')),
          SecondaryButton(onPressed: () {}, child: const Text('Remind')),
          OutlinedButton(onPressed: () {}, child: const Text('Cancel')),
          TextButton(onPressed: () {}, child: const Text('Details')),
          const FilledButton(onPressed: null, child: Text('Disabled')),
        ],
      ),
      const SizedBox(height: Spacing.lg),
      const TextField(
        decoration: InputDecoration(labelText: 'Amount received (RWF)'),
      ),
      const SizedBox(height: Spacing.lg),
      DateField(label: 'Payment date', onChanged: (_) {}),
      const SizedBox(height: Spacing.lg),
      Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        children: [
          for (final status in RentStatus.values)
            RentStatusBadge(status: status),
          const StatusBadge(label: 'Info', tone: StatusTone.info),
        ],
      ),
      const SizedBox(height: Spacing.lg),
      const StatCard(
        label: 'December rent collected',
        value: 'RWF 2,450,000',
        progress: 0.79,
      ),
      const SectionHeader('Buildings'),
      const ListTile(
        leading: Icon(Icons.apartment_outlined),
        title: Text('Kimironko Heights'),
        subtitle: Text('12 units'),
        trailing: Icon(Icons.chevron_right),
      ),
      const SizedBox(
        height: 220,
        child: EmptyState(
          icon: Icons.people_outline,
          title: 'No tenants yet',
          message: 'Invite your first tenant.',
        ),
      ),
    ],
  ),
);

// Fails when a component's look changes. After an intended change,
// regenerate with `flutter test --update-goldens` and review the new images.
void main() {
  unawaited(
    goldenTest(
      'core components look as approved',
      fileName: 'components',
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          screenScenario('light', _sheet(), size: _sheetSize),
          screenScenario('dark', _sheet(), size: _sheetSize, dark: true),
        ],
      ),
    ),
  );
}
