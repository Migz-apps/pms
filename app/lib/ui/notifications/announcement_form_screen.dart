import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/connection_check.dart';
import 'package:pms/data/services/notification_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/notifications/announcements_page.dart';
import 'package:pms/ui/properties/property_providers.dart';

const _titleLength = 100;
const _bodyLength = 1000;

/// Writing to the tenants of one building or all of them. Online only: the
/// number of people it reaches is shown before sending, and it cannot be
/// changed once sent.
class AnnouncementFormScreen extends ConsumerStatefulWidget {
  const new({required this.organisationId, super.key});

  final String organisationId;

  @override
  ConsumerState<AnnouncementFormScreen> createState() =>
      _AnnouncementFormScreenState();
}

class _AnnouncementFormScreenState
    extends ConsumerState<AnnouncementFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  // The same key for every retry of this announcement: sent once.
  final String _idempotencyKey = OutboxRepository.temporaryId();
  String? _buildingId;
  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  String? _required(String? value, AppLocalizations texts) =>
      (value ?? '').trim().isEmpty ? texts.fieldRequired : null;

  Future<void> _send() async {
    final texts = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _sending = true);
    try {
      if (!await ref.read(connectionCheckProvider).canReachServer()) {
        messenger.showSnackBar(
          SnackBar(content: Text(texts.announceNeedsConnection)),
        );
        return;
      }
      final api = ref.read(notificationApiProvider);
      final count = await api.recipientCount(
        widget.organisationId,
        _buildingId,
      );
      if (!mounted) return;
      if (count == 0) {
        messenger.showSnackBar(SnackBar(content: Text(texts.announceNobody)));
        return;
      }
      final confirmed = await showConfirmDialog(
        context,
        title: texts.announceConfirm(count),
        message: texts.announceConfirmText,
        confirmLabel: texts.announceSend,
      );
      if (!confirmed || !mounted) return;
      await api.announce(
        widget.organisationId,
        buildingId: _buildingId,
        title: _title.text.trim(),
        body: _body.text.trim(),
        idempotencyKey: _idempotencyKey,
      );
      ref.invalidate(sentAnnouncementsProvider(widget.organisationId));
      messenger.showSnackBar(SnackBar(content: Text(texts.announceSent)));
      if (mounted) Navigator.of(context).pop();
    } on Exception catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final buildings =
        (ref.watch(buildingsProvider(widget.organisationId)).value ?? [])
            .where((building) => !building.archived)
            .toList();
    return FormTemplate(
      formKey: _form,
      title: texts.announceNew,
      fields: [
        DropdownButtonFormField<String?>(
          initialValue: _buildingId,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.announceTo),
          items: [
            DropdownMenuItem(child: Text(texts.announceAllBuildings)),
            for (final building in buildings)
              DropdownMenuItem(value: building.id, child: Text(building.name)),
          ],
          onChanged: (id) => setState(() => _buildingId = id),
        ),
        TextFormField(
          controller: _title,
          maxLength: _titleLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: texts.announceTitleField),
          validator: (value) => _required(value, texts),
        ),
        TextFormField(
          controller: _body,
          maxLength: _bodyLength,
          minLines: 4,
          maxLines: 10,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: texts.announceBody),
          validator: (value) => _required(value, texts),
        ),
      ],
      primaryAction: FilledButton(
        onPressed: _sending ? null : () => unawaited(_send()),
        child: Text(texts.announceSend),
      ),
    );
  }
}
