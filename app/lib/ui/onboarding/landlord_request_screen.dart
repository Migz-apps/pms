import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';

Future<void> openLandlordRequest(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const LandlordRequestScreen()));

/// Asks the platform team for landlord access. The landlord portal opens once
/// the request is approved.
class LandlordRequestScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LandlordRequestScreen> createState() =>
      _LandlordRequestScreenState();
}

class _LandlordRequestScreenState extends ConsumerState<LandlordRequestScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _units = TextEditingController();
  final _area = TextEditingController();
  var _sending = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _units.dispose();
    _area.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(accessProvider.notifier)
          .applyAsLandlord(
            organisationName: _name.text.trim(),
            unitCount: int.parse(_units.text),
            area: _area.text.trim(),
          );
      if (mounted) Navigator.of(context).pop();
    } on Object catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error, texts));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    String? required(String? value) =>
        (value ?? '').trim().isEmpty ? texts.fieldRequired : null;
    return FormTemplate(
      title: texts.landlordRequestTitle,
      formKey: _form,
      fields: [
        Text(texts.roleLandlordText),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: texts.organisationNameLabel),
          validator: required,
        ),
        TextFormField(
          controller: _units,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(labelText: texts.unitCountLabel),
          validator: (value) => (int.tryParse(value ?? '') ?? 0) < 1
              ? texts.unitCountInvalid
              : null,
        ),
        TextFormField(
          controller: _area,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: texts.areaLabel,
            hintText: texts.areaHint,
            errorText: _error,
          ),
          validator: required,
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _sending ? null : () => unawaited(_send()),
        child: Text(texts.sendRequest),
      ),
    );
  }
}
