import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/geo_point.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

/// "Find": searches an address or building name in the map data and lets the
/// person pick one of the places found. Needs a connection.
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
    if (query.length < 3) return;
    final texts = AppLocalizations.of(context);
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
            labelText: texts.buildingAddress,
            hintText: texts.buildingAddressHint,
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

/// Coordinates typed or pasted from the Google Maps app, or a full Google
/// Maps link.
class PasteCoordinatesTool extends StatefulWidget {
  const new({required this.onPicked, super.key});

  final ValueChanged<GeoPoint> onPicked;

  @override
  State<PasteCoordinatesTool> createState() => _PasteCoordinatesToolState();
}

class _PasteCoordinatesToolState extends State<PasteCoordinatesTool> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _apply() {
    final texts = AppLocalizations.of(context);
    final input = _text.text;
    final point = GeoPoint.tryParse(input);
    setState(() {
      _error = point != null
          ? null
          : GeoPoint.isShortMapLink(input)
          ? texts.shortLinkNotSupported
          : texts.coordinatesInvalid;
    });
    if (point != null) widget.onPicked(point);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _text,
          keyboardType: TextInputType.url,
          onSubmitted: (_) => _apply(),
          decoration: InputDecoration(
            labelText: texts.coordinatesLabel,
            hintText: texts.coordinatesHint,
            helperText: texts.coordinatesHelp,
            helperMaxLines: 3,
            errorText: _error,
            errorMaxLines: 3,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: OutlinedButton(onPressed: _apply, child: Text(texts.apply)),
        ),
      ],
    );
  }
}
