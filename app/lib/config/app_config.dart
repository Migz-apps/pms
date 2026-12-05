/// Base URL of the backend API.
///
/// Set at build time with `--dart-define=API_BASE_URL=...`. The default works
/// on a phone connected by USB after `adb reverse tcp:8000 tcp:8000`.
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8000',
);
