import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/repositories/team_repository.dart';
import 'package:pms/data/services/settings_store.dart';
import 'package:pms/ui/staff/my_invitations_section.dart';

import '../../data/account_fakes.dart';
import '../../data/sync/fakes.dart';
import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tasks/team_harness.dart';

Future<TeamFakes> _open(
  WidgetTester tester, {
  String location = '/staff',
  bool owner = true,
}) async {
  setScreenSize(tester, phoneSize);
  final database = (await tester.runAsync(teamDatabase))!;
  addTearDown(database.close);
  final fakes = TeamFakes();
  await tester.pumpWidget(
    teamApp(database, fakes, location: location, owner: owner),
  );
  await tester.pumpAndSettle();
  return fakes;
}

void main() {
  propertyTest('the team shows each person and the open invitations', (
    tester,
  ) async {
    final fakes = await _open(tester);

    expect(find.text('Jean Staff'), findsOneWidget);
    expect(find.text('Staff · 1 building'), findsOneWidget);
    expect(find.text('+250788999111'), findsOneWidget);
    expect(find.text('Staff · Waiting until 13/01/2027'), findsOneWidget);

    await tester.tap(find.byTooltip('Cancel the invitation'));
    await tester.pumpAndSettle();
    expect(fakes.team.calls, ['cancel:i1']);
  });

  propertyTest('staff are invited with a job and their buildings', (
    tester,
  ) async {
    final fakes = await _open(tester);

    await tester.tap(find.byTooltip('Invite'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number or email'),
      '0788 123 456',
    );
    await tester.tap(find.text('Job (optional)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Caretaker').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Send the invitation'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Send the invitation'));
    await tester.pumpAndSettle();

    expect(fakes.team.calls, ['invite:0788 123 456:staff:caretaker:1']);
    expect(find.textContaining('Invitation sent.'), findsOneWidget);
  });

  propertyTest('only owners invite owners', (tester) async {
    await _open(tester, owner: false);

    await tester.tap(find.byTooltip('Invite'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Staff').last);
    await tester.pumpAndSettle();

    expect(find.text('Owner'), findsNothing);
    expect(find.text('Manager'), findsWidgets);
  });

  propertyTest('a staff member loses a building and is removed', (
    tester,
  ) async {
    final fakes = await _open(tester);

    await tester.tap(find.text('Jean Staff'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    expect(
      find.text('No buildings yet: they see only their own tasks and repairs.'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Save'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(fakes.team.calls, ['buildings:m2:0']);

    await tester.tap(find.text('Jean Staff'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Remove from the team'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Remove from the team'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Remove from the team'));
    await tester.pumpAndSettle();
    expect(fakes.team.calls.last, 'remove:m2');
    expect(find.text('Jean Staff'), findsNothing);
  });

  testWidgets('an invited person accepts from their invitations', (
    tester,
  ) async {
    final team = FakeTeamApi()
      ..mine = [
        MyInvitation(
          id: 'i9',
          organisationId: 'org-9',
          organisationName: 'Kigali Homes',
          role: 'staff',
          jobTitle: null,
          invitedByName: 'Aline',
        ),
      ];
    final database = memoryDatabase();
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...accountOverrides(
            api: FakeAccountApi(),
            settings: InMemorySettingsStore(),
            database: database,
          ),
          teamRepositoryProvider.overrideWithValue(
            TeamRepository(database, team, () {}),
          ),
        ],
        child: testApp(const Scaffold(body: MyInvitationsSection())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Invitation from Kigali Homes'), findsOneWidget);
    expect(find.text('Aline invites you to join as Staff.'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pumpAndSettle();
    expect(team.calls, ['accept:i9']);
  });
}
