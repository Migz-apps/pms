"""Phone numbers and emails removed from error texts before they are stored: messages and stack
traces may quote what someone typed. Best effort: what looks like neither stays as it is."""

import re

EMAIL = re.compile(r"[\w.+-]+@[\w-]+(?:\.[\w-]+)+")
# Seven digits or more, with an optional + and single spaces or dashes between them. Line
# numbers are shorter; a long number that is not a phone number is hidden too.
PHONE = re.compile(r"\+?\d(?:[ -]?\d){6,}")


def scrubbed(text, limit):
    """`text` without emails and phone numbers, cut to `limit` characters."""
    text = EMAIL.sub("[email]", text or "")
    text = PHONE.sub("[number]", text)
    return text[:limit]
