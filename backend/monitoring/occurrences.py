"""Turns what failed into an Occurrence (monitoring.errors): a Python exception on the
server, or an error report sent by the phone app or the console."""

import re
import traceback
from pathlib import Path

from django.conf import settings

from monitoring.errors import Occurrence
from monitoring.models import Source

# A Dart stack frame: "#0      HomePage.build (package:pms/ui/home.dart:12:5)".
DART_FRAME = re.compile(r"^#\d+\s+(?P<function>.+?) \((?P<uri>[^()]+?)(?::\d+)*\)$")
OWN_DART_CODE = "package:pms/"
# Without frames (minified web code), the start of the message tells errors apart.
MESSAGE_KEY_LENGTH = 80
DIGITS = re.compile(r"\d+")


def server_occurrence(exc_info, **context):
    """An Occurrence from `sys.exc_info()` (or a log record's exc_info)."""
    kind_type, error, tb = exc_info
    frames = traceback.extract_tb(tb)
    own = [frame for frame in reversed(frames) if _is_own_code(frame.filename)]
    innermost = own[0] if own else (frames[-1] if frames else None)
    return Occurrence(
        source=Source.SERVER,
        kind=_kind(kind_type),
        message=str(error),
        stack="".join(traceback.format_exception(kind_type, error, tb)),
        frames=tuple(f"{_relative(frame.filename)}:{frame.name}" for frame in own),
        location=_location(innermost),
        **context,
    )


def app_occurrence(report, **context):
    """An Occurrence from one validated report of the phone app or the console."""
    stack = report.get("stack", "")
    frames = []
    for line in stack.splitlines():
        match = DART_FRAME.match(line.strip())
        if match and match["uri"].startswith(OWN_DART_CODE):
            frames.append(f"{match['uri']}:{match['function']}")
    if not frames:
        frames = [DIGITS.sub("#", report.get("message", ""))[:MESSAGE_KEY_LENGTH]]
    return Occurrence(
        source=report["platform"],
        kind=report["kind"],
        message=report.get("message", ""),
        stack=stack,
        frames=tuple(frames),
        location=frames[0] if frames[0].startswith(OWN_DART_CODE) else "",
        occurred_at=report["occurred_at"],
        app_version=report.get("app_version", ""),
        app_build=report.get("app_build"),
        **context,
    )


def _kind(kind_type):
    module = kind_type.__module__
    name = kind_type.__qualname__
    return name if module == "builtins" else f"{module}.{name}"


def _is_own_code(filename):
    path = Path(filename)
    return path.is_relative_to(settings.BASE_DIR) and not {".venv", "site-packages"} & set(
        path.parts
    )


def _relative(filename):
    path = Path(filename)
    return path.relative_to(settings.BASE_DIR).as_posix() if _is_own_code(filename) else path.name


def _location(frame):
    if frame is None:
        return ""
    return f"{_relative(frame.filename)}:{frame.lineno} in {frame.name}"
