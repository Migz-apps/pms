import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/previews_pages.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/shell/portal_bottom_bar.dart';

import '../real_font.dart';
import '../test_app.dart';

// A 360 px phone, like the Samsung A23 where labels broke mid-word (#53).
const _smallPhone = Size(360, 640);
const _textSizes = [1.0, 1.15, 2.0];
// Too long for a tenant's five-page bar even at the smallest label size:
// they end with "…" and keep their full text for tooltips and screen readers.
const _tooLongForTenants = {"Amasezerano y'ubukode", 'Igenamiterere'};

void main() {
  setUpAll(loadAppFont);

  Future<void> pumpShell(
    WidgetTester tester,
    Portal portal, {
    Locale locale = const Locale('en'),
    double textSize = 1,
  }) async {
    setScreenSize(tester, _smallPhone);
    tester.platformDispatcher.textScaleFactorTestValue = textSize;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      testApp(ShellPreview(portal: portal), locale: locale),
    );
    await tester.pumpAndSettle();
  }

  List<RenderParagraph> labels(WidgetTester tester) => tester
      .renderObjectList<RenderParagraph>(
        find.descendant(
          of: find.descendant(
            of: find.byType(PortalBottomBarDestination),
            matching: find.byType(Text),
          ),
          matching: find.byType(RichText),
        ),
      )
      .toList();

  for (final portal in [Portal.landlord, Portal.tenant, Portal.staff]) {
    for (final language in appLanguages) {
      for (final textSize in _textSizes) {
        final code = language.locale.languageCode;
        testWidgets('${portal.name} bar labels stay whole on one line '
            '($code, text ${(textSize * 100).round()} %)', (tester) async {
          await pumpShell(
            tester,
            portal,
            locale: language.locale,
            textSize: textSize,
          );

          final shown = labels(tester);
          expect(shown, hasLength(portal.destinations.length));
          final sizes = {for (final p in shown) p.text.style!.fontSize};
          expect(sizes, hasLength(1), reason: 'one size for the whole bar');
          for (final paragraph in shown) {
            final text = paragraph.text.toPlainText();
            expect(paragraph.maxLines, 1, reason: text);
            expect(
              paragraph.textScaler.scale(sizes.single!),
              greaterThanOrEqualTo(minBottomBarLabelSize),
              reason: text,
            );
            final mayShorten =
                portal == Portal.tenant && _tooLongForTenants.contains(text);
            expect(paragraph.didExceedMaxLines, mayShorten, reason: text);
          }
        });
      }
    }
  }

  testWidgets('labels keep their normal size when they all fit', (
    tester,
  ) async {
    await pumpShell(tester, Portal.staff);

    final normal = Theme.of(tester.element(find.byType(PortalBottomBar)))
        .textTheme
        .labelMedium!
        .fontSize;
    expect({for (final p in labels(tester)) p.text.style!.fontSize}, {normal});
  });

  testWidgets('a shortened label keeps its full text for help and readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpShell(tester, Portal.tenant, locale: const Locale('rw'));

    const lease = "Amasezerano y'ubukode";
    // The app's Tooltip (material_ui), which find.byTooltip does not know.
    expect(
      find.byWidgetPredicate((w) => w is Tooltip && w.message == lease),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(lease), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('tapping a page selects it and says so to screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpShell(tester, Portal.landlord);

    await tester.tap(find.text('Tenants'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Tenants'), findsOneWidget);
    expect(find.byIcon(Icons.people), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(PortalBottomBarDestination).at(2)),
      isSemantics(label: 'Tenants', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.byType(PortalBottomBarDestination).first),
      isSemantics(label: 'Home', isSelected: false),
    );
    semantics.dispose();
  });
}
