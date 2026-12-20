import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/app_notification.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/data/sync/sync_scheduler.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/notifications/notification_texts.dart';
import 'package:pms/ui/notifications/open_notification.dart';

/// One notification in full, opened from the inbox or from a push: its text,
/// what it leads to, and for a refused offline change what was typed, to
/// apply again.
class NotificationScreen extends ConsumerStatefulWidget {
  const new({
    required this.notificationId,
    required this.portal,
    required this.canManage,
    super.key,
  });

  final String notificationId;
  final Portal portal;
  final bool canManage;

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  bool _sentAgain = false;
  bool _marked = false;

  @override
  void initState() {
    super.initState();
    ref.read(syncSchedulerProvider).requestSoon();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final inbox = ref.watch(inboxProvider);
    final matches = (inbox.value ?? const <AppNotification>[]).where(
      (item) => item.id == widget.notificationId,
    );
    if (matches.isEmpty) {
      // Opened from a push before sync brought it: it shows once it arrives.
      return Scaffold(appBar: AppBar(), body: const LoadingState());
    }
    final notification = matches.first;
    if (notification.unread && !_marked) {
      _marked = true;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(
          ref.read(notificationRepositoryProvider).markRead(notification),
        ),
      );
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    final (title, body) = notificationText(texts, locale, notification);
    final target = targetOf(
      context,
      notification,
      portal: widget.portal,
      canManage: widget.canManage,
    );
    final sender = [
      notification.text('organisation_name'),
      notification.text('building_name'),
    ].where((part) => part.isNotEmpty).join(' · ');
    return DetailTemplate(
      title: title,
      sections: [
        SectionCard(
          title: notificationTime(
            context,
            notification.createdAt,
            DateTime.now(),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notification.kind == NotificationKind.announcement &&
                  sender.isNotEmpty) ...[
                Text(texts.notifAnnouncementFrom(sender)),
                const SizedBox(height: Spacing.sm),
              ],
              Text(body),
              if (target != null) ...[
                const SizedBox(height: Spacing.lg),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.tonal(
                    onPressed: target,
                    child: Text(texts.notifOpen),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (notification.kind == NotificationKind.changeRefused)
          _refused(texts, locale, notification),
      ],
    );
  }

  Widget _refused(
    AppLocalizations texts,
    String locale,
    AppNotification notification,
  ) {
    final refused = notification.refused;
    return SectionCard(
      title: texts.notifYouEntered,
      child: refused == null
          ? Text(texts.notifRefusedGone)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final MapEntry(:key, :value) in refused.$1.entries)
                  FactRow(
                    label: _fieldLabel(texts, key),
                    value: _value(value, locale),
                  ),
                const SizedBox(height: Spacing.md),
                if (_sentAgain)
                  Text(texts.notifAppliedAgain)
                else
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      onPressed: () => unawaited(_applyAgain(notification)),
                      child: Text(texts.notifApplyAgain),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _applyAgain(AppNotification notification) async {
    final sent = await ref
        .read(notificationRepositoryProvider)
        .applyAgain(notification);
    if (mounted && sent) setState(() => _sentAgain = true);
  }
}

/// A field the phone can change offline, named as on its form. Any other field
/// reads as the server names it: "rent_period_months" -> "Rent period months".
String _fieldLabel(AppLocalizations texts, String name) => switch (name) {
  'name' => texts.notifFieldName,
  'address' => texts.importFieldBuildingAddress,
  'landmark' => texts.landmark,
  'latitude' || 'longitude' => texts.locationTitle,
  'archived' => texts.archived,
  'level' => texts.floorLevel,
  'floor' => texts.floorLabel,
  'unit_type' => texts.unitType,
  'size_m2' => texts.sizeLabel,
  'bedrooms' => texts.bedrooms,
  'bathrooms' => texts.bathrooms,
  'furnished' => texts.furnished,
  'private_bathroom' => texts.privateBathroom,
  'street_facing' => texts.streetFacing,
  'covered' => texts.covered,
  'notes' => texts.importFieldNotes,
  'full_name' => texts.tenantName,
  'phone' => texts.phoneLabel,
  'email' => texts.emailLabel,
  'start_date' => texts.leaseStart,
  'end_date' => texts.leaseEnd,
  'ended_on' => texts.notifFieldEndedOn,
  'rent' => texts.leaseRent,
  'rent_period_months' => texts.importFieldRentPeriod,
  'due_day' => texts.leaseDueDay,
  'deposit' => texts.leaseDeposit,
  'notice_days' => texts.leaseNotice,
  'late_fee_kind' => texts.lateFee,
  'late_fee_amount' => texts.lateFeeAmount,
  'late_fee_percent' => texts.lateFeePercentOfUnpaid,
  'late_fee_grace_days' => texts.lateFeeGraceDays,
  _ => _readable(name),
};

String _readable(String name) {
  final words = name.replaceAll('_', ' ');
  return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
}

String _value(Object? value, String locale) => switch (value) {
  null => '–',
  {'amount': final String amount, 'currency': final String currency} =>
    Money.fromText(amount, currency).format(locale),
  _ => '$value',
};
