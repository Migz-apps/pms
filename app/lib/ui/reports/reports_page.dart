import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/report.dart';
import 'package:pms/data/services/file_sharer.dart';
import 'package:pms/data/services/report_api.dart';
import 'package:pms/l10n/api_error_message.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/period_choice.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/reports/report_sections.dart';
import 'package:pms/ui/tenants/document_viewer.dart';

/// What a report is asked for: whose, which days, which building (null: all).
typedef ReportQuery = ({
  String organisationId,
  ReportPeriod period,
  String? buildingId,
});

final FutureProviderFamily<IncomeExpensesReport, ReportQuery>
incomeExpensesProvider = FutureProvider.autoDispose
    .family<IncomeExpensesReport, ReportQuery>(
      (ref, query) => ref
          .read(reportApiProvider)
          .incomeExpenses(
            query.organisationId,
            query.period,
            buildingId: query.buildingId,
          ),
    );

/// The landlord portal's Reports: for a period and one building or all of
/// them, the income and expenses summed by the server from its ledger, and
/// the statement of the same choice as a PDF to open or share. Online only.
class ReportsPage extends ConsumerStatefulWidget {
  const new({required this.organisationId, required this.title, super.key});

  final String organisationId;
  final String title;

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  PeriodPreset _preset = PeriodPreset.thisMonth;
  ReportPeriod _period = PeriodPreset.thisMonth.on(today())!;
  String? _buildingId;

  ReportQuery get _query => (
    organisationId: widget.organisationId,
    period: _period,
    buildingId: _buildingId,
  );

  Future<Uint8List> _statement() => ref
      .read(reportApiProvider)
      .statementPdf(widget.organisationId, _period, buildingId: _buildingId);

  String get _fileName =>
      'statement-${dateText(_period.start)}-${dateText(_period.end)}.pdf';

  Future<void> _share(AppLocalizations texts) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(fileSharerProvider)
          .sharePdf(await _statement(), _fileName);
    } on Object catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(error, texts))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final buildings = [
      for (final building
          in ref.watch(buildingsProvider(widget.organisationId)).value ??
              const <LocalBuilding>[])
        if (!building.archived || building.id == _buildingId) building,
    ];
    final report = ref.watch(incomeExpensesProvider(_query));
    return DetailTemplate(
      title: widget.title,
      onRefresh: () => ref.refresh(incomeExpensesProvider(_query).future),
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PeriodChoice(
            preset: _preset,
            period: _period,
            onChanged: (preset, period) => setState(() {
              _preset = preset;
              _period = period;
            }),
          ),
          const SizedBox(height: Spacing.lg),
          DropdownButtonFormField<String?>(
            initialValue: _buildingId,
            isExpanded: true,
            decoration: InputDecoration(labelText: texts.expenseBuilding),
            items: [
              DropdownMenuItem(child: Text(texts.allBuildings)),
              for (final building in buildings)
                DropdownMenuItem(
                  value: building.id,
                  child: Text(building.name),
                ),
            ],
            onChanged: (id) => setState(() => _buildingId = id),
          ),
        ],
      ),
      sections: [
        ...switch (report) {
          AsyncData(:final value) => reportSections(context, texts, value),
          AsyncError(:final error) => [
            ErrorState(
              message: apiErrorMessage(error, texts),
              onRetry: () => ref.invalidate(incomeExpensesProvider(_query)),
            ),
          ],
          _ => [const LoadingState()],
        },
        SectionCard(
          title: texts.statementTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(texts.statementText),
              const SizedBox(height: Spacing.md),
              Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.sm,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => unawaited(
                      openDocument(
                        context,
                        title: texts.statementTitle,
                        isPdf: true,
                        load: _statement,
                      ),
                    ),
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: Text(texts.statementOpen),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => unawaited(_share(texts)),
                    icon: const Icon(Icons.share_outlined),
                    label: Text(texts.statementShare),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
