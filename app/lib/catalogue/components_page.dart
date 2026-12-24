import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/billing_samples.dart';
import 'package:pms/catalogue/console_samples.dart';
import 'package:pms/catalogue/import_samples.dart';
import 'package:pms/catalogue/maintenance_samples.dart';
import 'package:pms/catalogue/navigation_samples.dart';
import 'package:pms/catalogue/notification_samples.dart';
import 'package:pms/catalogue/property_samples.dart';
import 'package:pms/catalogue/report_samples.dart';
import 'package:pms/catalogue/team_samples.dart';
import 'package:pms/catalogue/tenancy_samples.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/choice_card.dart';
import 'package:pms/ui/core/ui/code_field.dart';
import 'package:pms/ui/core/ui/confirm_dialog.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/rent_status_badge.dart';
import 'package:pms/ui/core/ui/secondary_button.dart';
import 'package:pms/ui/core/ui/section_header.dart';
import 'package:pms/ui/core/ui/stat_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/core/ui/wait_countdown.dart';

/// Every core component in its main states.
class ComponentsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: Spacing.xxxl),
      children: [
        const SectionHeader('Buttons'),
        _wrap([
          FilledButton(onPressed: () {}, child: const Text('Record payment')),
          SecondaryButton(onPressed: () {}, child: const Text('Send reminder')),
          OutlinedButton(onPressed: () {}, child: const Text('Cancel')),
          TextButton(onPressed: () {}, child: const Text('Details')),
          const FilledButton(onPressed: null, child: Text('Disabled')),
        ]),
        const SectionHeader('Inputs'),
        _padded(
          Column(
            children: [
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Amount received (RWF)',
                  hintText: '150,000',
                ),
              ),
              const SizedBox(height: Spacing.lg),
              DateField(label: 'Payment date', onChanged: (_) {}),
              const SizedBox(height: Spacing.lg),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Phone number',
                  errorText: 'Enter a phone number',
                ),
              ),
              const SizedBox(height: Spacing.lg),
              const _CodeSample(),
              const SizedBox(height: Spacing.md),
              WaitCountdown(
                wait: const Duration(seconds: 45),
                onFinished: () {},
              ),
            ],
          ),
        ),
        const SectionHeader('Choices'),
        _padded(
          ChoiceCard(
            icon: Icons.apartment,
            title: 'I own or manage property',
            text: 'Manage buildings, tenants and rent.',
            onTap: () {},
          ),
        ),
        const SectionHeader('Sidebar'),
        const NavigationSamples(),
        const SectionHeader('Rent status'),
        _wrap([
          for (final status in RentStatus.values)
            RentStatusBadge(status: status),
        ]),
        const SectionHeader('Badges'),
        _wrap(const [
          StatusBadge(label: 'Verified', tone: StatusTone.success),
          StatusBadge(label: 'Info', tone: StatusTone.info),
          StatusBadge(label: 'Draft', tone: StatusTone.neutral, dashed: true),
        ]),
        const SectionHeader('Cards'),
        _padded(
          const StatCard(
            label: 'December rent collected · 79%',
            value: 'RWF 2,450,000',
            progress: 0.79,
          ),
        ),
        const SectionHeader('Lists'),
        const ListTile(
          leading: Icon(Icons.apartment_outlined),
          title: Text('Kimironko Heights'),
          subtitle: Text('12 units'),
          trailing: Icon(Icons.chevron_right),
        ),
        const Divider(),
        const ListTile(
          leading: Icon(Icons.apartment_outlined),
          title: Text('Remera Shops'),
          subtitle: Text('4 units'),
          trailing: Icon(Icons.chevron_right),
        ),
        const SectionHeader('Properties: map, location, photos, details'),
        const PropertySamples(),
        const SectionHeader('Tenancies: amounts, attention, documents'),
        const TenancySamples(),
        const SectionHeader('Billing: amounts, invoices and payments, choices'),
        const BillingSamples(),
        const SectionHeader('Import: rows under review, flagged fields'),
        const ImportSamples(),
        const SectionHeader('Notifications: inbox items, banner'),
        const NotificationSamples(),
        const SectionHeader('Repairs: status, urgency, rating, history'),
        const MaintenanceSamples(),
        const SectionHeader('Tasks and team: status, due date, buildings'),
        const TeamSamples(),
        const SectionHeader('Dashboard and reports: units by status, period'),
        const ReportSamples(),
        const SectionHeader('Platform console: growth by month, error text'),
        const ConsoleSamples(),
        const SectionHeader('Dialogs'),
        _wrap([
          OutlinedButton(
            onPressed: () => unawaited(
              showConfirmDialog(
                context,
                title: 'Record this payment?',
                message: 'RWF 150,000 for Unit B3.',
                confirmLabel: 'Record',
              ),
            ),
            child: const Text('Confirm dialog'),
          ),
          OutlinedButton(
            onPressed: () => unawaited(
              showConfirmDialog(
                context,
                title: 'Remove this tenant?',
                message: 'This cannot be undone.',
                confirmLabel: 'Remove',
                destructive: true,
              ),
            ),
            child: const Text('Destructive dialog'),
          ),
        ]),
        const SectionHeader('Empty, loading and error states'),
        const SizedBox(
          height: 260,
          child: EmptyState(
            icon: Icons.people_outline,
            title: 'No tenants yet',
            message: 'Invite your first tenant with a code or a link.',
          ),
        ),
        const SizedBox(height: 120, child: LoadingState()),
        SizedBox(
          height: 260,
          child: ErrorState(message: "Can't reach the server.", onRetry: () {}),
        ),
      ],
    );
  }

  static Widget _padded(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
    child: child,
  );

  static Widget _wrap(List<Widget> children) => _padded(
    Wrap(spacing: Spacing.sm, runSpacing: Spacing.sm, children: children),
  );
}

class _CodeSample extends StatefulWidget {
  const new();

  @override
  State<_CodeSample> createState() => _CodeSampleState();
}

class _CodeSampleState extends State<_CodeSample> {
  final _code = TextEditingController(text: '482');

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      CodeField(controller: _code, label: '6-digit code', autofocus: false);
}
