"""The repair rules match the cases the phone is tested with too (workflow_cases.json)."""

import json
from pathlib import Path

import pytest

from maintenance import workflow
from maintenance.models import Status

CASES = json.loads((Path(__file__).parent / "workflow_cases.json").read_text(encoding="utf-8"))
ACTIONS = sorted(workflow.MOVES)
ROLES = (workflow.MANAGER, workflow.ASSIGNEE, workflow.TENANT, workflow.REPORTER)


def expected(kind, role, status):
    for case in CASES:
        if case["kind"] == kind and case["role"] == role:
            return case["moves"].get(status)
    return None


@pytest.mark.parametrize("kind", ACTIONS)
@pytest.mark.parametrize("role", ROLES)
@pytest.mark.parametrize("status", Status.values)
def test_each_action_moves_as_the_cases_say(kind, role, status):
    assert workflow.next_status(kind, status, {role}) == expected(kind, role, status)


def test_the_cases_name_only_known_actions_roles_and_statuses():
    for case in CASES:
        assert case["kind"] in ACTIONS
        assert case["role"] in ROLES
        assert set(case["moves"]) | set(case["moves"].values()) <= set(Status.values)


def test_nothing_happens_to_a_finished_repair():
    for kind in ACTIONS:
        for status in workflow.FINISHED:
            assert workflow.next_status(kind, status, set(ROLES)) is None
