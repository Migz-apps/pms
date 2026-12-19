import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/flagged_field.dart';
import 'package:pms/ui/core/ui/review_row_tile.dart';
import 'package:pms/ui/core/ui/section_card.dart';

/// The components added for bulk onboarding: rows under review and fields
/// flagged as unsure or refused.
class ImportSamples extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: ImportSampleContent(),
  );
}

/// Shared with the screenshot test, so both show the same states.
class ImportSampleContent extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionCard(
        title: 'Rows',
        padded: false,
        child: Column(
          children: [
            ReviewRowTile(
              number: 2,
              title: 'Aline Uwase',
              detail: 'Kigali Heights · A1 · 150 000',
              statusLabel: 'Ready',
              tone: StatusTone.success,
              statusIcon: Icons.check_circle_outline,
              onTap: () {},
            ),
            ReviewRowTile(
              number: 3,
              title: 'Eric Mugisha',
              detail: 'Kigali Heights · B2',
              statusLabel: '2 to fix',
              tone: StatusTone.error,
              statusIcon: Icons.error_outline,
              onTap: () {},
            ),
            ReviewRowTile(
              number: 4,
              title: 'Diane Ishimwe',
              detail: 'Remera Shops · Shop 1',
              statusLabel: '1 to check',
              tone: StatusTone.warning,
              statusIcon: Icons.help_outline,
              onTap: () {},
            ),
            const ReviewRowTile(
              number: 5,
              title: 'Row 5',
              detail: '',
              statusLabel: 'Left out',
              tone: StatusTone.neutral,
              statusIcon: Icons.remove_circle_outline,
              leftOut: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: Spacing.lg),
      FlaggedField(
        note: 'The phone was unsure of this value: check it.',
        child: TextFormField(
          initialValue: '150 000',
          decoration: const InputDecoration(labelText: 'Rent'),
        ),
      ),
      const SizedBox(height: Spacing.lg),
      FlaggedField(
        note: 'Enter a valid mobile number, e.g. 0788 123 456.',
        tone: StatusTone.error,
        child: TextFormField(
          initialValue: '0788 12',
          decoration: const InputDecoration(labelText: 'Phone number'),
        ),
      ),
      const SizedBox(height: Spacing.lg),
      FlaggedField(
        child: TextFormField(
          initialValue: 'Kigali Heights',
          decoration: const InputDecoration(labelText: 'Building name'),
        ),
      ),
    ],
  );
}
