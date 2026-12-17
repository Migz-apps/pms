import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/section_card.dart';

/// The components added for billing: amounts in a summary, invoices and
/// payments in a list, and a short choice such as the payment method.
class BillingSamples extends StatefulWidget {
  const new({super.key});

  @override
  State<BillingSamples> createState() => _BillingSamplesState();
}

class _BillingSamplesState extends State<BillingSamples> {
  String? _method = 'mobile_money';

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionCard(
          title: 'Balance',
          child: Column(
            children: [
              AmountRow(label: 'Charged', amount: 'RWF 300,000'),
              AmountRow(label: 'Paid', amount: 'RWF 250,000'),
              AmountRow(
                label: 'Late since 05/02/2027',
                amount: 'RWF 50,000',
                tone: StatusTone.error,
              ),
              Divider(),
              AmountRow(
                label: 'Still owed',
                amount: 'RWF 50,000',
                emphasis: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        SectionCard(
          title: 'Invoices and payments',
          padded: false,
          child: Column(
            children: [
              MoneyRecordTile(
                icon: Icons.receipt_long_outlined,
                title: 'Rent · February',
                detail: 'Due 05/02/2027 · INV-2027-000002',
                amount: 'RWF 150,000',
                status: const MoneyRecordStatus(
                  label: 'Partly paid',
                  tone: StatusTone.warning,
                  icon: Icons.timelapse,
                ),
                onTap: () {},
              ),
              MoneyRecordTile(
                icon: Icons.payments_outlined,
                title: 'Mobile money',
                detail: 'Paid 06/02/2027 · RCT-2027-000004',
                amount: 'RWF 100,000',
                onTap: () {},
              ),
              const MoneyRecordTile(
                icon: Icons.payments_outlined,
                title: 'Cash',
                detail: 'Paid 03/02/2027 · Number after sync',
                amount: 'RWF 20,000',
                struck: true,
                status: MoneyRecordStatus(
                  label: 'Reversed',
                  tone: StatusTone.neutral,
                  icon: Icons.undo,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        ChoiceChipsField<String>(
          label: 'Paid by',
          options: const [
            ChipOption(value: 'cash', label: 'Cash', icon: Icons.payments),
            ChipOption(
              value: 'bank',
              label: 'Bank',
              icon: Icons.account_balance,
            ),
            ChipOption(
              value: 'mobile_money',
              label: 'Mobile money',
              icon: Icons.smartphone,
            ),
          ],
          selected: _method,
          onSelected: (method) => setState(() => _method = method),
        ),
      ],
    ),
  );
}
