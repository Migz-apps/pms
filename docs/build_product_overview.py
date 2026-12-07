"""Build the investor and partner document docs/Product-Overview.docx.

Usage (needs python-docx):
    uv run --with python-docx python docs/build_product_overview.py docs/Product-Overview.docx

Each section lives in docs/product_overview/. When a feature is built and checked, change its
status in catalogue.py to "Available" and add a line to the document history in closing.py.
"""

import os
import sys

from product_overview import catalogue, closing, intro, journeys
from product_overview.layout import doc


def main(out):
    for section in (intro, journeys, catalogue, closing):
        section.add()
    os.makedirs(os.path.dirname(out), exist_ok=True)
    doc.save(out)
    print("saved", out)


if __name__ == "__main__":
    main(sys.argv[1])
