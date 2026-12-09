import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/access.dart';
import 'package:pms/data/services/account_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/empty_state.dart';

/// Requests waiting to join an organisation as a tenant. Online only: they
/// are not kept on the phone.
final FutureProviderFamily<List<TenantRequest>, String>
incomingTenantRequestsProvider = FutureProvider.autoDispose
    .family<List<TenantRequest>, String>(
      (ref, organisationId) =>
          ref.read(accountApiProvider).incomingTenantRequests(organisationId),
    );

/// The landlord portal's Tenants page until tenant records arrive (step 6):
/// people asking to join, to accept or decline.
class TenantRequestsPage extends ConsumerWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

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
      itemBuilder: (context, index) =>
          _RequestTile(organisationId: organisationId, request: items[index]),
    );
  }
}

class _RequestTile extends ConsumerWidget {
  const new({required this.organisationId, required this.request});

  final String organisationId;
  final TenantRequest request;

  Future<void> _answer(
    BuildContext context,
    WidgetRef ref, {
    required bool accept,
  }) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(accountApiProvider)
          .answerTenantRequest(organisationId, request.id, accept: accept);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
    ref.invalidate(incomingTenantRequestsProvider);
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
