"""pre-push hook: refuse any push that targets main.

GitHub Free cannot protect main on a private repo, so this is the guard.
pre-commit sets PRE_COMMIT_REMOTE_BRANCH to the branch being pushed to.
"""

import os
import sys

PROTECTED_BRANCHES = {"refs/heads/main", "main"}


def main() -> int:
    target = os.environ.get("PRE_COMMIT_REMOTE_BRANCH", "")
    if target in PROTECTED_BRANCHES:
        print("Pushing to main is not allowed. Push a feature branch and open a PR.")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
