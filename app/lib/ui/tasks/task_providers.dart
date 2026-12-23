import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/task.dart';
import 'package:pms/data/repositories/task_repository.dart';
import 'package:pms/data/services/property_api.dart';
import 'package:pms/data/services/session.dart';
import 'package:pms/data/services/team_api.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

final StreamProviderFamily<List<LocalTask>, String> tasksProvider =
    StreamProvider.autoDispose.family<List<LocalTask>, String>(
      (ref, organisationId) =>
          ref.watch(taskRepositoryProvider).watchTasks(organisationId),
    );

final StreamProviderFamily<LocalTask?, String> taskProvider = StreamProvider
    .autoDispose
    .family<LocalTask?, String>(
      (ref, id) => ref.watch(taskRepositoryProvider).watchTask(id),
    );

final StreamProviderFamily<List<LocalTaskUpdate>, String> taskUpdatesProvider =
    StreamProvider.autoDispose.family<List<LocalTaskUpdate>, String>(
      (ref, taskId) => ref.watch(taskRepositoryProvider).watchUpdates(taskId),
    );

final StreamProviderFamily<List<LocalTaskPhoto>, String> taskPhotosProvider =
    StreamProvider.autoDispose.family<List<LocalTaskPhoto>, String>(
      (ref, taskId) => ref.watch(taskRepositoryProvider).watchPhotos(taskId),
    );

/// Open tasks first, the soonest due at the top (those without a date last);
/// then the closed ones, newest first.
List<LocalTask> tasksInOrder(List<LocalTask> tasks) {
  int rank(LocalTask task) => task.status == TaskStatus.open.value ? 0 : 1;
  return [...tasks]..sort((a, b) {
    final byStatus = rank(a).compareTo(rank(b));
    if (byStatus != 0) return byStatus;
    if (rank(a) == 0) {
      final byDue = (a.dueOn ?? '9999').compareTo(b.dueOn ?? '9999');
      if (byDue != 0) return byDue;
    }
    return b.createdAt.compareTo(a.createdAt);
  });
}

/// Where it is: "Building · Unit", or the building alone.
String taskPlace(LocalTask task) => task.unitName.isEmpty
    ? task.buildingName
    : '${task.buildingName} · ${task.unitName}';

/// When it is due as the app writes dates, and whether that day has passed.
(String, bool)? taskDue(LocalTask task) {
  final due = parseOptionalDate(task.dueOn);
  if (due == null) return null;
  return (dayText(due), due.isBefore(today()));
}

/// Thumbnails of task photos, fetched with the person's token.
List<PhotoTile> taskPhotoTiles(
  WidgetRef ref,
  AppLocalizations texts,
  List<LocalTaskPhoto> photos, {
  bool thumbnail = true,
}) {
  final token = ref.read(sessionProvider).token;
  return [
    for (final (index, photo) in photos.indexed)
      PhotoTile(
        image: NetworkImage(
          TeamApi.taskPhotoUrl(photo.id, thumbnail: thumbnail),
          headers: photoHeaders(token, photo.organisationId),
        ),
        semanticLabel: texts.photoLabel(index + 1),
      ),
  ];
}
