import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/location_field.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/core/ui/section_card.dart';

import 'golden_screen.dart';

const _sheetSize = Size(390, 900);
const _chic = GeoPoint(-1.941919, 30.058332);

Widget _sheet() => MapEngineScope(
  engine: const SampleMapEngine(),
  child: Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(Spacing.lg),
      children: [
        LocationField(
          point: _chic,
          label: 'Location',
          emptyLabel: 'Not on the map yet',
          mapLabel: 'Map',
          actionLabel: 'Change',
          onEdit: () {},
        ),
        const SizedBox(height: Spacing.lg),
        LocationField(
          point: null,
          label: 'Location',
          emptyLabel: 'Not on the map yet',
          mapLabel: 'Map',
          actionLabel: 'Set on the map',
          onEdit: () {},
          errorText: 'Give an address or building name, or set the place.',
        ),
        const SizedBox(height: Spacing.lg),
        const SectionCard(
          title: 'Details',
          child: Column(
            children: [
              FactRow(label: 'Type', value: 'Apartment'),
              FactRow(label: 'Size (m²)', value: '64.50'),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        SectionCard(
          title: 'Photos',
          child: PhotoGrid(
            photos: const [],
            addLabel: 'Add photo',
            unavailableLabel: 'Photo not available offline',
            onAdd: () {},
          ),
        ),
      ],
    ),
  ),
);

// Fails when a property component's look changes. After an intended change,
// regenerate with `flutter test --update-goldens --tags golden` and review
// the new images.
void main() {
  unawaited(
    goldenTest(
      'property components look as approved',
      fileName: 'property_components',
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
