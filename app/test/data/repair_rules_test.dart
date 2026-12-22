import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/repair.dart';

// The cases the server's tests read too (backend/maintenance/tests/
// test_workflow.py), so the phone offers exactly the actions the server takes.
final List<Map<String, dynamic>> _cases = (jsonDecode(
  File('../backend/maintenance/tests/workflow_cases.json').readAsStringSync(),
) as List<dynamic>).cast<Map<String, dynamic>>();

const List<RepairAction> _actions = [
  RepairAction.changed,
  RepairAction.assigned,
  RepairAction.started,
  RepairAction.done,
  RepairAction.confirmed,
  RepairAction.notFixed,
  RepairAction.cancelled,
  RepairAction.note,
];

RepairStatus? _expected(RepairAction action, RepairRole role, RepairStatus s) {
  for (final item in _cases) {
    if (item['kind'] == action.value && item['role'] == role.name) {
      final target = (item['moves'] as Map)[s.value] as String?;
      return target == null ? null : RepairStatus.fromValue(target);
    }
  }
  return null;
}

void main() {
  test('each action moves as the shared cases say', () {
    for (final action in _actions) {
      for (final role in RepairRole.values) {
        for (final status in RepairStatus.values) {
          expect(
            nextRepairStatus(action, status, {role}),
            _expected(action, role, status),
            reason: '${action.value} by ${role.name} from ${status.value}',
          );
        }
      }
    }
  });

  test('a tenant can confirm or say not fixed once the work is done', () {
    expect(repairActions(RepairStatus.done, {RepairRole.tenant}), [
      RepairAction.confirmed,
      RepairAction.notFixed,
      RepairAction.note,
    ]);
    expect(repairActions(RepairStatus.inProgress, {RepairRole.tenant}), [
      RepairAction.note,
    ]);
  });

  test('nothing more happens to a finished repair', () {
    for (final status in [RepairStatus.confirmed, RepairStatus.cancelled]) {
      expect(repairActions(status, RepairRole.values.toSet()), isEmpty);
      expect(status.finished, isTrue);
    }
  });
}
