"""The chart of accounts every organisation gets, and how each deposit movement is posted.

Plain values only (no models), so migrations can use them too.
"""

MONEY_RECEIVED = "money_received"
DEPOSITS_HELD = "deposits_held"
DEPOSIT_DEDUCTIONS = "deposit_deductions"
TENANTS_OWE = "tenants_owe"
RENT_INCOME = "rent_income"

# Cash, bank and mobile money are one account until payments record how they were paid.
ACCOUNT_TYPES = {
    MONEY_RECEIVED: "asset",
    DEPOSITS_HELD: "liability",
    DEPOSIT_DEDUCTIONS: "income",
    TENANTS_OWE: "asset",
    RENT_INCOME: "income",
}

# Per deposit entry kind: the ledger transaction kind, the account debited and the account
# credited. A deduction is income the landlord keeps, for example for damage.
DEPOSIT_POSTINGS = {
    "received": ("deposit_received", MONEY_RECEIVED, DEPOSITS_HELD),
    "deduction": ("deposit_deduction", DEPOSITS_HELD, DEPOSIT_DEDUCTIONS),
    "refund": ("deposit_refund", DEPOSITS_HELD, MONEY_RECEIVED),
}
