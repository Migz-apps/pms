import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

// Rwandan mobile numbers differ in their last 9 digits, whether written
// "0788 123 456" or "+250 788 123 456".
const _significantDigits = 9;

/// The landlord's answer to "who is this person?": one of their tenant
/// records, or a new one ([tenantId] null).
class TenantRecordChoice {
  const new(this.tenantId);

  final String? tenantId;
}

/// Asks which tenant record the person asking to join is, among [candidates]
/// (records nobody uses yet). Records with the same phone number or email
/// come first. Null when the landlord cancelled.
Future<TenantRecordChoice?> chooseTenantRecord(
  BuildContext context,
  TenantRequest request,
  List<LocalTenant> candidates,
) {
  final matching = [
    for (final tenant in candidates)
      if (sameContact(request.contact, tenant)) tenant,
  ];
  final others = [
    for (final tenant in candidates)
      if (!matching.contains(tenant)) tenant,
  ];
  return showDialog<TenantRecordChoice>(
    context: context,
    builder: (context) {
      final texts = AppLocalizations.of(context);
      Widget option(LocalTenant tenant, {required bool match}) =>
          SimpleDialogOption(
            onPressed: () =>
                Navigator.of(context).pop(TenantRecordChoice(tenant.id)),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(match ? Icons.how_to_reg : Icons.person_outline),
              title: Text(tenant.fullName),
              subtitle: Text(
                [
                  if (match) texts.sameContact,
                  ?tenant.phone,
                  ?tenant.email,
                ].join(' · '),
              ),
            ),
          );
      return SimpleDialog(
        title: Text(texts.linkRequestTitle(request.fullName)),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
            child: Text(texts.linkRequestText),
          ),
          for (final tenant in matching) option(tenant, match: true),
          for (final tenant in others) option(tenant, match: false),
          SimpleDialogOption(
            onPressed: () =>
                Navigator.of(context).pop(const TenantRecordChoice(null)),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_add_alt_outlined),
              title: Text(texts.newTenantRecord),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(texts.cancel),
          ),
        ],
      );
    },
  );
}

/// Whether [contact] (a phone number or an email) is the tenant's.
bool sameContact(String contact, LocalTenant tenant) {
  final email = contact.trim().toLowerCase();
  if (email.contains('@')) return email == tenant.email?.toLowerCase();
  final digits = _lastDigits(contact);
  return digits.length == _significantDigits &&
      digits == _lastDigits(tenant.phone ?? '');
}

String _lastDigits(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  return digits.length <= _significantDigits
      ? digits
      : digits.substring(digits.length - _significantDigits);
}
