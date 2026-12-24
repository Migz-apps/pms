import 'package:dio/dio.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

/// What to tell a team member when a console call fails: the console's own
/// error codes, the server's English message when it explains a refusal
/// (such as why a password is too weak), otherwise the app's usual texts.
String consoleErrorMessage(Object error, AppLocalizations texts) {
  if (error is DioException) {
    final body = error.response?.data;
    if (body is Map<String, dynamic>) {
      final details = [
        for (final detail in (body['errors'] as List<dynamic>? ?? const []))
          detail as Map<String, dynamic>,
      ];
      final codes = {body['code'], for (final d in details) d['code']};
      if (codes.contains('wrong_password')) return texts.consoleWrongPassword;
      if (codes.contains('too_many_tries')) return texts.consoleTooManyTries;
      final explained = {
        'weak_password',
        'already_in_team',
        'has_other_roles',
        'account_not_usable',
        'founding_owner',
        'above_newest_build',
        'platform_account',
        'not_pending',
        'reason_required',
        'already_landlord',
        'application_pending',
      };
      if (codes.any(explained.contains)) {
        final messages = [
          for (final d in details) d['message'] ?? d['detail'],
          if (details.isEmpty) body['detail'],
        ].whereType<String>();
        if (messages.isNotEmpty) return messages.join(' ');
      }
    }
  }
  return apiErrorMessage(error, texts);
}
