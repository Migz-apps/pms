import 'package:go_router/go_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/maintenance/repair_screen.dart';
import 'package:pms/ui/tenant_portal/my_repair_screen.dart';

export 'package:pms/ui/maintenance/repairs_page.dart';
export 'package:pms/ui/tenant_portal/my_repairs_page.dart';

/// Each repair under the Repairs section (`/repairs/<id>`, also opened from a
/// notification): the tenant's view in the tenant portal, the members' view
/// in the others. [canManage] for owners and managers.
List<GoRoute> repairRoutes(Portal portal, {required bool canManage}) => [
  GoRoute(
    path: ':repairId',
    builder: (context, state) {
      final id = state.pathParameters['repairId']!;
      return portal == Portal.tenant
          ? MyRepairScreen(repairId: id)
          : RepairScreen(repairId: id, canManage: canManage);
    },
  ),
];
