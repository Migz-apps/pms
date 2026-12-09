import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/auth_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';

/// Right after the first sign-in: the person's name, shown to landlords,
/// tenants and staff they work with.
class NameScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends ConsumerState<NameScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(authProvider.notifier).updateName(_name.text.trim());
    } on Object catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error, texts));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return FormTemplate(
      title: texts.welcomeTitle,
      formKey: _form,
      fields: [
        TextFormField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          decoration: InputDecoration(
            labelText: texts.yourNameLabel,
            errorText: _error,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
          onFieldSubmitted: (_) => unawaited(_save()),
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save()),
        child: Text(texts.continueButton),
      ),
    );
  }
}
