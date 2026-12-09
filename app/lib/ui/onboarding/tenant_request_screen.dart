import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';

Future<void> openTenantRequest(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const TenantRequestScreen()));

/// Someone renting a place asks their landlord to accept them: first the
/// landlord's phone or email, then which of their organisations, then send.
class TenantRequestScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TenantRequestScreen> createState() =>
      _TenantRequestScreenState();
}

class _TenantRequestScreenState extends ConsumerState<TenantRequestScreen> {
  final _form = GlobalKey<FormState>();
  final _landlord = TextEditingController();
  final _message = TextEditingController();
  List<OrganisationSummary>? _found;
  OrganisationSummary? _chosen;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _landlord.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(AccountApi api) action) async {
    final texts = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(accountApiProvider));
    } on Object catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error, texts));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _find() async {
    if (!_form.currentState!.validate()) return;
    await _run((api) async {
      final found = await api.findLandlord(_landlord.text.trim());
      setState(() {
        _found = found;
        _chosen = found.first;
      });
    });
  }

  Future<void> _send() => _run((api) async {
    await api.sendTenantRequest(_chosen!.id, _message.text.trim());
    ref.invalidate(myTenantRequestsProvider);
    if (mounted) Navigator.of(context).pop();
  });

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final found = _found;
    return FormTemplate(
      title: texts.tenantRequestTitle,
      formKey: _form,
      fields: [
        Text(texts.tenantRequestIntro),
        TextFormField(
          controller: _landlord,
          keyboardType: TextInputType.emailAddress,
          readOnly: found != null,
          decoration: InputDecoration(
            labelText: texts.landlordContactLabel,
            errorText: found == null ? _error : null,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
        ),
        if (found != null) ...[
          Text(
            texts.chooseOrganisation,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          RadioGroup<OrganisationSummary>(
            groupValue: _chosen,
            onChanged: (value) => setState(() => _chosen = value),
            child: Column(
              children: [
                for (final organisation in found)
                  RadioListTile<OrganisationSummary>(
                    value: organisation,
                    title: Text(organisation.name),
                  ),
              ],
            ),
          ),
          TextFormField(
            controller: _message,
            maxLength: 300,
            decoration: InputDecoration(
              labelText: texts.tenantMessageLabel,
              hintText: texts.tenantMessageHint,
            ),
          ),
          // Not on the message field: it is optional and never the problem.
          if (_error case final error?)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ],
      primaryAction: FilledButton(
        onPressed: _busy
            ? null
            : () => unawaited(found == null ? _find() : _send()),
        child: Text(found == null ? texts.findLandlord : texts.sendRequest),
      ),
    );
  }
}
