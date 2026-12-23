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
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/building_checklist.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/staff/team_providers.dart';
import 'package:pms/ui/tasks/task_texts.dart';

/// Opens the form to invite someone; pops the contact once invited.
Future<String?> openInviteForm(BuildContext context, String organisationId) =>
    Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (_) => InviteScreen(organisationId: organisationId),
      ),
    );

/// Invites someone by phone number or email, as an owner (owners only), a
/// manager or staff with a job and the buildings they work in. Online only:
/// the person answers after signing in with that number or email.
class InviteScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  final _form = GlobalKey<FormState>();
  final _contact = TextEditingController();
  var _role = 'staff';
  JobTitle? _jobTitle;
  var _buildings = <String>{};
  var _sending = false;
  String? _error;

  @override
  void dispose() {
    _contact.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    final staff = _role == 'staff';
    try {
      await ref
          .read(teamRepositoryProvider)
          .invite(
            widget.organisationId,
            contact: _contact.text,
            role: _role,
            jobTitle: staff ? _jobTitle : null,
            buildingIds: staff ? _buildings.toList() : const [],
          );
      if (mounted) Navigator.of(context).pop(_contact.text.trim());
    } on DioException catch (error) {
      setState(() {
        _sending = false;
        _error = apiErrorMessage(error, texts);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final roles = [if (ref.watch(isOwnerProvider)) 'owner', 'manager', 'staff'];
    final buildings =
        ref.watch(buildingsProvider(widget.organisationId)).value ??
        const <LocalBuilding>[];
    return FormTemplate(
      title: texts.inviteMemberTitle,
      formKey: _form,
      fields: [
        TextFormField(
          controller: _contact,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: texts.inviteContact,
            helperText: texts.inviteContactHint,
            helperMaxLines: 3,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
        ),
        DropdownButtonFormField<String>(
          initialValue: _role,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.inviteRole),
          items: [
            for (final role in roles)
              DropdownMenuItem(value: role, child: Text(roleText(texts, role))),
          ],
          onChanged: (role) => setState(() => _role = role ?? 'staff'),
        ),
        if (_role == 'staff') ...[
          DropdownButtonFormField<JobTitle?>(
            initialValue: _jobTitle,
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
          BuildingChecklist(
            buildings: buildings,
            selected: _buildings,
            onChanged: (ids) => setState(() => _buildings = ids),
          ),
        ],
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.sm),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _sending ? null : () => unawaited(_send()),
        child: Text(texts.inviteSend),
      ),
    );
  }
}
