"""Cover, how to read, and sections 1 to 4."""

from docx.shared import Pt

from product_overview.layout import APP, MUTED, bullets, doc, h1, h3, p, table


def add():
    # =====================================================================
    # Cover
    # =====================================================================
    for _ in range(6):
        doc.add_paragraph()
    title = doc.add_paragraph()
    r = title.add_run(APP)
    r.bold = True
    r.font.size = Pt(40)
    sub = doc.add_paragraph()
    r = sub.add_run("Product Overview")
    r.font.size = Pt(22)
    tag = doc.add_paragraph()
    r = tag.add_run("Property management and rentals, built for African cities. Launching in Rwanda, designed for many countries.")
    r.font.size = Pt(13)
    r.font.color.rgb = MUTED
    doc.add_paragraph()
    for line in ("Document version 1.1 · 19 December 2026",
                 "Product stage: in development (nothing is live yet)",
                 "Audience: investors and partners",
                 "This is a living document. It is updated every time a feature is built and checked."):
        para = doc.add_paragraph()
        rr = para.add_run(line)
        rr.font.size = Pt(11)
        rr.font.color.rgb = MUTED

    # =====================================================================
    # How to read
    # =====================================================================
    h1("How to read this document")
    p(f"This document describes every feature planned for {APP}, how the product works for each type of user, and how it makes money. "
      "It is kept up to date as development progresses, so it always shows what exists today and what is still to come.")
    h3("Feature status")
    table(["Status", "Meaning"], [
        ("Planned", "Designed and agreed, not built yet. The phase (Phase 1, 2, 3 or Later) shows when it is scheduled. "
                    "Later means it depends on an outside partner, such as a payment provider."),
        ("In progress", "Currently being built."),
        ("Available", "Built, tested and checked. Usable in the app."),
    ], (3.5, 12.9))
    h3("Contents")
    for line in ("1. Summary", "2. The problem", "3. The solution and product principles", "4. Who uses the app",
                 "5. How it works: user journeys", "6. Feature catalogue", "7. What visitors can do without an account",
                 "8. Business model", "9. Technology, security and data protection", "10. Built for many countries",
                 "11. Partnership opportunities", "12. Roadmap", "13. Glossary", "14. Document history"):
        para = doc.add_paragraph(line)
        para.paragraph_format.space_after = Pt(2)

    # =====================================================================
    # 1. Summary
    # =====================================================================
    h1("1. Summary")
    p(f"{APP} is a mobile-first platform that lets property owners run their rentals from their phone, and lets tenants pay rent, "
      "report problems and keep every receipt in one place. Once landlords manage their buildings on the platform, their vacant units "
      "become listings that people looking for a home or a shop can browse, so the platform grows into a rental marketplace.")
    p("The product is built in this order on purpose:")
    bullets([
        ("Property management first. ", "Landlords get value from day one: rent collected by mobile money, automatic reminders, arrears tracking, "
         "maintenance requests and clear statements, even if they never list a vacancy."),
        ("Marketplace second. ", "Every managed building already holds verified owners and real units, so listings are trustworthy from the start "
         "and supply exists before the marketplace opens."),
        ("Residential and commercial. ", "Apartments, houses and rooms as well as offices, shops, market stalls and warehouses, "
         "in the same app and the same building if needed."),
    ])
    p("Who it serves: individual landlords, owners living abroad, property managers and agencies, commercial landlords, tenants (people and companies), "
      "caretakers and other staff, maintenance vendors, and property agents.")

    # =====================================================================
    # 2. Problem
    # =====================================================================
    h1("2. The problem")
    h3("For landlords")
    bullets([
        "Rent is chased by phone calls and visits; payments arrive in cash, by mobile money or bank transfer, and are tracked in notebooks.",
        "There is no clear view of who has paid, who is late and how much is owed across a building or several buildings.",
        "Maintenance requests come through calls and messages, with no record of cost or follow-up.",
        "Owners living abroad depend entirely on relatives or caretakers to know what is happening with their property.",
        "Finding tenants depends on informal brokers and social media posts.",
    ])
    h3("For tenants")
    bullets([
        "No proper receipts or payment history, which leads to disputes.",
        "Repair requests get lost or ignored, with no way to follow progress.",
        "Paying large amounts upfront is common and hard to manage.",
    ])
    h3("For people looking for a place")
    bullets([
        "Searching means walking around with brokers and sometimes paying visit fees.",
        "Listings on social media are often outdated, inaccurate or fake, and deposit scams exist.",
        "Little reliable information on price, condition or the landlord's track record.",
    ])
    h3("For commercial property")
    bullets([
        "Service charges, VAT and multi-year lease terms are tracked in spreadsheets.",
        "Company tenants need proper invoices and several people involved (finance, office manager).",
    ])

    # =====================================================================
    # 3. Solution
    # =====================================================================
    h1("3. The solution and product principles")
    p(f"{APP} gives each type of user an app suited to what they do, on a single account with roles they can switch between "
      "(for example, a landlord who also rents a flat elsewhere).")
    h3("Product principles")
    bullets([
        ("Mobile money first. ", "Paying rent should feel like any other mobile money payment. Cards and bank transfers are supported too."),
        ("Works on modest phones and slow connections. ", "Small app size, compressed photos, offline viewing of key data, and SMS when push notifications fail."),
        ("Money handled with accounting discipline. ", "Every amount is recorded in a double-entry ledger and reconciled daily, so balances are always provable."),
        ("Landlords keep their own leases. ", f"Owners upload the lease they already use (PDF or photos). {APP} does not write legal contracts."),
        ("Status at a glance. ", "A building is shown as a grid of its units, each marked paid, partly paid, late or vacant."),
        ("Several languages from the start. ", "Kinyarwanda, English and French at launch; more added per country."),
        ("Built for many countries. ", "Currencies, phone number rules, languages, taxes and payment providers are configurable per country."),
    ])

    # =====================================================================
    # 4. Users
    # =====================================================================
    h1("4. Who uses the app")
    table(["Role", "Who", "What they mainly do"], [
        ("Visitor", "Anyone, without an account", "Browse and search listings (marketplace phase)."),
        ("Tenant / seeker", "People renting or looking for a place", "Pay rent, get receipts, report problems, read announcements; later search and apply for places."),
        ("Landlord", "Individual owners, including owners living abroad", "Add buildings and units, invite tenants, collect rent, approve repairs, read statements."),
        ("Organisation", "Agencies, property managers, commercial landlords", "Manage many buildings with a team and permissions, mainly from the web app."),
        ("Company tenant", "Businesses renting offices or shops", "Several users per company: finance pays, office manager reports issues."),
        ("Partner Agent", "Property agents and brokers", "Bring landlords to the platform for a commission; later list properties on owners' behalf."),
        ("Staff", "Caretakers, security, accountants, property managers", "Handle tasks and repairs for the buildings they are assigned to."),
        ("Vendor", "Plumbers, electricians, cleaners, movers", "Receive jobs, send quotes, get paid and rated."),
        ("Platform admin", f"The {APP} team", "Verify users and properties, handle fraud reports, monitor payments, support users."),
    ], (3.2, 5.0, 8.2))
