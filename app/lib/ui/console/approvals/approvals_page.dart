import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_admin.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/maintenance/repair_dialogs.dart';

String applicationStatusLabel(AppLocalizations texts, String status) =>
    switch (status) {
      ApplicationStatus.pending => texts.consoleWaiting,
      ApplicationStatus.approved => texts.consoleApproved,
      ApplicationStatus.rejected => texts.consoleRejected,
      _ => texts.consoleWithdrawn,
    };

/// Requests for landlord access: approving one creates the landlord's
/// organisation; rejecting one needs a reason the applicant sees. Landlords
/// can also be registered directly.
class ApprovalsPage extends ConsumerStatefulWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  ConsumerState<ApprovalsPage> createState() => _ApprovalsPageState();
}

class _ApprovalsPageState extends ConsumerState<ApprovalsPage> {
  String _status = ApplicationStatus.pending;
  late CursorPager<LandlordApplication> _pager = startPager(_fetch());

  Future<CursorPage<LandlordApplication>> Function(String? next) _fetch() {
    final api = ref.read(consoleApiProvider);
    final status = _status;
    return (next) => api.applications(status: status, next: next);
  }

  void _show(String status) => setState(() {
    _status = status;
    _pager = replacePager(_pager, _fetch());
  });

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _decide(LandlordApplication application) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final api = ref.read(consoleApiProvider);
    final approve = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(application.organisationName),
        content: Text(_details(texts, application)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(texts.consoleReject),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(texts.consoleApprove),
          ),
        ],
      ),
    );
    if (approve == null || !mounted) return;
    try {
      if (approve) {
        final sure = await showConfirmDialog(
          context,
          title: texts.consoleApproveTitle(application.organisationName),
          message: texts.consoleApproveMessage,
          confirmLabel: texts.consoleApprove,
        );
        if (!sure) return;
        await api.approve(application.id);
      } else {
        final reason = await askNote(
          context,
          title: texts.consoleRejectTitle(application.organisationName),
          label: texts.consoleRejectReason,
          confirmLabel: texts.consoleReject,
          required: true,
        );
        if (reason == null) return;
        await api.reject(application.id, reason);
      }
      await _pager.reload();
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(consoleErrorMessage(error, texts))),
      );
    }
  }

  String _details(AppLocalizations texts, LandlordApplication application) => [
    '${application.applicant.fullName} · ${application.applicant.contact}',
    texts.consoleUnitsInArea(application.unitCount, application.area),
    texts.consoleAskedOn(atText(context, application.createdAt)),
    if (application.registeredByTeam) texts.consoleRegisteredByTeam,
    if (application.reviewedAt case final reviewed?)
      texts.consoleReviewed(
        atText(context, reviewed),
        application.reviewedBy ?? '',
      ),
    application.rejectionReason,
  ].where((line) => line.isNotEmpty).join('\n');

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final canApprove = ref.watch(
      consoleCanProvider(ConsolePermission.approveLandlords),
    );
    ref.listen(consoleChangesProvider, (_, _) => unawaited(_pager.reload()));
    return ListenableBuilder(
      listenable: _pager,
      builder: (context, _) => pagedList(
        context,
        title: widget.title,
        pager: _pager,
        floatingActionButton: canApprove
            ? FloatingActionButton.extended(
                onPressed: () => context.go(
                  '/${Destination.landlordApprovals.segment}/register',
                ),
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: Text(texts.consoleRegisterLandlord),
              )
            : null,
        header: ChoiceChipsField<String>(
          label: texts.consoleShowing,
          options: [
            for (final status in ApplicationStatus.all)
              ChipOption(
                value: status,
                label: applicationStatusLabel(texts, status),
              ),
          ],
          selected: _status,
          onSelected: _show,
        ),
        empty: EmptyState(
          icon: Icons.how_to_reg_outlined,
          title: _status == ApplicationStatus.pending
              ? texts.consoleNoneWaiting
              : texts.consoleNoApplications,
        ),
        row: (application) => ListTile(
          title: Text(application.organisationName),
          subtitle: Text(_details(texts, application)),
          isThreeLine: true,
          trailing: application.waiting && canApprove
              ? const Icon(Icons.chevron_right)
              : null,
          onTap: application.waiting && canApprove
              ? () => unawaited(_decide(application))
              : null,
        ),
      ),
    );
  }
}
