import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/console/sign_in/password_setup_screen.dart';
import 'package:pms/ui/console/team/team_page.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/templates/settings_template.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/settings/appearance_section.dart';

/// The console's settings: the member's account, their password, signing
/// out, and the appearance. The console is in English only, so there is no
/// language choice.
class ConsoleSettingsPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final me = ref.watch(consoleSessionProvider).value;
    return SettingsTemplate(
      title: texts.settingsTitle,
      children: [
        SectionHeader(texts.consoleAccount),
        if (me != null)
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(me.fullName),
            subtitle: Text(
              [
                me.contact,
                platformRoleLabel(texts, me.role),
                if (me.isFoundingOwner) texts.consoleFoundingOwner,
              ].join(' · '),
            ),
          ),
        ListTile(
          leading: const Icon(Icons.password_outlined),
          title: Text(texts.consoleChangePassword),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go('/${Destination.settings.segment}/password'),
        ),
        ListTile(
          leading: const Icon(Icons.logout),
          title: Text(texts.signOut),
          onTap: () =>
              unawaited(ref.read(consoleSessionProvider.notifier).signOut()),
        ),
        const AppearanceSection(),
      ],
    );
  }
}

/// A new password: the current one first. Other sessions of the account end.
class ChangePasswordPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends ConsumerState<ChangePasswordPage> {
  final _form = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _again = TextEditingController();
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final field in [_current, _password, _again]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(consoleApiProvider)
          .changePassword(_current.text, _password.text);
      messenger.showSnackBar(
        SnackBar(content: Text(texts.consolePasswordChanged)),
      );
      if (mounted) context.go('/${Destination.settings.segment}');
    } on Object catch (error) {
      if (mounted) setState(() => _error = consoleErrorMessage(error, texts));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return FormTemplate(
      title: texts.consoleChangePassword,
      formKey: _form,
      fields: [
        TextFormField(
          controller: _current,
          obscureText: true,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: texts.consoleCurrentPassword,
            errorText: _error,
            errorMaxLines: 4,
          ),
          validator: (value) =>
              (value ?? '').isEmpty ? texts.fieldRequired : null,
        ),
        TextFormField(
          controller: _password,
          obscureText: true,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: texts.consoleNewPassword,
            helperText: texts.consolePasswordRule(minPasswordLength),
          ),
          validator: (value) => (value ?? '').length < minPasswordLength
              ? texts.consolePasswordRule(minPasswordLength)
              : null,
        ),
        TextFormField(
          controller: _again,
          obscureText: true,
          decoration: InputDecoration(labelText: texts.consolePasswordAgain),
          validator: (value) =>
              value == _password.text ? null : texts.consolePasswordsDiffer,
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save()),
        child: Text(texts.consoleChangePassword),
      ),
    );
  }
}
