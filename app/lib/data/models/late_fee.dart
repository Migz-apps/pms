import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/money.dart';

enum LateFeeKind {
  fixed('fixed'),
  percent('percent');

  new(this.value);

  final String value;

  static LateFeeKind? fromValue(String? value) {
    for (final kind in values) {
      if (kind.value == value) return kind;
    }
    return null;
  }
}

/// A lease's optional late fee: once per late charge, after [graceDays], a
/// fixed [amount] or a [percent] ("5.00") of what is still unpaid.
class LateFee {
  const new({
    required this.kind,
    required this.graceDays,
    this.amount,
    this.percent,
  });

  final LateFeeKind kind;
  final int graceDays;
  final Money? amount;
  final String? percent;

  static LateFee? fromLocal(LocalLease lease) {
    final kind = LateFeeKind.fromValue(lease.lateFeeKind);
    if (kind == null) return null;
    return LateFee(
      kind: kind,
      graceDays: lease.lateFeeGraceDays ?? 0,
      amount: lease.lateFeeAmount == null
          ? null
          : Money.fromText(lease.lateFeeAmount!, lease.lateFeeCurrency!),
      percent: lease.lateFeePercent,
    );
  }
}
