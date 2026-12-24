import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/form_template.dart';

/// The platform team registers a landlord directly: their account (made
/// when the phone number or email is new) and their organisation, approved
/// at once.
class RegisterLandlordPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<RegisterLandlordPage> createState() =>
      _RegisterLandlordPageState();
}

class _RegisterLandlordPageState extends ConsumerState<RegisterLandlordPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _organisation = TextEditingController();
  final _units = TextEditingController();
  final _area = TextEditingController();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final field in [_name, _contact, _organisation, _units, _area]) {
      field.dispose();
    }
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
          .registerLandlord(
            fullName: _name.text.trim(),
            identifier: _contact.text.trim(),
            organisationName: _organisation.text.trim(),
            unitCount: int.parse(_units.text),
            area: _area.text.trim(),
          );
      ref.read(consoleChangesProvider.notifier).changed();
      if (mounted) context.go('/${Destination.landlordApprovals.segment}');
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
      title: texts.consoleRegisterLandlord,
      formKey: _form,
      fields: [
        Text(texts.consoleRegisterIntro),
        TextFormField(
          controller: _name,
          decoration: InputDecoration(labelText: texts.consoleFullName),
          validator: required,
        ),
        TextFormField(
          controller: _contact,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: texts.consolePhoneOrEmail),
          validator: required,
        ),
        TextFormField(
          controller: _organisation,
          decoration: InputDecoration(labelText: texts.consoleOrganisationName),
          validator: required,
        ),
        TextFormField(
          controller: _units,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: texts.consoleUnitCount),
          validator: required,
        ),
        TextFormField(
          controller: _area,
          decoration: InputDecoration(
            labelText: texts.consoleArea,
            errorText: _error,
            errorMaxLines: 3,
          ),
          validator: required,
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save()),
        child: Text(texts.consoleRegister),
      ),
    );
  }
}
