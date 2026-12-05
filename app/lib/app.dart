import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/health/health_screen.dart';

class PmsApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(title: 'PMS', home: HealthScreen());
  }
}
