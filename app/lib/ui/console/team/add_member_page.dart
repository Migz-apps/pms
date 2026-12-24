import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/console/team/team_page.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';

/// The founding owner adds an owner or a support member, by phone number or
/// email. They choose their password at their first sign-in, after a code
/// proves the phone or email is theirs.
class AddMemberPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AddMemberPage> createState() => _AddMemberPageState();
}

class _AddMemberPageState extends ConsumerState<AddMemberPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  String _role = PlatformRole.support;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(consoleApiProvider)
          .addMember(
            fullName: _name.text.trim(),
            identifier: _contact.text.trim(),
            role: _role,
          );
      ref.read(consoleChangesProvider.notifier).changed();
      if (mounted) context.go('/${Destination.team.segment}');
    } on Object catch (error) {
      if (mounted) setState(() => _error = consoleErrorMessage(error, texts));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? texts.fieldRequired : null;
    return FormTemplate(
      title: texts.consoleAddMember,
      formKey: _form,
      fields: [
        Text(texts.consoleAddMemberIntro),
        TextFormField(
          controller: _name,
          decoration: InputDecoration(labelText: texts.consoleFullName),
          validator: required,
        ),
        TextFormField(
          controller: _contact,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: texts.consolePhoneOrEmail,
            errorText: _error,
            errorMaxLines: 3,
          ),
          validator: required,
        ),
        ChoiceChipsField<String>(
          label: texts.consoleRole,
          options: [
            for (final role in [PlatformRole.support, PlatformRole.owner])
              ChipOption(value: role, label: platformRoleLabel(texts, role)),
          ],
          selected: _role,
          onSelected: (role) => setState(() => _role = role),
        ),
        Text(
          _role == PlatformRole.owner
              ? texts.consoleOwnerCan
              : texts.consoleSupportCan,
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save()),
        child: Text(texts.consoleAddMember),
      ),
    );
  }
}
