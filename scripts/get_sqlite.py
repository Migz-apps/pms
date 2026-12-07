"""Download the SQLite source the app compiles into its Android builds.

The sqlite3 package normally downloads ready-made SQLite libraries from github.com, which
the development network blocks. Android builds therefore compile SQLite from this source
file instead (see hooks in app/pubspec.yaml). The version is pinned and the download is
checked against the SHA3-256 hash published on sqlite.org/download.html.

Usage: python scripts/get_sqlite.py   (run-app.ps1 calls it when the file is missing)
"""

import hashlib
import io
import sys
import urllib.request
import zipfile
from pathlib import Path

VERSION = "3.54.1"
URL = "https://sqlite.org/2026/sqlite-amalgamation-3540100.zip"
SHA3_256 = "92281c86e2957f9b9305890f9ac04204caa7b677cc868dc326d942689df28e30"
FOLDER_IN_ZIP = "sqlite-amalgamation-3540100"
FILES = ("sqlite3.c", "sqlite3.h")
TIMEOUT_SECONDS = 120

TARGET = Path(__file__).resolve().parent.parent / "app" / "third_party" / "sqlite"


def main():
    if all((TARGET / name).exists() for name in FILES):
        print(f"SQLite {VERSION} source already in {TARGET}")
        return 0

    print(f"Downloading SQLite {VERSION} from sqlite.org ...")
    with urllib.request.urlopen(URL, timeout=TIMEOUT_SECONDS) as response:  # noqa: S310
        archive = response.read()
    actual = hashlib.sha3_256(archive).hexdigest()
    if actual != SHA3_256:
        print(f"Checksum mismatch: expected {SHA3_256}, got {actual}. Nothing was saved.")
        return 1

    TARGET.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(io.BytesIO(archive)) as zipped:
        for name in FILES:
            (TARGET / name).write_bytes(zipped.read(f"{FOLDER_IN_ZIP}/{name}"))
    print(f"Saved {', '.join(FILES)} to {TARGET}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
