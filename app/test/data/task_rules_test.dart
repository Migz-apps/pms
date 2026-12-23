import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/models/task.dart';

// The cases the server's tests read too (backend/tasks/tests/test_workflow.py),
// so the phone offers exactly the actions the server takes.
final List<Map<String, dynamic>> _cases = (jsonDecode(
  File('../backend/tasks/tests/workflow_cases.json').readAsStringSync(),
) as List<dynamic>).cast<Map<String, dynamic>>();

const List<TaskAction> _actions = [
  TaskAction.changed,
  TaskAction.done,
  TaskAction.reopened,
  TaskAction.cancelled,
];

TaskStatus? _expected(TaskAction action, TaskRole role, TaskStatus status) {
  for (final item in _cases) {
    if (item['kind'] == action.value && item['role'] == role.name) {
      final target = (item['moves'] as Map)[status.value] as String?;
      return target == null ? null : TaskStatus.fromValue(target);
    }
  }
  return null;
}

void main() {
  test('each action moves as the shared cases say', () {
    for (final action in _actions) {
      for (final role in TaskRole.values) {
        for (final status in TaskStatus.values) {
          expect(
            nextTaskStatus(action, status, {role}),
            _expected(action, role, status),
            reason: '${action.value} by ${role.name} from ${status.value}',
          );
        }
      }
    }
  });

  test('the cases name only known actions, roles and statuses', () {
    for (final item in _cases) {
      expect(_actions.map((a) => a.value), contains(item['kind']));
      expect(TaskRole.values.map((r) => r.name), contains(item['role']));
    }
  });

  test('the person given a task only marks it done', () {
    expect(taskActions(TaskStatus.open, {TaskRole.assignee}), [
      TaskAction.done,
    ]);
    expect(taskActions(TaskStatus.done, {TaskRole.manager}), [
      TaskAction.reopened,
    ]);
    expect(taskActions(TaskStatus.cancelled, TaskRole.values.toSet()), isEmpty);
  });
}
