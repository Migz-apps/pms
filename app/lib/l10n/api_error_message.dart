import 'package:dio/dio.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

/// What to tell people when an API call fails, from the stable error codes
/// in the server's problem details (backend core/api/errors.py).
String apiErrorMessage(Object error, AppLocalizations texts) {
  if (error is! DioException) return texts.errorSomethingWrong;
  final body = error.response?.data;
  if (body is! Map<String, dynamic>) {
    return error.response == null
        ? texts.serverUnreachable
        : texts.errorSomethingWrong;
  }
  final codes = {
    body['code'],
    for (final detail in (body['errors'] as List<dynamic>? ?? const []))
      (detail as Map<String, dynamic>)['code'],
  };
  for (final MapEntry(key: code, value: message) in {
    'invalid_code': texts.errorInvalidCode,
    'too_many_codes': texts.errorTooManyCodes,
    'country_not_supported': texts.errorCountryNotSupported,
    'invalid_phone': texts.errorInvalidPhone,
    'invalid_email': texts.errorInvalidEmail,
    'account_suspended': texts.accountSuspended,
    'landlord_not_found': texts.landlordNotFound,
    'tenant_request_exists': texts.alreadyAsked,
    'contact_in_use': texts.contactInUse,
    'already_member': texts.alreadyMember,
    'transfer_ownership_first': texts.transferOwnershipFirst,
    'invalid_invitation': texts.invitationInvalid,
    'too_many_invitation_tries': texts.invitationTooManyTries,
    'already_tenant': texts.alreadyTenant,
    'already_linked': texts.tenantAlreadyLinked,
    'contact_taken': texts.tenantContactTaken,
    // A record made offline that the server has not received yet.
    'does_not_exist': texts.notSyncedYet,
    'invalid_document': texts.documentInvalid,
    'invalid_pdf': texts.documentInvalid,
    'pdf_active_content': texts.documentInvalid,
    'pdf_encrypted': texts.pdfEncrypted,
    'document_too_large': texts.documentTooLarge,
    'too_many_pages': texts.documentTooLarge,
    'too_many_documents': texts.tooManyDocuments,
    'lease_ended': texts.leaseHasEnded,
  }.entries) {
    if (codes.contains(code)) return message;
  }
  return texts.errorSomethingWrong;
}

/// How long the server asks to wait before trying again (HTTP 429 and its
/// Retry-After header), or null when it did not ask.
Duration? retryAfterOf(Object error) {
  if (error is! DioException) return null;
  final seconds = int.tryParse(
    error.response?.headers.value('retry-after') ?? '',
  );
  return seconds == null ? null : Duration(seconds: seconds);
}
