import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/models/task.dart';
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
import 'package:pms/ui/tasks/task_providers.dart';
import 'package:pms/ui/tasks/tasks_page.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// What staff work on, in one page: the tasks given to them and the repairs
/// of their buildings, each open first. Counts are of what is still open.
/// They report problems from here, also offline.
class MyWorkPage extends ConsumerStatefulWidget {
  const new({required this.organisationId, required this.title, super.key});

  final String organisationId;
  final String title;

  @override
  ConsumerState<MyWorkPage> createState() => _MyWorkPageState();
}

class _MyWorkPageState extends ConsumerState<MyWorkPage> {
  var _tasks = true;

  String get _section => '/${Destination.work.segment}';

  void _show(String kind, String id) =>
      unawaited(context.push('$_section/$kind/$id'));

  Future<void> _report() async {
    final id = await openRepairForm(context, widget.organisationId);
    if (id != null && mounted) _show('repairs', id);
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final organisationId = widget.organisationId;
    final tasksFound = ref.watch(tasksProvider(organisationId));
    final repairsFound = ref.watch(repairsProvider(organisationId));
    final tasks = tasksInOrder(tasksFound.value ?? const <LocalTask>[]);
    final repairs = repairsInOrder(repairsFound.value ?? const <LocalRepair>[]);
    final openTasks = tasks.where((t) => t.status == TaskStatus.open.value);
    final openRepairs = repairs.where(
      (r) => RepairStatus.fromValue(r.status).open,
    );
    final taskNews = ref.watch(tasksWithNewsProvider);
    final repairNews = ref.watch(repairsWithNewsProvider);
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final count = _tasks ? tasks.length : repairs.length;
    return ListTemplate(
      title: widget.title,
      itemCount: count,
      isLoading:
          (tasksFound.isLoading && !tasksFound.hasValue) ||
          (repairsFound.isLoading && !repairsFound.hasValue),
      leading: [
        ChoiceChipsField<bool>(
          label: texts.billingShow,
          options: [
            ChipOption(value: true, label: texts.myWorkTasks(openTasks.length)),
            ChipOption(
              value: false,
              label: texts.myWorkRepairs(openRepairs.length),
            ),
          ],
          selected: _tasks,
          onSelected: (tasks) => setState(() => _tasks = tasks),
        ),
      ],
      empty: EmptyState(
        icon: _tasks ? Icons.task_alt : Icons.build_outlined,
        title: texts.myWorkEmpty,
      ),
      floatingActionButton: _tasks
          ? null
          : FloatingActionButton.extended(
              onPressed: () => unawaited(_report()),
              icon: const Icon(Icons.add),
              label: Text(texts.repairReport),
            ),
      itemBuilder: (context, index) {
        if (_tasks) {
          final task = tasks[index];
          return taskTileOf(
            task,
            taskNews,
            showAssignee: false,
            onTap: () => _show('tasks', task.id),
          );
        }
        final repair = repairs[index];
        return RepairTile(
          title: repairCategoryText(texts, repair.category),
          detail: [
            repairPlace(texts, repair, buildings, units),
            dayText(DateTime.fromMillisecondsSinceEpoch(repair.createdAt)),
          ].join(' · '),
          status: RepairStatus.fromValue(repair.status),
          urgency: RepairUrgency.fromValue(repair.urgency),
          unread: repairNews.contains(repair.id),
          onTap: () => _show('repairs', repair.id),
        );
      },
    );
  }
}
