import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/maintenance_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/maintenance/repair_details_fields.dart';
import 'package:pms/ui/tenant_portal/tenant_providers.dart';
import 'package:pms/ui/tenants/my_lease_page.dart';

/// Reports a problem in the tenant's home. Returns the new repair's ID.
Future<String?> openMyRepairForm(BuildContext context, String organisationId) =>
    Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (_) => MyRepairFormScreen(organisationId: organisationId),
      ),
    );

/// A problem in the unit of one of the tenant's running leases with this
/// landlord, sent at once: the tenant side needs a connection.
class MyRepairFormScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  ConsumerState<MyRepairFormScreen> createState() => _MyRepairFormState();
}

class _MyRepairFormState extends ConsumerState<MyRepairFormScreen> {
  final _form = GlobalKey<FormState>();
  final _draft = RepairDetailsDraft();
  // One key for this report: a retry after a lost answer reports it once.
  final String _key = OutboxRepository.temporaryId();
  String? _leaseId;
  var _sending = false;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _send(String leaseId) async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      final details = _draft.details;
      final repair = await ref
          .read(maintenanceApiProvider)
          .report(
            leaseId: leaseId,
            category: details.category,
            urgency: details.urgency,
            description: details.description,
            mayEnter: details.mayEnter,
            visitTimes: details.visitTimes,
            idempotencyKey: _key,
          );
      if (mounted) Navigator.of(context).pop(repair.id);
    } on Exception catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final leases = [
      for (final lease in leasesWith(
        ref.watch(myLeasesProvider).value ?? const [],
        widget.organisationId,
      ))
        if (lease.endedOn == null) lease,
    ];
    final leaseId = _leaseId ?? (leases.length == 1 ? leases.single.id : null);
    return FormTemplate(
      title: texts.repairReport,
      formKey: _form,
      fields: [
        if (leases.length > 1)
          DropdownButtonFormField<String>(
            initialValue: leaseId,
            isExpanded: true,
            decoration: InputDecoration(labelText: texts.repairFieldWhere),
            items: [
              for (final lease in leases)
                DropdownMenuItem(value: lease.id, child: Text(lease.place)),
            ],
            onChanged: (id) => setState(() => _leaseId = id),
            validator: (id) => id == null ? texts.fieldRequired : null,
          ),
        ...repairDetailsFields(
          texts,
          _draft,
          onChanged: () => setState(() {}),
          mine: true,
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _sending || leaseId == null
            ? null
            : () => unawaited(_send(leaseId)),
        child: Text(texts.repairSend),
      ),
    );
  }
}
