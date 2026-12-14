import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/document_list.dart';
import 'package:pms/ui/core/ui/section_card.dart';

/// The components added for tenants and leases: amounts, documents and what
/// needs attention.
class TenancySamples extends StatefulWidget {
  const new({super.key});

  @override
  State<TenancySamples> createState() => _TenancySamplesState();
}

class _TenancySamplesState extends State<TenancySamples> {
  final _rent = TextEditingController(text: '150 000');

  @override
  void dispose() {
    _rent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountField(
          controller: _rent,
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
                detail: 'Lease ended 3 days ago, on 11/01/2027',
                tone: StatusTone.error,
                onTap: () {},
              ),
              AttentionItem(
                icon: Icons.campaign_outlined,
                title: 'Eric Mugisha · Shop 1',
                detail: 'Last day to give notice in 12 days',
                tone: StatusTone.warning,
                onTap: () {},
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
            addLabel: 'Add document',
            onAdd: () {},
            busy: true,
          ),
        ),
      ],
    ),
  );
}
