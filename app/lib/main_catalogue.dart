import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/catalogue_app.dart';
import 'package:pms/ui/core/themes/typography.dart';

/// Starts the design system catalogue (development only, never released):
/// `flutter run -t lib/main_catalogue.dart`, add `-d chrome` for the web.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicence();
  runApp(const CatalogueApp());
}
