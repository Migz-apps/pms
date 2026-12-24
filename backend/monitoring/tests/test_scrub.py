import pytest

from monitoring.scrub import scrubbed


@pytest.mark.parametrize(
    "text",
    [
        "Invalid phone +250788123456",
        "Invalid phone 0788 123 456",
        "Invalid phone 078-812-3456",
        "No account for owner.name+tag@example.co.rw",
    ],
)
def test_phone_numbers_and_emails_are_hidden(text):
    result = scrubbed(text, 200)

    assert "788" not in result
    assert "example" not in result
    assert result.startswith(("Invalid phone [number]", "No account for [email]"))


def test_line_numbers_and_short_numbers_stay():
    text = 'File "billing/issuing.py", line 123, in bill_lease: 42 leases'

    assert scrubbed(text, 200) == text


def test_texts_are_cut_to_the_limit():
    assert scrubbed("a" * 50, 10) == "a" * 10
    assert scrubbed(None, 10) == ""
