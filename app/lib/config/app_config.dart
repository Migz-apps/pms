/// Base URL of the backend API.
///
/// Set at build time with `--dart-define=API_BASE_URL=...`. The default works
/// on a phone connected by USB after `adb reverse tcp:8000 tcp:8000`.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8000',
);

/// Which map the app draws (ui/core/ui/maps/map_engine.dart). Set with
/// `--dart-define=MAP_PROVIDER=...`; "openfreemap" needs no key or account.
const String mapProvider = String.fromEnvironment(
  'MAP_PROVIDER',
  defaultValue: 'openfreemap',
);

/// The map's look and tiles, for providers that use a style address.
const String mapStyleUrl = String.fromEnvironment(
  'MAP_STYLE_URL',
  defaultValue: 'https://tiles.openfreemap.org/styles/liberty',
);
