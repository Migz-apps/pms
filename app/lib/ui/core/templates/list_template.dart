import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/templates/refreshable.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/page_states.dart';

/// A page listing items (units, tenants, payments), with an optional [header]
/// for search or filters, and loading, error and empty states. [leading]
/// widgets, such as what needs attention, scroll above the items.
///
/// On wide screens, [detail] (the selected item) shows beside the list. On
/// phones the screen opens the detail as its own page instead.
class ListTemplate extends StatelessWidget {
  const new({
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.actions = const [],
    this.header,
    this.leading = const [],
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.empty,
    this.detail,
    this.floatingActionButton,
    this.onRefresh,
    super.key,
  });

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final List<Widget> actions;
  final Widget? header;
  final List<Widget> leading;
  final bool isLoading;

  /// Shown instead of the list when loading failed.
  final String? errorMessage;
  final VoidCallback? onRetry;

  /// Shown when there are no items.
  final Widget? empty;
  final Widget? detail;
  final Widget? floatingActionButton;

  /// Pull down to reload (pages showing online data); none when null.
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageAppBar(title: title, actions: actions),
      floatingActionButton: floatingActionButton,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = windowSizeFor(constraints.maxWidth).isWide;
          if (detail == null || !wide) {
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: _list(context),
              ),
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: listPaneWidth, child: _list(context)),
              const VerticalDivider(width: 1),
              Expanded(child: detail!),
            ],
          );
        },
      ),
    );
  }

  Widget _list(BuildContext context) {
    final Widget content;
    if (isLoading) {
      content = const LoadingState();
    } else if (errorMessage != null) {
      content = ErrorState(message: errorMessage!, onRetry: onRetry);
    } else if (itemCount == 0 && leading.isEmpty) {
      content = empty ?? const SizedBox.shrink();
    } else {
      final count = leading.length;
      content = refreshable(
        onRefresh,
        (physics) => ListView.separated(
          physics: physics,
          padding: EdgeInsets.only(
            top: count > 0 && header == null ? Spacing.lg : 0,
            bottom: Spacing.xxxl,
          ),
          itemCount: count + itemCount,
          itemBuilder: (context, index) => index < count
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                  child: leading[index],
                )
              : itemBuilder(context, index - count),
          separatorBuilder: (_, index) => index < count
              ? const SizedBox(height: Spacing.lg)
              : const Divider(),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null)
          Padding(padding: const EdgeInsets.all(Spacing.lg), child: header),
        Expanded(child: content),
      ],
    );
  }
}
