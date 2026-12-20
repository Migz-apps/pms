import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_account.dart';
import 'package:pms/ui/core/shell/portal_sidebar.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

const _sidebarWidth = 320.0;
const _sidebarHeight = 640.0;

/// The portal sidebar: who is signed in with the role switcher, every page in
/// its group, the inbox badge, Settings last.
class NavigationSamples extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: NavigationSampleContent(),
    ),
  );
}

/// Shared with the screenshot test, so both show the same states.
class NavigationSampleContent extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _sidebarWidth,
    height: _sidebarHeight,
    child: PortalAccount(
      name: 'Aline Uwase',
      roles: [
        AccountRoleEntry(
          title: 'Kigali Homes',
          subtitle: 'Owner',
          selected: true,
          onSelect: () {},
        ),
        AccountRoleEntry(
          title: 'Remera Shops',
          subtitle: 'Tenant',
          selected: false,
          onSelect: () {},
        ),
      ],
      child: PortalSidebar(
        portal: Portal.landlord,
        selectedIndex: 2,
        onSelected: (_) {},
        badges: const {Destination.inbox: 3},
      ),
    ),
  );
}
