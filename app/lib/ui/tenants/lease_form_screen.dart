import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/lease_term_finder.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/templates/form_template.dart';
import 'package:pms/ui/core/ui/amount_field.dart';
import 'package:pms/ui/core/ui/date_field.dart';
import 'package:pms/ui/tenants/lease_late_fee_fields.dart';
import 'package:pms/ui/tenants/lease_reading.dart';
import 'package:pms/ui/tenants/lease_who_fields.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

// Up to 9999 days: within what the server stores, and far above real notices.
const _maxNoticeDigits = 4;

/// Adds a lease, for [unitId] or [tenantId] when known, or edits [lease].
/// Returns the new lease's ID.
Future<String?> openLeaseForm(
  BuildContext context,
  String organisationId, {
  String? unitId,
  String? tenantId,
  LocalLease? lease,
}) => Navigator.of(context).push(
  MaterialPageRoute<String>(
    builder: (_) => LeaseFormScreen(
      organisationId: organisationId,
      unitId: unitId,
      tenantId: tenantId,
      lease: lease,
    ),
  ),
);

/// A lease's unit, tenant and key terms. Saved on the phone and sent when
/// online; the unit and the tenant cannot change afterwards.
class LeaseFormScreen extends ConsumerStatefulWidget {
  const new({
    required this.organisationId,
    this.unitId,
    this.tenantId,
    this.lease,
    super.key,
  });

  final String organisationId;
  final String? unitId;
  final String? tenantId;
  final LocalLease? lease;

  @override
  ConsumerState<LeaseFormScreen> createState() => _LeaseFormScreenState();
}

class _LeaseFormScreenState extends ConsumerState<LeaseFormScreen> {
  final _form = GlobalKey<FormState>();
  late final LeaseTerms? _initial = widget.lease == null
      ? null
      : LeaseTerms.fromLocal(widget.lease!);
  late String? _unitId = widget.lease?.unitId ?? widget.unitId;
  late String? _tenantId = widget.lease?.tenantId ?? widget.tenantId;
  late DateTime? _start = _initial?.startDate;
  late DateTime? _end = _initial?.endDate;
  late RentPeriod _period = _initial?.period ?? RentPeriod.monthly;
  late int? _dueDay = _initial?.dueDay;
  late final _rent = TextEditingController(text: _initial?.rent.editText);
  late final _deposit = TextEditingController(
    text: _initial?.deposit?.editText,
  );
  late final _notice = TextEditingController(
    text: _initial?.noticeDays?.toString(),
  );
  late final _lateFee = LateFeeController(_initial?.lateFee);
  // Date fields keep what was typed; a new key shows dates read from a lease.
  var _datesRead = 0;
  String? _dateError;
  var _saving = false;

  @override
  void dispose() {
    for (final controller in [_rent, _deposit, _notice]) {
      controller.dispose();
    }
    _lateFee.dispose();
    super.dispose();
  }

  // Read, not watched: also used when saving. build() watches it.
  String get _currency =>
      widget.lease?.rentCurrency ??
      ref.read(currencyProvider(widget.organisationId)).value ??
      defaultCurrency;

  /// Rent is usually due on the day the lease started.
  static int _dueDayOf(DateTime start) => min(start.day, lastDueDay);

  void _apply(LeaseSuggestions found) => setState(() {
    if (found.rent case final rent?) _rent.text = rent.editText;
    if (found.deposit case final deposit?) _deposit.text = deposit.editText;
    if (found.noticeDays case final days?) _notice.text = '$days';
    if (found.dueDay case final day?) _dueDay = day;
    if (found.startDate case final start? when _dueDay == null) {
      _dueDay = _dueDayOf(start);
    }
    _start = found.startDate ?? _start;
    _end = found.endDate ?? _end;
    _datesRead++;
  });

  void _startChanged(DateTime? day) => setState(() {
    _start = day;
    _dateError = null;
    if (day != null && _dueDay == null) _dueDay = _dueDayOf(day);
  });

