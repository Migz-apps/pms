import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/expense.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/detail_template.dart';
import 'package:pms/ui/core/templates/page_app_bar.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/ui/amount_row.dart';
import 'package:pms/ui/core/ui/empty_state.dart';
import 'package:pms/ui/core/ui/fact_row.dart';
import 'package:pms/ui/core/ui/page_states.dart';
import 'package:pms/ui/core/ui/photo_grid.dart';
import 'package:pms/ui/core/ui/section_card.dart';
import 'package:pms/ui/core/ui/status_badge.dart';
import 'package:pms/ui/expenses/expense_providers.dart';
import 'package:pms/ui/maintenance/repair_costs.dart';
import 'package:pms/ui/maintenance/repair_photos.dart';
import 'package:pms/ui/money/billing_providers.dart';
import 'package:pms/ui/properties/property_providers.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

/// One expense: what was paid, when, how, to whom and for which place, its
/// receipt photos, and its reversal. Owners reverse it within 7 days, as for
/// payments; owners and managers add receipt photos (online).
class ExpenseScreen extends ConsumerWidget {
  const new({required this.expenseId, required this.canEdit, super.key});

  final String expenseId;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = AppLocalizations.of(context);
    final found = ref.watch(expenseProvider(expenseId));
    final expense = found.value;
    if (expense == null) {
      return Scaffold(
        appBar: PageAppBar(title: texts.navExpenses),
        body: found.isLoading
            ? const LoadingState()
            : EmptyState(
                icon: Icons.receipt_long_outlined,
                title: texts.expenseGone,
              ),
      );
    }
    final organisationId = expense.organisationId;
    final all = ref.watch(expensesProvider(organisationId)).value ?? const [];
    final reversal = all
        .where((other) => other.reverses == expense.id)
        .firstOrNull;
    final category = ExpenseCategory.fromValue(expense.category);
    final method = PaymentMethod.fromValue(expense.method);
    final units =
        ref.watch(organisationUnitsProvider(organisationId)).value ?? const [];
    final buildings =
        ref.watch(buildingsProvider(organisationId)).value ?? const [];
    final canReverse =
        ref.watch(canReverseMoneyProvider) &&
        reversal == null &&
        canStillReverse(expense.madeAt, DateTime.now());
    return DetailTemplate(
      title: expenseCategoryLabel(texts, category),
      header: reversal == null
          ? null
          : StatusBadge(
              label: texts.reversedBadge,
              tone: StatusTone.neutral,
              icon: Icons.undo,
            ),
      sections: [
        SectionCard(
          title: texts.expenseDetails,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AmountRow(
                label: texts.chargeAmount,
                amount: moneyText(context, expenseAmount(expense)),
                emphasis: true,
              ),
              FactRow(
                label: texts.paidOn,
                value: dayText(parseDate(expense.paidOn)),
              ),
              FactRow(
                label: texts.paidBy,
                value: paymentMethodLabel(texts, method),
              ),
              if (expense.paidTo.isNotEmpty)
                FactRow(label: texts.expensePaidTo, value: expense.paidTo),
              FactRow(
                label: texts.expenseBuilding,
                value: expensePlace(texts, expense, units, buildings),
              ),
              if (expense.note.isNotEmpty)
                FactRow(label: texts.expenseNote, value: expense.note),
              if (reversal != null)
                FactRow(
                  label: texts.reversedBadge,
                  value: texts.depositReversedOn(
                    dayText(parseDate(reversal.paidOn)),
                    reversal.reason,
                  ),
                ),
              if (expense.repairId case final repairId?)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => context.go('/repairs/$repairId'),
                    icon: const Icon(Icons.build_outlined),
                    label: Text(texts.expenseSeeRepair),
                  ),
                ),
              if (canReverse)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => CostReversalDialog(cost: expense),
                    ),
                    icon: const Icon(Icons.undo),
                    label: Text(texts.depositReverse),
                  ),
                ),
            ],
          ),
        ),
        SectionCard(
          title: texts.expenseReceiptPhotos,
          child: _ReceiptPhotos(expense: expense, canEdit: canEdit),
        ),
      ],
    );
  }
}

/// Photos of the receipt. Adding or removing one needs a connection.
class _ReceiptPhotos extends ConsumerStatefulWidget {
  const new({required this.expense, required this.canEdit});

  final LocalExpense expense;
  final bool canEdit;

  @override
  ConsumerState<_ReceiptPhotos> createState() => _ReceiptPhotosState();
}

class _ReceiptPhotosState extends ConsumerState<_ReceiptPhotos> {
  var _sending = false;

  Future<void> _add() async {
    final bytes = await pickRepairPhoto(context, ref);
    if (bytes == null || !mounted) return;
    setState(() => _sending = true);
    await sendingPhoto(
      context,
      () => ref
          .read(expensePhotoRepositoryProvider)
          .addPhoto(widget.expense, bytes),
    );
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _open(LocalExpensePhoto photo) async {
    final texts = AppLocalizations.of(context);
    final delete = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RepairPhotoViewer(
          tile: expensePhotoTiles(ref, texts, [photo], thumbnail: false).single,
          canDelete: widget.canEdit,
        ),
      ),
    );
    if (delete == true && mounted) {
      await sendingPhoto(
        context,
        () => ref.read(expensePhotoRepositoryProvider).deletePhoto(photo),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final photos =
        ref.watch(expensePhotosProvider(widget.expense.id)).value ?? const [];
    // A reversal undoes the expense: the receipt belongs to the expense.
    final canAdd =
        widget.canEdit &&
        widget.expense.reverses == null &&
        photos.length < maxExpensePhotos;
    if (photos.isEmpty && !canAdd) return Text(texts.expenseNoReceipt);
    return PhotoGrid(
      photos: expensePhotoTiles(ref, texts, photos),
      addLabel: texts.addPhoto,
      unavailableLabel: texts.photoUnavailable,
      busy: _sending,
      onAdd: canAdd ? () => unawaited(_add()) : null,
      onOpen: (index) => unawaited(_open(photos[index])),
    );
  }
}
