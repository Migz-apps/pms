"""Sections 7 to 14: visitors, business model, technology, countries, partners, roadmap, glossary and history."""

from product_overview.layout import MUTED, bullets, h1, h3, p, table


def add():
    # =====================================================================
    # 7. Guests
    # =====================================================================
    h1("7. What visitors can do without an account")
    p("Applies from the marketplace phase. Browsing stays open to everyone; an account is needed only to act.")
    table(["Without an account", "With an account"], [
        ("Browse, search and filter listings; map view", "See the exact address and map pin"),
        ("Full listing details: photos, price, features", "Contact the owner or agent, chat"),
        ("Owner verification badge and rating", "Book a viewing, apply, upload documents"),
        ("Area information; share a listing link", "Save favourites and searches, get alerts"),
        ("Choose language and currency", "Report a listing, write reviews"),
        ("", "List a property, pay rent, everything after moving in"),
    ], (8.2, 8.2))

    # =====================================================================
    # 8. Business model
    # =====================================================================
    h1("8. Business model")
    p("People looking for a place and tenants use the app for free. Revenue comes from the money and services that already flow through property.")
    table(["Revenue stream", "How it works"], [
        ("Rent collection fee", "A small percentage of rent paid through the app, or a flat fee per unit per month. The main revenue source; no upfront cost for small landlords."),
        ("Subscriptions", "Plans for agencies and commercial landlords (team accounts, web dashboard, tax features, reports). Sold on the web."),
        ("Placement fee", "Charged to the landlord when a tenant found through the platform signs a lease, set below typical broker fees."),
        ("Featured listings", "Paid placement for listings. Sold on the web."),
        ("Service commissions", "A share of maintenance jobs booked through the vendor marketplace and of prepaid electricity sold in the app."),
        ("Partner referrals", "Referral fees from insurers (rent and deposit cover) and lenders (spreading upfront rent into monthly payments)."),
    ], (4.2, 12.2))
    p("App store rules: Apple and Google require their own payment systems, with their own fees, for digital purchases made inside a mobile app. "
      "Rent, deposits and services delivered in the real world are not affected. Subscriptions and featured listings are therefore sold on the web "
      "app, and the core revenue is a fee on rent, which is a real-world payment.", italic=True, color=MUTED)

    # =====================================================================
    # 9. Technology
    # =====================================================================
    h1("9. Technology, security and data protection")
    table(["Part", "Choice", "Why"], [
        ("Mobile apps", "Flutter (Android and iOS from one codebase)", "One team builds both apps; smooth on modest phones."),
        ("Web app", "Flutter Web for dashboards; server-rendered pages for public listings", "Reuses mobile code; public pages are findable by search engines."),
        ("Backend", "Django with PostgreSQL and PostGIS", "Strong data integrity for money; map search; built-in admin for the back-office."),
        ("Background work", "Task queue for invoices, reminders and reconciliation", "Scheduled and retried reliably."),
        ("Hosting", "Local cloud provider in the launch country", "Keeps personal data in the country, as data protection law requires."),
        ("Integrations", "Payment, SMS, banking, tax and identity providers behind replaceable connectors", "Providers can change per country without rebuilding the app."),
    ], (3.0, 6.4, 7.0))
    h3("Security and data protection")
    bullets([
        "Identity numbers and documents encrypted at rest; all traffic encrypted in transit.",
        "Consent recorded; users can see and delete their data.",
        "Role-based access: each person sees only what their role allows.",
        "Audit log of sensitive actions.",
        "Payments handled by licensed providers; the platform does not store card details.",
        "Registration with the national data protection authority before public launch.",
    ])

    # =====================================================================
    # 10. Multi-country
    # =====================================================================
    h1("10. Built for many countries")
    p("Rwanda is the launch market. The product is designed so that a new country is a configuration and integration task, not a rebuild:")
    bullets([
        ("Currencies: ", "amounts stored with their currency; statements can show a second currency."),
        ("Locations: ", "map coordinates, which work the same way in every country."),
        ("Languages: ", "translations added per country."),
        ("Taxes: ", "tax rules and electronic invoicing connected per country."),
        ("Payment providers: ", "mobile money, card and bank providers connected per country through the same connector design."),
        ("Phone numbers and SMS: ", "each country's own number rules, stored in international format; SMS provider per country."),
    ])

    # =====================================================================
    # 11. Partnerships
    # =====================================================================
    h1("11. Partnership opportunities")
    table(["Partner type", "What the partnership enables"], [
        ("Payment providers and mobile money operators", "Rent collection, payouts to landlords and agents, card payments."),
        ("Banks", "Bank payouts, direct account connections, mortgage-holder landlords as a customer channel."),
        ("Insurers", "Rent guarantee, deposit cover and property insurance offered in the app."),
        ("Lenders and fintechs", "Spreading upfront rent into monthly payments for tenants."),
        ("Utility providers and resellers", "Prepaid electricity and utility bill payments in the app."),
        ("Property agencies and managers", "Managing their portfolios on the platform; bringing listings."),
        ("Owner and diaspora associations", "Reaching landlords and owners living abroad."),
    ], (6.0, 10.4))

    # =====================================================================
    # 12. Roadmap
    # =====================================================================
    h1("12. Roadmap")
    p("The product is built in phases. Work that depends on outside organisations (registrations, contracts, licences, live provider "
      "connections, pilots and app store publishing) is scheduled after the build, and the app is designed so those connections plug in without rework.")
    table(["Phase", "Focus", "Status"], [
        ("Phase 0", "Foundations: a thin end-to-end version of the app, groundwork that is costly to add later (organisations, money model, offline support, country settings, languages), design system", "Available"),
        ("Phase 1", "Property management: accounts, properties, tenants and leases, ledger, billing with recorded payments, tenant view, bulk import, notifications, maintenance, staff, dashboards, platform console, hardening", "In progress"),
        ("Phase 2", "Web app and business features: web dashboard, organisations, commercial property, tax reports, owners abroad, utilities, vendors, visitor log", "Planned"),
        ("Phase 3", "Listings marketplace: public listings, search and map, chat, viewings, applications, inspections, reviews", "Planned"),
        ("Later", "Needs outside parties: online payments and payouts, Partner Agents, SMS and WhatsApp, automatic ID and ownership checks, e-invoicing, prepaid electricity, insurers and lenders, registrations, hosting, pilot, app store launch", "Planned"),
    ], (2.4, 11.4, 2.6))

    # =====================================================================
    # 13. Glossary
    # =====================================================================
    h1("13. Glossary")
    table(["Term", "Meaning"], [
        ("Arrears", "Rent that is due and not yet paid."),
        ("Opening balance", "What a tenant already owed when the landlord started using the platform; recorded once, and not counted as income of that year."),
        ("Double-entry ledger", "An accounting record where every amount appears twice, as where it came from and where it went, so totals always balance."),
        ("Reconciliation", "Checking the platform's records against the payment provider's records to confirm they match."),
        ("Service charge", "A tenant's share of shared building costs such as security, cleaning or lifts."),
        ("Partner Agent", "A property agent or broker who works with the platform for commission."),
        ("Placement fee", "A fee charged when a tenant found through the platform signs a lease."),
        ("EBM", "Electronic Billing Machine: Rwanda's electronic invoicing system for VAT-registered businesses."),
        ("Mobile money", "Payments made from a mobile phone wallet."),
    ], (4.2, 12.2))

    # =====================================================================
    # 14. History
    # =====================================================================
    h1("14. Document history")
    table(["Version", "Date", "Change"], [
        ("0.1", "3 December 2026", "First version: full feature catalogue, user journeys, business model and roadmap. No features built yet."),
        ("0.2", "3 December 2026", "Phases aligned with the approved build order: features that depend on outside partners moved to Later; Partner Agents moved to Later."),
        ("0.3", "7 December 2026", "Foundations built: languages and offline use available, audit log in progress. Sign-up by phone or email; locations use map coordinates instead of administrative areas."),
        ("0.4", "8 December 2026", "Design system built: light and dark mode and layouts for phone and computer screens available; Phase 0 complete. Platform console added to Phase 1."),
        ("0.5", "9 December 2026", "Accounts available: sign-in with a code, landlord approval, joining a landlord, roles, encrypted phone numbers and emails, account deletion. National ID checks moved to Later."),
        ("0.6", "11 December 2026", "Properties and units available: buildings, floors, unit types, location by address or map, optional photos. Maps use free OpenStreetMap data during development."),
        ("0.7", "14 December 2026", "Tenants and leases available: tenant records, invitation codes, optional lease documents, key terms read on the phone, tenant acknowledgment, deposit records and lease reminders. ID copies removed from the tenant profile."),
        ("0.8", "16 December 2026", "Double-entry ledger available: every deposit recorded in it, mistakes undone by visible reversals (owners within 7 days, then the platform team), no money event counted twice, balances per tenant, unit, building and owner."),
        ("0.9", "17 December 2026", "Billing available: automatic rent invoices, other charges, late fees, payments recorded by hand (cash, bank, mobile money), receipts as PDF, credit and arrears. Invoices combining several charges moved to commercial property."),
        ("1.0", "17 December 2026", "Tenant view available: what is owed and late, the next charge, unpaid charges and payments with receipts, the lease with its late fee, and the deposit held."),
        ("1.1", "19 December 2026", "Bulk onboarding available: existing tenants imported from a spreadsheet or photos of a printed register, with their units, leases, deposits and opening balances, after a review where uncertain values are highlighted. Reading handwritten notebooks stays in Later."),
        ("1.2", "20 December 2026", "Notifications available: an inbox kept offline, phone notifications that never show names or amounts, rent reminders until paid, lease end and notice reminders on the phone, and building announcements. Everyone involved in a payment or change is told, including when an offline change was not saved, with what was typed to apply again. SMS and WhatsApp stay in Later."),
        ("1.3", "22 December 2026", "Maintenance available: tenants report problems with photos, category and urgency, and landlords, managers and staff report them for any unit or common area, also offline. Repairs are assigned to a team member or an outside worker and followed until the tenant confirms and rates the work, with everyone involved told of each change. Repair costs are recorded as building expenses in the ledger. Preventive schedules and the vendor marketplace stay in Phase 2."),
        ("1.4", "23 December 2026", "Staff and tasks available: owners and managers invite their team by phone number or email, with a role, a job and the buildings staff work in; staff see only those buildings. Tasks are given with a due date and photo proof, also offline, with reminders on the due day and when overdue, and staff find their tasks and repairs together. Finer permissions per job and managers' buildings come with organisations and teams; the visitor log stays in Phase 2."),
        ("1.5", "24 December 2026", "Dashboard and reports available: the landlord's home shows what is due this month and paid, what is late, the units let and what needs attention, and each building's units by status. Expenses of every kind are recorded with receipt photos. Income and expenses per building and period, and owner statements as PDF for a chosen period, are summed from the ledger. Statements in a second currency stay with owners abroad; tax summaries with tax reports."),
        ("1.6", "24 December 2026", "Platform console available: a web app for the platform team only, signed in with a password and a code. It shows the platform's figures and growth, rent recorded, errors and crashes recorded by the platform itself, performance and failures, the app versions in use with a minimum version, landlord approvals, support search with reversals of mistaken money records, the audit log and the team. The verification queue became landlord approvals; automatic identity checks stay in Later."),
    ], (2.0, 3.6, 10.8))