  String? _checkAmount(String? value, AppLocalizations texts, bool required) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return required ? texts.fieldRequired : null;
    final amount = Money.tryParse(text, _currency);
    return amount == null || !amount.isPositive ? texts.amountInvalid : null;
  }

  Future<void> _save(AppLocalizations texts) async {
    final valid = _form.currentState!.validate();
    final start = _start;
    final end = _end;
    setState(
      () => _dateError = start == null
          ? texts.leaseStartNeeded
          : (end != null && !end.isAfter(start)
                ? texts.leaseEndAfterStart
                : null),
    );
    if (!valid || _dateError != null) return;
    final deposit = _deposit.text.trim();
    final notice = _notice.text.trim();
    final terms = LeaseTerms(
      startDate: start!,
      endDate: end,
      rent: Money.tryParse(_rent.text, _currency)!,
      period: _period,
      dueDay: _dueDay!,
      deposit: deposit.isEmpty ? null : Money.tryParse(deposit, _currency),
      noticeDays: notice.isEmpty ? null : int.parse(notice),
      lateFee: _lateFee.value(_currency),
    );
    setState(() => _saving = true);
    final repository = ref.read(leaseRepositoryProvider);
    final lease = widget.lease;
    if (lease == null) {
      final id = await repository.createLease(
        organisationId: widget.organisationId,
        unitId: _unitId!,
        tenantId: _tenantId!,
        terms: terms,
      );
      if (mounted) Navigator.of(context).pop(id);
    } else {
      await repository.updateLease(lease, terms);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lease = widget.lease;
    // Watched here so the currency is known when saving.
    ref.watch(currencyProvider(widget.organisationId));
    return FormTemplate(
      title: lease == null ? texts.addLease : texts.editLease,
      formKey: _form,
      fields: [
        if (lease == null)
          LeaseReadingButton(currency: _currency, onFound: _apply)
        else if (lease.acknowledged)
          Text(texts.changeAsksConfirmation),
        LeaseWhoFields(
          organisationId: widget.organisationId,
          lease: lease,
          unitId: _unitId,
          tenantId: _tenantId,
          onUnit: (id) => setState(() => _unitId = id),
          onTenant: (id) => setState(() => _tenantId = id),
        ),
        DateField(
          key: ValueKey('start $_datesRead'),
          label: texts.leaseStart,
          initialDate: _start,
          onChanged: _startChanged,
        ),
        DateField(
          key: ValueKey('end $_datesRead'),
          label: texts.leaseEndOptional,
          initialDate: _end,
          onChanged: (day) => setState(() {
            _end = day;
            _dateError = null;
          }),
        ),
        if (_dateError != null)
          Text(
            _dateError!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        AmountField(
          controller: _rent,
          label: texts.leaseRent,
          currency: _currency,
          validator: (value) => _checkAmount(value, texts, true),
        ),
        DropdownButtonFormField<RentPeriod>(
          initialValue: _period,
          isExpanded: true,
          decoration: InputDecoration(labelText: texts.leasePeriod),
          items: [
            for (final period in RentPeriod.values)
              DropdownMenuItem(
                value: period,
                child: Text(rentPeriodLabel(texts, period)),
              ),
          ],
          onChanged: (period) => setState(() => _period = period ?? _period),
        ),
        DropdownButtonFormField<int>(
          key: ValueKey('due $_dueDay'),
          initialValue: _dueDay,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: texts.leaseDueDay,
            helperText: texts.dueDayHelp,
            helperMaxLines: 3,
          ),
          items: [
            for (var day = 1; day <= lastDueDay; day++)
              DropdownMenuItem(value: day, child: Text(texts.dueDayValue(day))),
          ],
          validator: (day) => day == null ? texts.fieldRequired : null,
          onChanged: (day) => setState(() => _dueDay = day),
        ),
        AmountField(
          controller: _deposit,
          label: texts.leaseDepositOptional,
          currency: _currency,
          validator: (value) => _checkAmount(value, texts, false),
        ),
        TextFormField(
          controller: _notice,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(_maxNoticeDigits),
          ],
          decoration: InputDecoration(
            labelText: texts.leaseNoticeOptional,
            helperText: texts.noticeHelp,
            helperMaxLines: 3,
          ),
        ),
        LateFeeFields(controller: _lateFee, currency: _currency),
      ],
      secondaryAction: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(texts.cancel),
      ),
      primaryAction: FilledButton(
        onPressed: _saving ? null : () => unawaited(_save(texts)),
        child: Text(texts.save),
      ),
    );
  }
}
