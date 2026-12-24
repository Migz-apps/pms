import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_figures.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/data/repositories/console_session.dart';
import 'package:pms/data/services/console_records_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/console/console_widgets.dart';
import 'package:pms/ui/console/sign_in/console_errors.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/section_card.dart';

final FutureProvider<AppVersions> consoleAppVersionsProvider =
    FutureProvider.autoDispose<AppVersions>(
      (ref) => ref.read(consoleRecordsApiProvider).appVersions(),
    );

const appPlatforms = ['android', 'ios'];

String platformLabel(AppLocalizations texts, String platform) =>
    platform == 'ios' ? texts.consoleSourceIos : texts.consoleSourceAndroid;

String versionLabel(AppLocalizations texts, VersionCount count) =>
    count.platform.isEmpty
    ? texts.consoleVersionNotReported
    : '${platformLabel(texts, count.platform)} ${count.version} '
          '(${count.build})';

/// The phone app versions in use (counted weekly) and, per platform, the
/// oldest build still allowed: older apps are asked to update.
class AppVersionsPage extends ConsumerWidget {
  const new({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final canSet = ref.watch(
      consoleCanProvider(ConsolePermission.setMinimumVersion),
    );
    return DetailTemplate(
      title: title,
      onRefresh: () => ref.refresh(consoleAppVersionsProvider.future),
      sections: asyncSections(
        context,
        ref.watch(consoleAppVersionsProvider),
        onRetry: () => ref.invalidate(consoleAppVersionsProvider),
        data: (versions) => [
          for (final platform in appPlatforms)
            SectionCard(
              title: platformLabel(texts, platform),
              action: canSet
                  ? TextButton(
                      onPressed: () => unawaited(
                        _setMinimum(context, ref, platform, versions),
                      ),
                      child: Text(texts.consoleSetMinimum),
                    )
                  : null,
              child: Column(
                children: [
                  FactRow(
                    label: texts.consoleMinimumVersion,
                    value: switch (versions.minimums[platform]) {
                      final minimum? => texts.consoleMinimumSet(
                        '${minimum.version} (${minimum.build})',
                        dayLabel(minimum.setAt),
                      ),
                      null => texts.consoleNoMinimum,
                    },
                  ),
                  FactRow(
                    label: texts.consoleNewestBuild,
                    value: '${versions.newestBuilds[platform] ?? '–'}',
                  ),
                ],
              ),
            ),
          for (final week in versions.history.reversed)
            SectionCard(
              title: texts.consoleWeekOf(dayLabel(week.week)),
              child: Column(
                children: [
                  for (final count in week.counts)
                    FactRow(
                      label: versionLabel(texts, count),
                      value: texts.consoleDevices(count.devices),
                    ),
                ],
              ),
            ),
          if (versions.history.isEmpty)
            SectionCard(
              title: texts.consoleVersionsInUse,
              child: Text(texts.consoleNotCountedYet),
            ),
        ],
      ),
    );
  }

  Future<void> _setMinimum(
    BuildContext context,
    WidgetRef ref,
    String platform,
    AppVersions versions,
  ) async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final choice = await showDialog<({int? build, String version})>(
      context: context,
      builder: (_) => _MinimumDialog(
        platform: platformLabel(texts, platform),
        newest: versions.newestBuilds[platform],
        current: versions.minimums[platform],
      ),
    );
    if (choice == null) return;
    try {
      await ref
          .read(consoleRecordsApiProvider)
          .setMinimumVersion(
            platform,
            build: choice.build,
            version: choice.version,
          );
      ref.invalidate(consoleAppVersionsProvider);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(consoleErrorMessage(error, texts))),
      );
    }
  }
}

/// The oldest build allowed on one platform, or none.
class _MinimumDialog extends StatefulWidget {
  const new({
    required this.platform,
    required this.newest,
    required this.current,
  });

  final String platform;
  final int? newest;
  final MinimumVersion? current;

  @override
  State<_MinimumDialog> createState() => _MinimumDialogState();
}

class _MinimumDialogState extends State<_MinimumDialog> {
  final _form = GlobalKey<FormState>();
  late final _build = TextEditingController(
    text: widget.current?.build.toString() ?? '',
  );
  late final _version = TextEditingController(
    text: widget.current?.version ?? '',
  );

  @override
  void dispose() {
    _build.dispose();
    _version.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final newest = widget.newest;
    return AlertDialog(
      title: Text(texts.consoleMinimumFor(widget.platform)),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(texts.consoleMinimumWarning),
            const SizedBox(height: Spacing.lg),
            TextFormField(
              controller: _build,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: texts.consoleBuildNumber,
                helperText: newest == null
                    ? texts.consoleNoBuildReported
                    : texts.consoleNewestBuildIs(newest),
              ),
              validator: (value) {
                final build = int.tryParse(value ?? '');
                if (build == null || build < 1) return texts.fieldRequired;
                if (newest == null || build > newest) {
                  return texts.consoleAboveNewest;
                }
                return null;
              },
            ),
            TextFormField(
              controller: _version,
              decoration: InputDecoration(labelText: texts.consoleVersionName),
            ),
          ],
        ),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            onPressed: () =>
                Navigator.of(context).pop((build: null, version: '')),
            child: Text(texts.consoleRemoveMinimum),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.of(context).pop((
              build: int.parse(_build.text),
              version: _version.text.trim(),
            ));
          },
          child: Text(texts.consoleSetMinimum),
        ),
      ],
    );
  }
}
