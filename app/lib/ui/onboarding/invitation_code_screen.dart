import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/access_repository.dart';
import 'package:pms/data/services/tenancy_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/themes/typography.dart';

// "ABCD-EFGH": 8 characters, grouped by four as landlords read them out.
const _codeLength = 8;
const _codeSpacing = 4.0;

Future<void> openInvitationCode(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const InvitationCodeScreen()));

/// A tenant joins their landlord with the code the landlord gave them. Once
/// it works, the tenant portal opens by itself.
class InvitationCodeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<InvitationCodeScreen> createState() =>
      _InvitationCodeScreenState();
}

class _InvitationCodeScreenState extends ConsumerState<InvitationCodeScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Letters and digits only, the way the server compares codes.
  String get _typed => _code.text.replaceAll(RegExp('[^A-Z0-9]'), '');

  Future<void> _join() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(tenancyApiProvider).redeemInvitation(_typed);
      // The new tenant role opens the tenant portal in place of this page.
      await ref.read(accessProvider.notifier).refresh();
    } on Object catch (error) {
      if (mounted) setState(() => _error = apiErrorMessage(error, texts));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FormTemplate(
      title: texts.invitationCodeTitle,
      formKey: _form,
      fields: [
        Text(texts.invitationCodeIntro),
        TextFormField(
          controller: _code,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            _UpperCase(),
            FilteringTextInputFormatter.allow(RegExp('[A-Z0-9 -]')),
          ],
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: _codeSpacing,
            fontFeatures: tabularFigures,
          ),
          decoration: InputDecoration(
            labelText: texts.invitationCodeLabel,
            hintText: 'ABCD-EFGH',
            errorText: _error,
            errorMaxLines: 3,
          ),
          validator: (_) =>
              _typed.length == _codeLength ? null : texts.invitationCodeLength,
          onFieldSubmitted: (_) => unawaited(_join()),
        ),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _busy ? null : () => unawaited(_join()),
        child: Text(texts.joinLandlord),
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
