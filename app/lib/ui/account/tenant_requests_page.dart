import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/repositories/tenant_repository.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/tenants/link_request_dialog.dart';

/// Requests waiting to join an organisation as a tenant. Online only: they
/// are not kept on the phone.
final FutureProviderFamily<List<TenantRequest>, String>
incomingTenantRequestsProvider = FutureProvider.autoDispose
    .family<List<TenantRequest>, String>(
      (ref, organisationId) =>
          ref.read(accountApiProvider).incomingTenantRequests(organisationId),
    );

/// Every request to join, when there are more than the Tenants page shows.
class TenantRequestsPage extends ConsumerWidget {
  const new({required this.organisationId, this.tenants = const [], super.key});

  final String organisationId;

  /// The landlord's tenant records, offered when accepting.
  final List<LocalTenant> tenants;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final requests = ref.watch(incomingTenantRequestsProvider(organisationId));
    final items = requests.value ?? const <TenantRequest>[];
    return ListTemplate(
      title: texts.tenantRequestsIncomingTitle,
      itemCount: items.length,
      isLoading: requests.isLoading && !requests.hasValue,
      errorMessage: requests.hasError
          ? apiErrorMessage(requests.error!, texts)
          : null,
      onRetry: () => ref.invalidate(incomingTenantRequestsProvider),
      empty: EmptyState(
        icon: Icons.mark_email_unread_outlined,
        title: texts.noTenantRequests,
        message: texts.noTenantRequestsText,
      ),
      itemBuilder: (context, index) => TenantRequestTile(
        organisationId: organisationId,
        request: items[index],
        tenants: tenants,
      ),
    );
  }
}

/// A request to join, to accept or decline. Accepting links the person to
/// the tenant record the landlord already made for them, or to a new one.
class TenantRequestTile extends ConsumerWidget {
  const new({
    required this.organisationId,
    required this.request,
    required this.tenants,
    super.key,
  });

  final String organisationId;
  final TenantRequest request;

  /// The landlord's tenant records, offered when accepting.
  final List<LocalTenant> tenants;

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref, {
    required bool accept,
  }) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String? tenantId;
    if (accept) {
      final candidates = [
        for (final tenant in tenants)
          if (!tenant.linked && !tenant.archived) tenant,
      ];
      if (candidates.isNotEmpty) {
        final choice = await chooseTenantRecord(context, request, candidates);
        if (choice == null) return;
        tenantId = choice.tenantId;
      }
      if (await _waitsForSync(ref, tenantId)) {
        messenger.showSnackBar(SnackBar(content: Text(texts.notSyncedYet)));
        ref.read(syncSchedulerProvider).requestSoon();
        return;
      }
    }
    try {
      if (tenantId != null) {
        await ref
            .read(tenancyApiProvider)
            .acceptTenantRequest(
              organisationId,
              request.id,
              tenantId: tenantId,
            );
      } else {
        await ref
            .read(accountApiProvider)
            .answerTenantRequest(organisationId, request.id, accept: accept);
      }
      // The linked or new tenant record arrives with the next sync.
      if (accept) ref.read(syncSchedulerProvider).requestSoon();
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
    ref.invalidate(incomingTenantRequestsProvider);
  }

  /// Whether accepting needs a tenant record the phone has not sent yet: the
  /// one chosen, or, for a new record, one with the person's phone or email,
  /// which the server would refuse as a duplicate once it arrives.
  Future<bool> _waitsForSync(WidgetRef ref, String? tenantId) async {
    final unsent = await ref.read(tenantRepositoryProvider).unsentTenantIds();
    if (tenantId != null) return unsent.contains(tenantId);
    return tenants.any(
      (tenant) =>
          unsent.contains(tenant.id) && sameContact(request.contact, tenant),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: Text(request.fullName),
            subtitle: Text(
              [
                request.contact,
                request.message,
              ].where((part) => part.isNotEmpty).join('\n'),
            ),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            spacing: Spacing.sm,
            children: [
              OutlinedButton(
                onPressed: () => _answer(context, ref, accept: false),
                child: Text(texts.decline),
              ),
              FilledButton(
                onPressed: () => _answer(context, ref, accept: true),
                child: Text(texts.accept),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
