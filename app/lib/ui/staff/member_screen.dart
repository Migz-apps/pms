import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/repositories/team_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/ui/building_checklist.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/staff/team_providers.dart';
import 'package:pms/ui/tasks/task_texts.dart';

/// One member of the team, for owners and managers: their role, job and the
/// buildings staff work in, and removing them. Changes need a connection.
class MemberScreen extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    required this.membershipId,
    super.key,
  });

  final String organisationId;
  final String membershipId;

  @override
  ConsumerState<MemberScreen> createState() => _MemberScreenState();
}

class _MemberScreenState extends ConsumerState<MemberScreen> {
  String? _role;
  JobTitle? _jobTitle;
  Set<String>? _buildings;
  var _saving = false;

  Future<void> _run(
    Future<void> Function() change, {
    bool close = false,
  }) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await change();
      if (close) navigator.pop();
    } on DioException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _save(LocalMembership member, Set<String> assigned) => _run(
    () async {
      final team = ref.read(teamRepositoryProvider);
      final role = _role ?? member.role;
      final title = _jobTitle ?? JobTitle.fromValue(member.jobTitle);
      if (role != member.role || (title?.value ?? '') != member.jobTitle) {
        await team.changeMember(member, role: role, jobTitle: title);
      }
      final buildings = _buildings;
      if (role == 'staff' && buildings != null && !_same(buildings, assigned)) {
        await team.setBuildings(member, buildings);
      }
    },
    close: true,
  );

  bool _same(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  Future<void> _remove(LocalMembership member) async {
    final texts = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: texts.memberRemoveTitle(member.fullName),
      message: '',
      confirmLabel: texts.memberRemove,
      destructive: true,
    );
    if (confirmed && mounted) {
      await _run(
        () => ref.read(teamRepositoryProvider).removeMember(member),
        close: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final members =
        ref.watch(teamMembersProvider(widget.organisationId)).value ?? const [];
    final member = members
        .where((m) => m.id == widget.membershipId)
        .firstOrNull;
    if (member == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.teamTitle),
        body: EmptyState(icon: Icons.badge_outlined, title: texts.memberGone),
      );
    }
    final assigned =
        ref
            .watch(assignmentsProvider(widget.organisationId))
            .value?[member.id] ??
        const <String>{};
    final buildings =
        ref.watch(buildingsProvider(widget.organisationId)).value ?? const [];
    final role = _role ?? member.role;
    final roles = [
      if (ref.watch(isOwnerProvider) || member.role == 'owner') 'owner',
      'manager',
      'staff',
    ];
    return FormTemplate(
      title: member.fullName,
      fields: [
        if (member.phone case final phone?)
          FactRow(label: texts.inviteContact, value: phone),
        if (member.email case final email?)
          FactRow(label: texts.inviteContact, value: email),
        DropdownButtonFormField<String>(
          initialValue: role,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.inviteRole),
          items: [
            for (final value in roles)
              DropdownMenuItem(
                value: value,
                child: Text(roleText(texts, value)),
              ),
          ],
          onChanged: (value) => setState(() => _role = value),
        ),
        if (role == 'staff') ...[
          DropdownButtonFormField<JobTitle?>(
            initialValue: _jobTitle ?? JobTitle.fromValue(member.jobTitle),
            isExpanded: true,
            decoration: InputDecoration(labelText: texts.inviteJobTitle),
            items: [
              const DropdownMenuItem(child: Text('')),
              for (final title in JobTitle.values)
                DropdownMenuItem(
                  value: title,
                  child: Text(jobTitleText(texts, title)),
                ),
            ],
            onChanged: (title) => setState(() => _jobTitle = title),
          ),
          Text(
            texts.inviteBuildings,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if ((_buildings ?? assigned).isEmpty) Text(texts.memberNoBuildings),
          BuildingChecklist(
            buildings: buildings,
            selected: _buildings ?? assigned,
            onChanged: (ids) => setState(() => _buildings = ids),
          ),
        ],
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: _saving ? null : () => unawaited(_remove(member)),
            icon: const Icon(Icons.person_remove_outlined),
            label: Text(texts.memberRemove),
          ),
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save(member, assigned)),
        child: Text(texts.save),
      ),
    );
  }
}
