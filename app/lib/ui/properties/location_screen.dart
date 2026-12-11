import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/services/location_service.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/location_map.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/properties/location_tools.dart';

// Where the map opens when nothing is placed yet: Kigali, in the first
// country. Moves to the country settings when a second country launches.
const _startingPlace = GeoPoint(-1.944100, 30.061900);
const _mapShare = 0.4;
const _maxMapHeight = 360.0;
const _mapHeightWhileTyping = 96.0;

/// What the person chose: a place on the map, or none (removed).
class LocationChoice {
  const new(this.point);

  final GeoPoint? point;
}

/// Lets the person place a building on the map. Null when they went back
/// without choosing.
Future<LocationChoice?> openLocationScreen(
  BuildContext context, {
  required String organisationId,
  required GeoPoint? point,
  required String address,
}) => Navigator.of(context).push(
  MaterialPageRoute<LocationChoice>(
    builder: (_) => LocationScreen(
      organisationId: organisationId,
      point: point,
      address: address,
    ),
  ),
);

/// A map with a pin in the middle: the person moves the map, uses the phone's
/// position, finds an address or building name, or pastes coordinates.
class LocationScreen extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.point,
    required this.address,
    super.key,
  });

  final String organisationId;
  final GeoPoint? point;
  final String address;

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  // Null until the person places the pin; the map still shows somewhere.
  late GeoPoint? _point = widget.point;
  late GeoPoint _center = widget.point ?? _startingPlace;
  LocationProblem? _problem;
  var _locating = false;

  void _place(GeoPoint point) => setState(() {
    _point = point;
    _center = point;
  });

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _problem = null;
    });
    try {
      final point = await ref.read(locationServiceProvider).current();
      if (mounted) _place(point);
    } on LocationUnavailable catch (error) {
      if (mounted) setState(() => _problem = error.problem);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  String _problemText(AppLocalizations texts, LocationProblem problem) =>
      switch (problem) {
        LocationProblem.turnedOff => texts.locationTurnedOff,
        LocationProblem.denied ||
        LocationProblem.blocked => texts.locationDenied,
        LocationProblem.unavailable => texts.locationUnavailable,
      };

  /// While typing, the keyboard takes half the screen: the map shrinks so the
  /// field stays in view. The keyboard is read from the view itself, as the
  /// portal's frame already makes room for it and hides it from its pages.
  double _mapHeight(BuildContext context) {
    if (View.of(context).viewInsets.bottom > 0) return _mapHeightWhileTyping;
    return (MediaQuery.sizeOf(context).height * _mapShare).clamp(
      0.0,
      _maxMapHeight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final problem = _problem;
    return Scaffold(
      appBar: PageAppBar(title: texts.locationTitle),
      // Rebuilt when the keyboard opens, as the page gets less room.
      body: LayoutBuilder(
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LocationMap(
              point: _center,
              semanticLabel: texts.mapLabel,
              height: _mapHeight(context),
              onMoved: (point) => setState(() => _point = _center = point),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Spacing.lg),
                children: [
                  Text(texts.moveMapHint),
                  const SizedBox(height: Spacing.md),
                  // One block, so a message appearing here does not shift the
                  // tools below and reset what was typed in them.
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: _locating
                            ? null
                            : () => unawaited(_useMyLocation()),
                        icon: const Icon(Icons.my_location),
                        label: Text(texts.useMyLocation),
                      ),
                      if (problem != null) ...[
                        const SizedBox(height: Spacing.sm),
                        Text(
                          _problemText(texts, problem),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        if (problem != LocationProblem.unavailable)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              onPressed: () => unawaited(
                                ref
                                    .read(locationServiceProvider)
                                    .openSettings(problem),
                              ),
                              child: Text(texts.openSettings),
                            ),
                          ),
                      ],
                    ],
                  ),
                  SectionHeader(texts.findPlace),
                  FindPlaceTool(
                    key: const ValueKey('find'),
                    organisationId: widget.organisationId,
                    initialQuery: widget.address,
                    onPicked: _place,
                  ),
                  SectionHeader(texts.coordinatesLabel),
                  PasteCoordinatesTool(
                    key: const ValueKey('coordinates'),
                    onPicked: _place,
                  ),
                  if (widget.point != null) ...[
                    const SizedBox(height: Spacing.lg),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () =>
                            Navigator.of(context)
                                .pop(const LocationChoice(null)),
                        icon: const Icon(Icons.location_off_outlined),
                        label: Text(texts.removeLocation),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: FilledButton(
            onPressed: _point == null
                ? null
                : () => Navigator.of(context).pop(LocationChoice(_point)),
            child: Text(texts.done),
          ),
        ),
      ),
    );
  }
}
