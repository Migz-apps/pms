import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/page_states.dart';

/// A page listing items (units, tenants, payments), with an optional [header]
/// for search or filters, and loading, error and empty states.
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
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.empty,
    this.detail,
    this.floatingActionButton,
    super.key,
  });

  final String title;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final List<Widget> actions;
  final Widget? header;
  final bool isLoading;

  /// Shown instead of the list when loading failed.
  final String? errorMessage;
  final VoidCallback? onRetry;

  /// Shown when there are no items.
  final Widget? empty;
  final Widget? detail;
  final Widget? floatingActionButton;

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
    } else if (itemCount == 0) {
      content = empty ?? const SizedBox.shrink();
    } else {
      content = ListView.separated(
        padding: const EdgeInsets.only(bottom: Spacing.xxxl),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        separatorBuilder: (_, _) => const Divider(),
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
