"""A receipt as a PDF, in the language active when it is made (the reader's). Only text from
the records is written: no templates or HTML. The receipt says it is not a tax invoice: the
platform does not issue EBM invoices (see ROADMAP, Later)."""

from pathlib import Path

from django.utils.translation import gettext as _
from fpdf import FPDF
from fpdf.enums import XPos, YPos
from fpdf.fonts import FontFace

from billing.models import Payment

FONTS = Path(__file__).parent / "fonts"
FONT = "PlusJakartaSans"
DATE_FORMAT = "%d/%m/%Y"
# A5, in millimetres.
PAGE = (148, 210)
LABEL_WIDTH = 48
LINE = 8


def _methods():
    return {
        Payment.Method.CASH: _("Cash"),
        Payment.Method.BANK: _("Bank"),
        Payment.Method.MOBILE_MONEY: _("Mobile money"),
    }


def _rows(receipt):
    payment = receipt.payment
    lease = payment.lease
    balance = receipt.balance_after
    rows = [
        (_("Received from"), lease.tenant.full_name),
        (_("For"), f"{lease.unit.building.name} · {lease.unit.name}"),
        (_("Amount"), str(payment.amount)),
        (_("Paid on"), payment.paid_on.strftime(DATE_FORMAT)),
        (_("Paid by"), _methods()[payment.method]),
    ]
    if payment.reference:
        rows.append((_("Reference"), payment.reference))
    if balance.hundredths >= 0:
        rows.append((_("Still owed after this payment"), str(balance)))
    else:
        rows.append((_("Credit after this payment"), str(-balance)))
    rows.append((_("Receipt date"), receipt.issued_on.strftime(DATE_FORMAT)))
    return rows


def receipt_pdf(receipt):
    """The PDF's bytes."""
    payment = receipt.payment
    pdf = FPDF(unit="mm", format=PAGE)
    pdf.set_title(f"{_('Receipt')} {receipt.number}")
    pdf.add_font(FONT, "", FONTS / "PlusJakartaSans-Regular.ttf")
    pdf.add_font(FONT, "B", FONTS / "PlusJakartaSans-Bold.ttf")
    pdf.add_page()
    pdf.set_font(FONT, "B", 16)
    pdf.cell(text=receipt.organisation.name, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
    pdf.set_font(FONT, "", 12)
    pdf.cell(text=f"{_('Receipt')} {receipt.number}", new_x=XPos.LMARGIN, new_y=YPos.NEXT)
    pdf.ln(LINE / 2)
    pdf.set_font(FONT, "", 10)
    # A table, so a long label (some languages) wraps in its column instead of running
    # into the value.
    with pdf.table(
        col_widths=(LABEL_WIDTH, pdf.epw - LABEL_WIDTH),
        borders_layout="NONE",
        first_row_as_headings=False,
        line_height=LINE / 2,
        padding=(LINE / 4, LINE / 4, LINE / 4, 0),
        text_align="LEFT",
    ) as table:
        for label, value in _rows(receipt):
            row = table.row()
            row.cell(label)
            row.cell(value, style=FontFace(emphasis="BOLD"))
    if hasattr(payment, "reversal"):
        pdf.ln(LINE / 2)
        pdf.set_font(FONT, "B", 10)
        pdf.multi_cell(
            0,
            LINE / 1.5,
            text=_("This payment was reversed on %(date)s: %(reason)s")
            % {
                "date": payment.reversal.reversed_on.strftime(DATE_FORMAT),
                "reason": payment.reversal.reason,
            },
        )
    pdf.ln(LINE)
    pdf.set_font(FONT, "", 8)
    pdf.multi_cell(
        0,
        LINE / 2,
        text=_(
            "This receipt confirms a payment recorded by the landlord. "
            "It is not an EBM tax invoice."
        ),
    )
    return bytes(pdf.output())
