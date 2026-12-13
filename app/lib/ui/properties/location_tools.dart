import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// "Find": the one field for placing a building from what the person knows.
/// Coordinates, typed or copied from the Google Maps app, and full Google Maps
/// links place the pin at once, with no search and no connection needed.
/// Anything else is searched as an address or building name in the map data,
/// and the person picks one of the places found.
class FindPlaceTool extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.initialQuery,
    required this.onPicked,
    super.key,
  });

  final String organisationId;
  final String initialQuery;
  final ValueChanged<GeoPoint> onPicked;

  @override
  ConsumerState<FindPlaceTool> createState() => _FindPlaceToolState();
}

class _FindPlaceToolState extends ConsumerState<FindPlaceTool> {
  late final _query = TextEditingController(text: widget.initialQuery);
  List<FoundPlace>? _results;
  String? _error;
  var _searching = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _find() async {
    final query = _query.text.trim();
    final texts = AppLocalizations.of(context);
    final point = GeoPoint.tryParse(query);
    if (point != null) {
      // Earlier results stay, as the person may still want one; a message
      // about an earlier search would now be wrong.
      setState(() => _error = null);
      widget.onPicked(point);
      return;
    }
    if (GeoPoint.isShortMapLink(query)) {
      setState(() => _error = texts.shortLinkNotSupported);
      return;
    }
    if (query.length < 3) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await ref
          .read(propertyApiProvider)
          .findPlaces(widget.organisationId, query);
      if (!mounted) return;
      setState(() {
        _results = results;
        _error = results.isEmpty ? texts.findNoResults : null;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error, texts));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _query,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => unawaited(_find()),
          decoration: InputDecoration(
            labelText: texts.findPlaceLabel,
            hintText: texts.findPlaceHint,
            helperText: texts.coordinatesHelp,
            helperMaxLines: 3,
            errorText: _error,
            errorMaxLines: 3,
            suffixIcon: _searching
                ? const Padding(
                    padding: EdgeInsets.all(Spacing.md),
                    child: CircularProgressIndicator(),
                  )
                : IconButton(
                    tooltip: texts.findPlace,
                    onPressed: () => unawaited(_find()),
                    icon: const Icon(Icons.search),
                  ),
          ),
        ),
        for (final place in _results ?? const <FoundPlace>[])
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(place.label),
            onTap: () => widget.onPicked(place.point),
          ),
      ],
    );
  }
}
