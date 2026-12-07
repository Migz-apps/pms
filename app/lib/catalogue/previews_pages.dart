import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/catalogue_samples.dart';
import 'package:pms/catalogue/preview_frame.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/adaptive_shell.dart';
import 'package:pms/ui/core/shell/more_page.dart';
import 'package:pms/ui/core/shell/placeholder_page.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/section_header.dart';

/// Every page template, at the chosen screen width.
class TemplatesPage extends StatelessWidget {
  const new({required this.width, super.key});

  final PreviewWidth width;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: Spacing.xxxl),
    children: [
      for (final MapEntry(key: name, value: build) in templateSamples.entries)
        ..._framed(name, width, build()),
    ],
  );
}

/// Every portal's shell and navigation, at the chosen screen width.
class ShellsPage extends StatelessWidget {
  const new({required this.width, super.key});

  final PreviewWidth width;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.only(bottom: Spacing.xxxl),
    children: [
      for (final portal in Portal.values)
        ..._framed(portal.name, width, ShellPreview(portal: portal)),
    ],
  );
}

List<Widget> _framed(String name, PreviewWidth width, Widget child) => [
  SectionHeader(name),
  Padding(
    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: PreviewFrame(width: width.pixels, child: child),
  ),
];

/// A portal's shell with placeholder pages, without real navigation.
class ShellPreview extends StatefulWidget {
  const new({required this.portal, super.key});

  final Portal portal;

  @override
  State<ShellPreview> createState() => _ShellPreviewState();
}

class _ShellPreviewState extends State<ShellPreview> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final destination = widget.portal.destinations[_index];
    return AdaptiveShell(
      portal: widget.portal,
      selectedIndex: _index,
      onSelected: (index) => setState(() => _index = index),
      child: destination == Destination.more
          ? MorePage(destinations: Portal.moreDestinations, onOpen: (_) {})
          : PlaceholderPage(
              title: destination.label(texts),
              icon: destination.icon,
            ),
    );
  }
}
