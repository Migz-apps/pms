import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/document_list.dart';
import 'package:pms/ui/core/ui/section_card.dart';

import 'golden_screen.dart';

const _sheetSize = Size(390, 820);

Widget _sheet() => Scaffold(
  body: ListView(
    padding: const EdgeInsets.all(Spacing.lg),
    children: [
      AmountField(
        controller: TextEditingController(text: '150 000'),
        label: 'Rent',
        currency: 'RWF',
        helperText: 'For each period, as written in the lease.',
      ),
      const SizedBox(height: Spacing.lg),
      SectionCard(
        title: 'Needs attention',
        padded: false,
        child: AttentionList(
          items: [
            AttentionItem(
              icon: Icons.event_busy_outlined,
              title: 'Aline Uwase · A1',
              detail: 'Lease ended 3 days ago',
              tone: StatusTone.error,
              onTap: () {},
            ),
            const AttentionItem(
              icon: Icons.campaign_outlined,
              title: 'Eric Mugisha · Shop 1',
              detail: 'Last day to give notice in 12 days',
              tone: StatusTone.warning,
            ),
          ],
        ),
      ),
      const SizedBox(height: Spacing.lg),
      SectionCard(
        title: 'Documents',
        child: DocumentList(
          documents: const [
            DocumentEntry(
              title: 'Lease (PDF)',
              detail: '3 pages · 1.2 MB',
              isPdf: true,
            ),
            DocumentEntry(
              title: 'Photo of the lease',
              detail: '1 page · 640 KB',
              isPdf: false,
            ),
          ],
          emptyLabel: 'No document attached',
          onOpen: (_) {},
          addLabel: 'Add document',
          onAdd: () {},
        ),
      ),
      const SizedBox(height: Spacing.lg),
      SectionCard(
        title: 'Documents',
        child: DocumentList(
          documents: const [],
          emptyLabel: 'No document attached',
          onOpen: (_) {},
        ),
      ),
    ],
  ),
);

// Fails when a tenancy component's look changes. After an intended change,
// regenerate with `flutter test --update-goldens --tags golden` and review
// the new images.
void main() {
  unawaited(
    goldenTest(
      'tenancy components look as approved',
      fileName: 'tenancy_components',
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          screenScenario('light', _sheet(), size: _sheetSize),
          screenScenario('dark', _sheet(), size: _sheetSize, dark: true),
        ],
      ),
    ),
  );
}
