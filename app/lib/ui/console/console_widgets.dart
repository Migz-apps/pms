import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/console/console_me.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/list_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/maintenance/maintenance_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// The console is in English only: numbers are written the English way.
const consoleLocale = 'en';

const _kilobyte = 1024;
const _msPerSecond = 1000;

/// Counts the console's own changes (a landlord registered, a member added),
/// so the lists showing them reload.
final NotifierProvider<ConsoleChanges, int> consoleChangesProvider =
    NotifierProvider<ConsoleChanges, int>(ConsoleChanges.new);

class ConsoleChanges extends Notifier<int> {
  @override
  int build() => 0;

  void changed() => state++;
}

/// A page's sections from what it loads: [data]'s sections once loaded,
/// otherwise the loading state or the error with Retry.
List<Widget> asyncSections<T>(
  BuildContext context,
  AsyncValue<T> value, {
  required List<Widget> Function(T value) data,
  required VoidCallback onRetry,
}) => switch (value) {
  AsyncData(:final value) => data(value),
  AsyncError(:final error) => [
    ErrorState(
      message: apiErrorMessage(error, AppLocalizations.of(context)),
      onRetry: onRetry,
    ),
  ],
  _ => [const LoadingState()],
};

String countText(num value) =>
    NumberFormat.decimalPattern(consoleLocale).format(value);

/// "1.4 GB", "820 KB".
String bytesText(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var size = bytes.toDouble();
  var unit = 0;
  while (size >= _kilobyte && unit < units.length - 1) {
    size /= _kilobyte;
    unit++;
  }
  final digits = unit == 0 || size >= 100 ? 0 : 1;
  return '${size.toStringAsFixed(digits)} ${units[unit]}';
}

/// "120 ms", "2.5 s"; [slower] when the time is beyond the last band.
String msText(int? ms, {required String slower}) {
  if (ms == null) return slower;
  if (ms < _msPerSecond) return '$ms ms';
  return '${(ms / _msPerSecond).toStringAsFixed(1)} s';
}

/// "05/01/2027 09:15".
String atText(BuildContext context, DateTime at) =>
    momentText(context, at.millisecondsSinceEpoch);

/// "05/01/2027".
String dayLabel(DateTime day) => dayText(day);

/// "January 2027".
String monthLabel(DateTime month) =>
    DateFormat.yMMMM(consoleLocale).format(month);

/// "Jan", for monthly bars.
String shortMonth(DateTime month) =>
    DateFormat.MMM(consoleLocale).format(month);

/// A console list read in cursor pages: the first page, then "Load more".
class CursorPager<T> extends ChangeNotifier {
  new(this._fetch);

  final Future<CursorPage<T>> Function(String? next) _fetch;

  final items = <T>[];
  String? _next;
  bool loading = false;
  Object? error;
  var _loaded = false;

  /// A page may arrive after the list was replaced (new filters).
  var _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  bool get hasMore => _next != null;
  bool get loaded => _loaded;

  /// Loads the first page again, forgetting the others.
  Future<void> reload() async {
    items.clear();
    _next = null;
    _loaded = false;
    await _load(null);
  }

  Future<void> more() async {
    if (_next != null && !loading) await _load(_next);
  }

  Future<void> _load(String? next) async {
    loading = true;
    error = null;
    _changed();
    try {
      final page = await _fetch(next);
      items.addAll(page.items);
      _next = page.next;
      _loaded = true;
    } on Object catch (problem) {
      error = problem;
    } finally {
      loading = false;
      _changed();
    }
  }
}

/// A pager already loading its first page.
CursorPager<T> startPager<T>(
  Future<CursorPage<T>> Function(String? next) fetch,
) {
  final pager = CursorPager<T>(fetch);
  unawaited(pager.reload());
  return pager;
}

/// Replaces a page's pager (new filters): the old one is disposed once the
/// screen no longer listens to it.
CursorPager<T> replacePager<T>(
  CursorPager<T> old,
  Future<CursorPage<T>> Function(String? next) fetch,
) {
  WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  final pager = CursorPager<T>(fetch);
  unawaited(pager.reload());
  return pager;
}

/// A list page over [pager]: loading, the error with Retry, [empty] when
/// there is nothing, the rows, and "Load more" while pages remain. Rebuild it
/// when the pager changes (a ListenableBuilder around it).
Widget pagedList<T>(
  BuildContext context, {
  required String title,
  required CursorPager<T> pager,
  required Widget Function(T item) row,
  required Widget empty,
  Widget? header,
  List<Widget> actions = const [],
  Widget? floatingActionButton,
}) {
  final failed = !pager.loaded && pager.error != null;
  return ListTemplate(
    title: title,
    header: header,
    actions: actions,
    floatingActionButton: floatingActionButton,
    isLoading: !pager.loaded && !failed,
    errorMessage: failed
        ? apiErrorMessage(pager.error!, AppLocalizations.of(context))
        : null,
    onRetry: () => unawaited(pager.reload()),
    onRefresh: pager.reload,
    empty: empty,
    itemCount: pager.items.length + (pager.hasMore ? 1 : 0),
    itemBuilder: (context, index) => index < pager.items.length
        ? row(pager.items[index])
        : LoadMoreRow(pager: pager),
  );
}

/// The last row of a paged list: more rows on request.
class LoadMoreRow extends StatelessWidget {
  const new({required this.pager, super.key});

  final CursorPager<Object?> pager;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Center(
        child: pager.loading
            ? const CircularProgressIndicator()
            : TextButton(
                onPressed: () => unawaited(pager.more()),
                child: Text(texts.consoleLoadMore),
              ),
      ),
    );
  }
}
