"""Fail when a code file is longer than the repo limit (300 lines).

Paths come as arguments, or one per line on stdin when the only argument is "-"
(scripts/check.ps1: the whole repo's paths are longer than a Windows command line)."""

import sys
from pathlib import Path

MAX_LINES = 300


def main(paths: list[str]) -> int:
    too_long = []
    for path in paths:
        with Path(path).open(encoding="utf-8", errors="replace") as handle:
            line_count = sum(1 for _ in handle)
        if line_count > MAX_LINES:
            too_long.append((path, line_count))

    for path, line_count in too_long:
        print(f"{path}: {line_count} lines (limit {MAX_LINES}). Split it into smaller files.")
    return 1 if too_long else 0


if __name__ == "__main__":
    args = sys.argv[1:]
    if args == ["-"]:
        # PowerShell starts piped text with a byte order mark.
        sys.stdin.reconfigure(encoding="utf-8-sig")
        args = [line.strip() for line in sys.stdin if line.strip()]
    sys.exit(main(args))
