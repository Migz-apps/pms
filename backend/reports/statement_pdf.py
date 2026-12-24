"""The owner statement as a PDF, in the language active when it is made (the reader's): for a
period and one building or all of them, what each tenant owed and paid, the income charged,
the money paid out and the net. Only text from the records is written: no templates or
HTML. Amounts are in the organisation's currency, named once at the top."""

from dataclasses import dataclass
from datetime import date

from django.utils.translation import gettext as _
from fpdf import FPDF
from fpdf.enums import Align, XPos, YPos
from fpdf.fonts import FontFace

from billing.receipt_pdf import DATE_FORMAT, FONT, FONTS
from core.money import Money
from notifications.values import PLACE_SEPARATOR

LINE = 6
BOLD = FontFace(emphasis="BOLD")
# Place, tenant, then four amounts: 190 mm, the width inside A4's margins.
TENANT_COLUMNS = (46, 44, 25, 25, 25, 25)
EXPENSE_COLUMNS = (22, 34, 52, 52, 30)


@dataclass(frozen=True)
class Statement:
    organisation: object
    period: object  # reports.periods.Period
    figures: object  # reports.figures.IncomeAndExpenses
    rows: list  # Of (Lease, reports.figures.LeaseRow)
    expenses: list  # Of expenses.models.Expense
    made_on: date


def _kinds():
    return {
        "rent": _("Rent"),
        "service_charge": _("Service charges"),
        "utilities": _("Utilities"),
        "late_fee": _("Late fees"),
        "other": _("Other charges"),
        "deposit_deductions": _("Deposit deductions kept"),
    }


def _categories():
    return {
        "repairs": _("Repairs"),
        "staff": _("Staff wages"),
        "cleaning": _("Cleaning"),
        "security": _("Security"),
        "utilities": _("Utilities"),
        "insurance": _("Insurance"),
        "taxes_and_fees": _("Taxes and fees"),
        "other": _("Other costs"),
    }


def _number(money):
    """The amount without its currency, which the page names once."""
    return str(money).split(" ", 1)[1]


def _place(building, unit):
    if building is None:
        return _("All buildings")
    return building.name if unit is None else f"{building.name}{PLACE_SEPARATOR}{unit.name}"


