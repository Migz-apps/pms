import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/tenant.dart';
import 'package:pms/data/repositories/tenant_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/tenants/link_request_dialog.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// Adds a tenant, or edits [tenant]. Returns the new tenant's ID.
Future<String?> openTenantForm(
  BuildContext context,
  String organisationId, {
  LocalTenant? tenant,
}) => Navigator.of(context).push(
  MaterialPageRoute<String>(
    builder: (_) =>
        TenantFormScreen(organisationId: organisationId, tenant: tenant),
  ),
);

/// A tenant's name and, optionally, how to reach them. They do not need the
/// app; a phone number or email lets them join it later. Saved on the phone
/// and sent when online.
class TenantFormScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, this.tenant, super.key});

  final String organisationId;
  final LocalTenant? tenant;

  @override
  ConsumerState<TenantFormScreen> createState() => _TenantFormScreenState();
}

class _TenantFormScreenState extends ConsumerState<TenantFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TenantDetails _initial = widget.tenant == null
      ? const TenantDetails(fullName: '')
      : TenantDetails.fromLocal(widget.tenant!);
  late final _name = TextEditingController(text: _initial.fullName);
  late final _phone = TextEditingController(text: _initial.phone);
  late final _email = TextEditingController(text: _initial.email);
  late final _notes = TextEditingController(text: _initial.notes);
  var _saving = false;

  @override
  void dispose() {
    for (final controller in [_name, _phone, _email, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  List<LocalTenant> get _others => [
    for (final tenant
        in ref.read(tenantsProvider(widget.organisationId)).value ??
            const <LocalTenant>[])
      if (tenant.id != widget.tenant?.id) tenant,
  ];

  // The server refuses a second tenant with the same phone or email; saying
  // it here saves a change that would come back refused.
  String? _checkPhone(String? value, AppLocalizations texts) {
    final phone = (value ?? '').trim();
    if (phone.isEmpty) return null;
    final digits = phone.replaceAll(RegExp(r'[\s+()-]'), '');
    if (!RegExp(r'^\d{9,15}$').hasMatch(digits)) return texts.errorInvalidPhone;
    final taken = _others.any((tenant) => sameContact(phone, tenant));
    return taken ? texts.tenantContactInUse : null;
  }

  String? _checkEmail(String? value, AppLocalizations texts) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return null;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return texts.errorInvalidEmail;
    }
    final taken = _others.any((tenant) => sameContact(email, tenant));
    return taken ? texts.tenantContactInUse : null;
  }

  TenantDetails get _details => TenantDetails(
    fullName: _name.text,
    phone: _phone.text,
    email: _email.text,
    notes: _notes.text,
  );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final repository = ref.read(tenantRepositoryProvider);
    final tenant = widget.tenant;
    if (tenant == null) {
      final id = await repository.createTenant(widget.organisationId, _details);
      if (mounted) Navigator.of(context).pop(id);
    } else {
      await repository.updateTenant(tenant, _details);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    // Kept up to date for the checks above.
    ref.watch(tenantsProvider(widget.organisationId));
    return FormTemplate(
      title: widget.tenant == null ? texts.addTenant : texts.editTenant,
      formKey: _form,
      fields: [
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: texts.tenantName),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? texts.fieldRequired : null,
        ),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: texts.tenantPhone,
            helperText: texts.tenantContactHelp,
            helperMaxLines: 3,
            errorMaxLines: 3,
          ),
          validator: (value) => _checkPhone(value, texts),
        ),
        TextFormField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            labelText: texts.tenantEmail,
            errorMaxLines: 3,
          ),
          validator: (value) => _checkEmail(value, texts),
        ),
        TextFormField(
          controller: _notes,
          minLines: 2,
          maxLines: 5,
          maxLength: 1000,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: texts.notesLabel),
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save()),
        child: Text(texts.save),
      ),
    );
  }
}
