import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/notification_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/repair_tile.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/maintenance/repair_form_screen.dart';
import 'package:pms/ui/maintenance/repair_texts.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The Repairs section for owners, managers and staff: open repairs first,
/// the most urgent at the top, or the closed ones. Repairs with unread news
/// are marked. Anyone can report a problem, also offline.
class RepairsPage extends ConsumerStatefulWidget {
  const new({required this.organisationId, required this.title, super.key});

  final String organisationId;
  final String title;

  @override
  ConsumerState<RepairsPage> createState() => _RepairsPageState();
}

class _RepairsPageState extends ConsumerState<RepairsPage> {
  var _open = true;

  void _show(String id) =>
      unawaited(context.push('/${Destination.repairs.segment}/$id'));

  Future<void> _report() async {
    final id = await openRepairForm(context, widget.organisationId);
    if (id != null && mounted) _show(id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(repairsProvider(widget.organisationId));
    final buildings =
        ref.watch(buildingsProvider(widget.organisationId)).value ?? const [];
    final units =
        ref.watch(organisationUnitsProvider(widget.organisationId)).value ??
        const [];
    final news = ref.watch(repairsWithNewsProvider);
    final all = repairsInOrder(found.value ?? const <LocalRepair>[]);
    bool isOpen(LocalRepair repair) =>
        RepairStatus.fromValue(repair.status).open;
    final openCount = all.where(isOpen).length;
    final shown = [
      for (final repair in all)
        if (isOpen(repair) == _open) repair,
    ];
    return ListTemplate(
      title: widget.title,
      itemCount: shown.length,
      isLoading: found.isLoading && !found.hasValue,
      leading: [
        if (all.isNotEmpty)
          ChoiceChipsField<bool>(
            label: texts.billingShow,
            options: [
              ChipOption(value: true, label: texts.repairsOpen(openCount)),
              ChipOption(
                value: false,
                label: texts.repairsClosed(all.length - openCount),
              ),
            ],
            selected: _open,
            onSelected: (open) => setState(() => _open = open),
          ),
      ],
      empty: all.isEmpty
          ? EmptyState(
              icon: Icons.build_outlined,
              title: texts.repairsEmptyTitle,
              message: texts.repairsEmptyText,
            )
          : EmptyState(
              icon: Icons.task_alt,
              title: _open ? texts.repairsEmptyTitle : texts.repairsNoneClosed,
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_report()),
        icon: const Icon(Icons.add),
        label: Text(texts.repairReport),
      ),
      itemBuilder: (context, index) {
        final repair = shown[index];
        return RepairTile(
          title: repairCategoryText(texts, repair.category),
          detail: [
            repairPlace(texts, repair, buildings, units),
            dayText(DateTime.fromMillisecondsSinceEpoch(repair.createdAt)),
          ].join(' · '),
          status: RepairStatus.fromValue(repair.status),
          urgency: RepairUrgency.fromValue(repair.urgency),
          unread: news.contains(repair.id),
          onTap: () => _show(repair.id),
        );
      },
    );
  }
}
