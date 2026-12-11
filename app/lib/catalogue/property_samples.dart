import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/location_field.dart';
import 'package:pms/ui/core/ui/location_map.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/core/ui/section_card.dart';

const _chic = GeoPoint(-1.941919, 30.058332);

// A 1x1 pixel PNG, stretched: stands in for a photo without the internet.
final _samplePhoto = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA'
    'hKmMIQAAAABJRU5ErkJggg==',
  ),
);

/// The components added for properties: maps, location field, photos and
/// detail cards. The map is drawn without the internet until "Live map" is on.
class PropertySamples extends StatefulWidget {
  const new({super.key});

  @override
  State<PropertySamples> createState() => _PropertySamplesState();
}

class _PropertySamplesState extends State<PropertySamples> {
  var _live = false;

  @override
  Widget build(BuildContext context) {
    final samples = Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Live map (OpenFreeMap, needs the internet)'),
            value: _live,
            onChanged: (value) => setState(() => _live = value),
          ),
          const LocationMap(point: _chic, semanticLabel: 'Map of CHIC'),
          const SizedBox(height: Spacing.lg),
          LocationField(
            point: _chic,
            label: 'Location',
            emptyLabel: 'Not on the map yet',
            mapLabel: 'Map of CHIC',
            actionLabel: 'Change',
            onEdit: () {},
          ),
          const SizedBox(height: Spacing.lg),
          LocationField(
            point: null,
            label: 'Location',
            emptyLabel: 'Not on the map yet',
            mapLabel: '',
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
                FactRow(label: 'Bedrooms', value: '2'),
              ],
            ),
          ),
          const SizedBox(height: Spacing.lg),
          SectionCard(
            title: 'Photos',
            child: PhotoGrid(
              photos: [
                for (var i = 1; i <= 2; i++)
                  PhotoTile(image: _samplePhoto, semanticLabel: 'Photo $i'),
              ],
              addLabel: 'Add photo',
              unavailableLabel: 'Photo not available offline',
              onAdd: () {},
              onOpen: (_) {},
            ),
          ),
        ],
      ),
    );
    return _live
        ? samples
        : MapEngineScope(engine: const SampleMapEngine(), child: samples);
  }
}