class _Page(FPDF):
    def __init__(self):
        super().__init__(unit="mm", format="A4")
        self.add_font(FONT, "", FONTS / "PlusJakartaSans-Regular.ttf")
        self.add_font(FONT, "B", FONTS / "PlusJakartaSans-Bold.ttf")
        self.set_auto_page_break(auto=True, margin=15)
        self.add_page()

    def heading(self, text):
        self.ln(LINE / 2)
        self.set_font(FONT, "B", 12)
        self.cell(text=text, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
        self.set_font(FONT, "", 9)

    def note(self, text):
        self.set_font(FONT, "", 8)
        self.multi_cell(0, LINE / 1.5, text=text, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
        self.set_font(FONT, "", 9)

    def pairs(self, rows):
        """Label and amount rows; a row given as (label, amount, True) is in bold."""
        with self.table(
            col_widths=(self.epw - 50, 50),
            borders_layout="HORIZONTAL_LINES",
            first_row_as_headings=False,
            line_height=LINE,
            text_align=(Align.L, Align.R),
        ) as table:
            for label, amount, *bold in rows:
                style = BOLD if bold else None
                row = table.row()
                row.cell(label, style=style)
                row.cell(_number(amount), style=style)

    def grid(self, widths, headings, rows, aligns):
        with self.table(
            col_widths=widths,
            borders_layout="HORIZONTAL_LINES",
            line_height=LINE,
            text_align=aligns,
            headings_style=BOLD,
        ) as table:
            table.row(headings)
            for row in rows:
                table.row(row)


def _header(pdf, statement):
    period = statement.period
    pdf.set_font(FONT, "B", 16)
    pdf.cell(text=statement.organisation.name, new_x=XPos.LMARGIN, new_y=YPos.NEXT)
    pdf.set_font(FONT, "", 11)
    lines = (
        _("Statement for %(start)s to %(end)s")
        % {"start": f"{period.start:{DATE_FORMAT}}", "end": f"{period.end:{DATE_FORMAT}}"},
        _place(period.building, None),
        _("Amounts in %(currency)s. Made on %(day)s.")
        % {"currency": statement.figures.currency, "day": f"{statement.made_on:{DATE_FORMAT}}"},
    )
    for line in lines:
        pdf.cell(text=line, new_x=XPos.LMARGIN, new_y=YPos.NEXT)


def _tenants(pdf, statement):
    pdf.heading(_("Tenants"))
    if not statement.rows:
        pdf.note(_("Nothing was owed or paid in this period."))
        return
    zero = Money.zero(statement.figures.currency)
    rows = [
        (
            _place(lease.unit.building, lease.unit),
            lease.tenant.full_name,
            *(_number(amount) for amount in (row.owed_at_start, row.charged, row.received)),
            _number(row.owed_at_end),
        )
        for lease, row in statement.rows
    ]
    totals = [
        sum((getattr(row, name) for _lease, row in statement.rows), zero)
        for name in ("owed_at_start", "charged", "received", "owed_at_end")
    ]
    rows.append((_("All tenants"), "", *(_number(total) for total in totals)))
    headings = (_("Place"), _("Tenant"), _("Owed at the start"), _("Invoiced"), _("Paid"))
    pdf.grid(
        TENANT_COLUMNS,
        (*headings, _("Owed at the end")),
        rows,
        (Align.L, Align.L, Align.R, Align.R, Align.R, Align.R),
    )
    held = sum((row.deposit_held for _lease, row in statement.rows), zero)
    pdf.ln(LINE / 2)
    pdf.pairs([(_("Deposits held at the end"), held)])


def _income(pdf, statement):
    figures = statement.figures
    pdf.heading(_("Income and expenses"))
    kinds, categories = _kinds(), _categories()
    rows = [(kinds[kind], amount) for kind, amount in figures.charged.items()]
    rows.append((_("Income charged"), figures.charged_total, True))
    rows += [(categories[name], amount) for name, amount in figures.paid_out.items()]
    rows += [
        (_("Paid out"), figures.paid_out_total, True),
        (_("Money received from tenants"), figures.received, True),
        (_("Net: money received less money paid out"), figures.net, True),
    ]
    pdf.pairs(rows)
    pdf.ln(LINE / 2)
    pdf.note(
        _(
            "Charges count on the day they were issued, less credits and reversals. Opening "
            "balances (owed before the platform) are not income; deposits are held, not "
            "earned, and only the deductions kept count as income."
        )
    )


def _expenses(pdf, statement):
    pdf.heading(_("Money paid out"))
    if not statement.expenses:
        pdf.note(_("Nothing was paid out in this period."))
        return
    categories = _categories()
    rows = []
    for expense in statement.expenses:
        category = categories[expense.category]
        amount = expense.amount
        if expense.reverses_id is not None:
            category = _("%(category)s (reversal)") % {"category": category}
            amount = -amount
        place = _place(expense.building, expense.unit)
        paid_on = f"{expense.paid_on:{DATE_FORMAT}}"
        rows.append((paid_on, category, place, expense.paid_to, _number(amount)))
    pdf.grid(
        EXPENSE_COLUMNS,
        (_("Paid on"), _("Category"), _("Place"), _("Paid to"), _("Amount")),
        rows,
        (Align.L, Align.L, Align.L, Align.L, Align.R),
    )


def statement_pdf(statement):
    """The PDF's bytes."""
    pdf = _Page()
    pdf.set_title(_("Statement"))
    _header(pdf, statement)
    _tenants(pdf, statement)
    _income(pdf, statement)
    _expenses(pdf, statement)
    pdf.ln(LINE)
    pdf.note(
        _("This statement is made from the records kept by the landlord. It is not a tax document.")
    )
    return bytes(pdf.output())
