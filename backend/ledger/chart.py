"""The chart of accounts every organisation gets, and how each money movement is posted.

Plain values only (no models), so migrations can use them too.
"""

MONEY_RECEIVED = "money_received"
DEPOSITS_HELD = "deposits_held"
DEPOSIT_DEDUCTIONS = "deposit_deductions"
TENANTS_OWE = "tenants_owe"
RENT_INCOME = "rent_income"
SERVICE_CHARGE_INCOME = "service_charge_income"
UTILITIES_INCOME = "utilities_income"
LATE_FEE_INCOME = "late_fee_income"
OTHER_INCOME = "other_income"
# What tenants already owed when the landlord started using the platform: not income of
# the period it is entered in, so it stays out of income totals and tax reports.
OPENING_BALANCES = "opening_balances"
# What the landlord paid to repair a building or unit (expenses.Expense).
REPAIR_COSTS = "repair_costs"

# Cash, bank and mobile money are one account: each payment records how it was paid, and
# money paid out (deposit refunds, expenses) leaves it the same way.
ACCOUNT_TYPES = {
    MONEY_RECEIVED: "asset",
    DEPOSITS_HELD: "liability",
    DEPOSIT_DEDUCTIONS: "income",
    TENANTS_OWE: "asset",
    RENT_INCOME: "income",
    SERVICE_CHARGE_INCOME: "income",
    UTILITIES_INCOME: "income",
    LATE_FEE_INCOME: "income",
    OTHER_INCOME: "income",
    OPENING_BALANCES: "equity",
    REPAIR_COSTS: "expense",
}

# Per expense category, the account debited when it is paid (money received is credited).
EXPENSE_ACCOUNTS = {
    "repairs": REPAIR_COSTS,
}

# Per deposit entry kind: the ledger transaction kind, the account debited and the account
# credited. A deduction is income the landlord keeps, for example for damage.
DEPOSIT_POSTINGS = {
    "received": ("deposit_received", MONEY_RECEIVED, DEPOSITS_HELD),
    "deduction": ("deposit_deduction", DEPOSITS_HELD, DEPOSIT_DEDUCTIONS),
    "refund": ("deposit_refund", DEPOSITS_HELD, MONEY_RECEIVED),
}

# Per invoice kind, the account credited when it is issued (tenants owe is debited). A
# credit for unused days is the opposite of the rent it reduces.
INVOICE_INCOME = {
    "rent": RENT_INCOME,
    "service_charge": SERVICE_CHARGE_INCOME,
    "utilities": UTILITIES_INCOME,
    "late_fee": LATE_FEE_INCOME,
    "other": OTHER_INCOME,
    "opening_balance": OPENING_BALANCES,
}
