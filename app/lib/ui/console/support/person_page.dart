import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/models/console/console_support.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/approvals/approvals_page.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';

final FutureProviderFamily<PersonPage, String> consolePersonProvider =
    FutureProvider.autoDispose.family<PersonPage, String>(
      (ref, id) => ref.read(consoleRecordsApiProvider).person(id),
    );

String placeRoleLabel(AppLocalizations texts, String role) => switch (role) {
  'owner' => texts.roleOwner,
  'manager' => texts.roleManager,
  'staff' => texts.roleStaff,
  _ => texts.roleTenant,
};

/// One person, for support: their account (contact mostly hidden; showing
/// it in full is audited), where they work or rent, their landlord requests
/// and their signed-in devices with the app version each runs.
class PersonSupportPage extends ConsumerStatefulWidget {
  const new({required this.personId, super.key});

  final String personId;

  @override
  ConsumerState<PersonSupportPage> createState() => _PersonSupportPageState();
}

class _PersonSupportPageState extends ConsumerState<PersonSupportPage> {
  String? _contact;

  Future<void> _showContact() async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final contact = await ref
          .read(consoleRecordsApiProvider)
          .contact(widget.personId);
      setState(
        () => _contact = [
          contact.phone,
          contact.email,
        ].whereType<String>().join(' · '),
      );
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(consoleErrorMessage(error, texts))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final person = ref.watch(consolePersonProvider(widget.personId));
    final canShow = ref.watch(
      consoleCanProvider(ConsolePermission.showContacts),
    );
    return DetailTemplate(
      title: person.value?.summary.person.fullName ?? texts.consolePerson,
      onRefresh: () =>
          ref.refresh(consolePersonProvider(widget.personId).future),
      sections: asyncSections(
        context,
        person,
        onRetry: () => ref.invalidate(consolePersonProvider(widget.personId)),
        data: (page) => [
          SectionCard(
            title: texts.consoleAccount,
            action: canShow && _contact == null
                ? TextButton(
                    onPressed: () => unawaited(_showContact()),
                    child: Text(texts.consoleShowContact),
                  )
                : null,
            child: Column(
              children: [
                FactRow(
                  label: texts.consolePhoneOrEmail,
                  value: _contact ?? page.summary.person.contact,
                ),
                FactRow(
                  label: texts.consoleAccountStatus,
                  value: _status(texts, page),
                ),
                FactRow(
                  label: texts.consoleJoinedLabel,
                  value: dayLabel(page.summary.createdAt),
                ),
                FactRow(
                  label: texts.consoleLastSignIn,
                  value: switch (page.lastSignedInAt) {
                    final at? => atText(context, at),
                    null => texts.consoleNever,
                  },
                ),
              ],
            ),
          ),
          SectionCard(
            title: texts.consoleRoles,
            child: Column(
              children: [
                for (final role in page.roles)
                  FactRow(
                    label: role.organisation.name,
                    value: placeRoleLabel(texts, role.role),
                  ),
                for (final application in page.applications)
                  FactRow(
                    label: texts.consoleLandlordRequest(application.name),
                    value: applicationStatusLabel(texts, application.status),
                  ),
                if (page.roles.isEmpty && page.applications.isEmpty)
                  Text(texts.consoleNoRoles),
              ],
            ),
          ),
          SectionCard(
            title: texts.consoleDevicesTitle,
            child: Column(
              children: [
                for (final device in page.devices)
                  FactRow(
                    label: device.name.isEmpty ? '–' : device.name,
                    value: [
                      texts.consoleLastUsed(atText(context, device.lastUsedAt)),
                      if (device.appVersion.isNotEmpty) device.appVersion,
                    ].join(' · '),
                  ),
                if (page.devices.isEmpty) Text(texts.consoleNoDevices),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _status(AppLocalizations texts, PersonPage page) => switch (page) {
    PersonPage(summary: PersonSummary(deleted: true)) => texts.consoleDeleted,
    PersonPage(summary: PersonSummary(isActive: false)) =>
      texts.consoleSuspended,
    PersonPage(deletionRequestedAt: final asked?) => texts.consoleDeletionAsked(
      dayLabel(asked),
    ),
    PersonPage(summary: PersonSummary(platformTeam: true)) =>
      texts.consolePlatformTeam,
    _ => texts.consoleActive,
  };
}
