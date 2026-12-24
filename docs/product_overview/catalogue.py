"""Section 6: the feature catalogue."""

from product_overview.layout import features, h1, h2, p


def add():
    # =====================================================================
    # 6. Feature catalogue
    # =====================================================================
    h1("6. Feature catalogue")
    p("Every feature below starts as Planned. Its status changes to In progress and then Available as it is built and checked. "
      "The phase shows when it is scheduled (see section 12).")

    h2("6.1 Accounts and access")
    features([
        ("Phone or email sign-up", "Sign up and log in with a phone number (the default) or an email address and a one-time code. No password to forget.", "Everyone", "Available"),
        ("Landlord approval", "Landlords ask for access in the app and the platform team checks each one before their portal opens. The team can also register a landlord directly.", "Landlords, platform", "Available"),
        ("Joining a landlord", "Tenants find their landlord by phone number or email and ask to join; the landlord accepts or declines.", "Tenants, landlords", "Available"),
        ("One account, several roles", "Switch between landlord, tenant and staff views without a second account.", "Everyone", "Available"),
        ("Profile", "Name, phone number and email, and the devices signed in. Phone numbers and emails are stored encrypted.", "Everyone", "Available"),
        ("Permissions", "Each role sees only what it needs; staff see only the buildings assigned to them, and their phones drop what they may no longer see.", "Landlords, staff", "Available"),
        ("Languages", "Kinyarwanda, English and French; chosen on first launch and changeable at any time.", "Everyone", "Available"),
        ("Works offline", "Data is kept on the phone and stays usable without a connection; changes made offline are sent automatically when the connection returns.", "Everyone", "Available"),
        ("Light and dark mode", "Follows the phone's setting, or chosen in Settings.", "Everyone", "Available"),
        ("Phone and computer screens", "The same design adapts to phones, tablets and computer screens, with navigation suited to each.", "Everyone", "Available"),
        ("Account deletion", "Users delete their account from inside the app. Personal details are erased after 30 days; signing in again before then cancels it.", "Everyone", "Available"),
        ("Organisations and teams", "Companies with several members, roles and building assignments.", "Agencies, commercial landlords, company tenants", "Phase 2"),
    ])

    h2("6.2 Properties and units")
    features([
        ("Buildings, floors and units", "Describe any property as building, floors and units; one building can mix flats and shops. Works offline; archive or delete what is no longer let.", "Landlords", "Available"),
        ("Unit types", "Apartment, house, room, office, shop, market stall, warehouse, parking space. Each type has its own fields.", "Landlords", "Available"),
        ("Location", "A street address or well-known building name, a pin on the map (from the phone's position, a search, or coordinates pasted from Google Maps), and a landmark description. Opens in Google Maps.", "Landlords", "Available"),
        ("Photos", "Optional photos, compressed automatically to save data, with the phone's location data removed.", "Landlords", "Available"),
        ("Building status grid", "Each unit shown as a tile marked paid, partly paid, late or vacant; staff see which units are let.", "Landlords, managers", "Available"),
    ])

    h2("6.3 Tenants and onboarding")
    features([
        ("Invite tenants", "Tenants join their landlord with an invitation code typed in the app. A link follows with the website, and delivery by SMS later.", "Landlords, tenants", "Available"),
        ("Spreadsheet import", "Import existing tenants from a CSV or Excel file, with their buildings, units, leases, deposits and what they still owe. Columns are recognised in English, French and Kinyarwanda; every row is checked before anything is saved, and the whole file is saved at once or not at all (up to 100 rows at a time).", "Landlords", "Available"),
        ("Photo capture import", "Photograph a printed tenant register. The phone reads the text itself (nothing is sent elsewhere), puts it back into rows and columns, and highlights the values it is unsure of; nothing is saved until the landlord confirms or corrects them. Handwriting reads poorly on the phone: a cloud reader for handwritten notebooks is planned once a provider is chosen.", "Landlords", "Available"),
        ("Tenant profile and documents", "Contact details, leases and notes in one place, kept offline; payment history follows with billing.", "Landlords", "Available"),
    ])

    h2("6.4 Leases")
    features([
        ("Lease upload", "Landlords who wish to can upload their own lease as a PDF or photos. The platform provides no lease templates.", "Landlords", "Available"),
        ("Key term reading", "Rent, deposit, start and end dates, due day and notice are read from the document on the phone, without a connection, and each one is confirmed by the landlord.", "Landlords", "Available"),
        ("Tenant acknowledgment", "The tenant confirms the lease in the app; the date and time are recorded. Changing a term asks for a new confirmation.", "Tenants", "Available"),
        ("Renewal and notice reminders", "Reminders in the app and on the phone before a lease ends and before the last day to give notice, earlier for longer rent periods.", "Landlords", "Available"),
        ("Deposit tracking", "Deposit received, held and refunded, with any deductions explained. Records are never changed: a mistake is undone by a reversal that stays visible, made only by the owner within 7 days, or by the platform team after that.", "Landlords", "Available"),
    ])

    h2("6.5 Billing and the ledger")
    features([
        ("Automatic invoices", "Generated per lease ahead of each due date: monthly, quarterly, every six months or yearly. A lease starting or ending between due dates is charged by day, and days already invoiced after an early end are given back.", "Landlords, tenants", "Available"),
        ("Charge types", "Rent, service charges, utilities, late fees, other charges and what was owed before joining, each listed with the tenant's balance. Several charges on one invoice come with commercial property.", "Landlords", "Available"),
        ("Partial payments and credit", "Part payments reduce the balance, oldest charge first; overpayments become credit for the next charge.", "Tenants, landlords", "Available"),
        ("Late fee rules", "Optional penalties the landlord sets per lease, as their lease says: a fixed amount or a percentage of what is unpaid, after a number of grace days.", "Landlords", "Available"),
        ("Record cash, bank and mobile money payments", "Payments made outside the app are recorded, also without a connection, so the history stays complete. A mistake is undone by a visible reversal.", "Landlords", "Available"),
        ("Arrears tracking", "Who owes what and for how long, with a rent status (paid, partly paid, late) on each unit.", "Landlords", "Available"),
        ("Tenant view", "Tenants see what they owe and what is late, the next charge, their unpaid charges (oldest first) and their payments with receipts, their lease with its late fee, and the deposit the landlord holds.", "Tenants", "Available"),
        ("Double-entry ledger", "Every amount is recorded twice (where it came from, where it went), so every balance can be proven. Records are never changed: a mistake is undone by a visible reversal, and the same payment can never be counted twice. Balances per tenant, unit, building and owner.", "Platform", "Available"),
    ])

    h2("6.6 Payments")
    features([
        ("Instant receipts", "A numbered receipt for every payment, as a PDF in the reader's language that the landlord and the tenant can share (for example on WhatsApp). Tenants see theirs in the app.", "Tenants, landlords", "Available"),
        ("Mobile money payments", "Pay rent from the app with a mobile money prompt on the phone.", "Tenants", "Later"),
        ("Card and bank transfer", "Alternatives for tenants and owners who prefer them.", "Tenants", "Later"),
        ("Direct payout to landlords", "Payments go through a licensed payment provider straight to the landlord's account; the platform does not hold rent money.", "Landlords", "Later"),
        ("Daily reconciliation", "Every payment is matched against the provider's records each day; mismatches are flagged.", "Platform", "Later"),
    ])

    h2("6.7 Notifications and communication")
    features([
        ("Rent reminders", "A notice when each charge is issued, a reminder on the due date, then every 3 days while it is late for 30 days and weekly after; never once paid. Owners and managers hear when a tenant becomes late.", "Tenants", "Available"),
        ("In-app inbox", "Every notification kept in the app, readable offline.", "Everyone", "Available"),
        ("Push notifications", "Notifications on the phone even when the app is closed. They say only what kind of news it is, never names or amounts.", "Everyone", "Available"),
        ("Building announcements", "Messages to all tenants of a building (water cut, cleaning day, meeting).", "Landlords, managers", "Available"),
        ("In-app chat", "Conversations tied to a lease or a listing, with photos and voice notes.", "Landlords, tenants, seekers", "Phase 3"),
        ("SMS messages", "SMS when the phone is offline or the person has no app installed.", "Everyone", "Later"),
        ("WhatsApp messages", "Receipts and reminders by WhatsApp where users prefer it.", "Everyone", "Later"),
    ])

    h2("6.8 Maintenance")
    features([
        ("Repair requests", "Tenants report a problem in their home with photos, a category, its urgency and when someone may come in. Landlords, managers and staff report problems in any unit or common area, also without a connection.", "Tenants, landlords, staff", "Available"),
        ("Assignment and status", "Assign to a team member or an outside worker (name and phone; the tenant sees the name only); track reported, assigned, in progress, done and confirmed, with notes and photos of the work. Everyone involved is told of each change in the app and on the phone.", "Landlords, staff", "Available"),
        ("Confirmation and rating", "The tenant confirms the work is done, or says it is not fixed and the work starts again, and can rate it from 1 to 5 stars with a comment.", "Tenants", "Available"),
        ("Costs to expenses", "Repair costs are recorded against the building as expenses in the ledger, also without a connection. A mistake is undone by a visible reversal, made only by the owner within 7 days, or by the platform team after that.", "Landlords", "Available"),
        ("Preventive schedules", "Recurring jobs such as tank cleaning, pest control or generator servicing.", "Landlords, staff", "Phase 2"),
        ("Vendor marketplace", "Verified tradespeople receive jobs, send quotes and are rated. Paying vendors in the app comes with the payment providers.", "Vendors, landlords", "Phase 2"),
    ])

    h2("6.9 Staff and operations")
    features([
        ("Staff accounts", "Caretakers, security, cleaners, accountants and managers, invited by phone number or email and joining after signing in with it. Staff work in the buildings assigned to them; finer permissions per job come with organisations and teams.", "Landlords, staff", "Available"),
        ("Task lists", "Tasks given to a team member with a due date and photo proof, also without a connection; reminders on the due day and when overdue. Staff find their tasks and repairs together in My work.", "Staff, landlords", "Available"),
        ("Visitor log", "Record visitors at the gate; useful for compounds and commercial buildings.", "Staff", "Phase 2"),
    ])

    h2("6.10 Partner Agents")
    features([
        ("Referral codes", "Each agent has a code; landlords they bring in are linked to them.", "Agents", "Later"),
        ("Commission tracking", "Rewards and fee shares calculated automatically from rent paid online through the app.", "Agents", "Later"),
        ("Earnings and payouts", "Earnings screen and payouts by mobile money.", "Agents", "Later"),
        ("Agent listings", "List properties on an owner's behalf (owner confirms); commission on signed leases.", "Agents, landlords", "Later"),
    ])

    h2("6.11 Dashboards and reports")
    features([
        ("Landlord dashboard", "Due this month and how much of it is paid, money received, arrears, units let and items needing attention, also without a connection.", "Landlords", "Available"),
        ("Owner statements", "Statement per building or for all buildings, for this month, last month, the last 3 months, this year or chosen dates, as PDF: each tenant's balance, the income, the money paid out and the net.", "Landlords, owners abroad", "Available"),
        ("Income and expenses", "Income against costs per building and period, proven from the ledger.", "Landlords", "Available"),
        ("Exports", "Export data to spreadsheet.", "Landlords, organisations", "Phase 2"),
    ])

    h2("6.12 Accounting and tax")
    features([
        ("Expense tracking", "Record repairs, staff wages, cleaning, security, utilities, insurance, taxes and other costs for a building, a unit or every building, with photos of the receipts, also without a connection.", "Landlords", "Available"),
        ("Annual rental income summary", "A yearly summary to help landlords file their rental income tax.", "Landlords", "Phase 2"),
        ("VAT on commercial charges", "VAT added where it applies, for VAT-registered landlords.", "Commercial landlords", "Phase 2"),
        ("Electronic invoicing", "Connection to national electronic invoicing systems where required (for example EBM in Rwanda).", "Commercial landlords", "Later"),
    ])

    h2("6.13 Commercial property")
    features([
        ("Price per square metre", "Rent and service charges by area as well as per unit.", "Commercial landlords", "Phase 2"),
        ("Service charges", "Shared costs (security, cleaning, common areas) split across tenants.", "Commercial landlords", "Phase 2"),
        ("Commercial lease terms", "Multi-year terms, yearly increases, rent-free fit-out periods, guarantees.", "Commercial landlords", "Phase 2"),
        ("Company tenants", "A company account with several users and proper invoices.", "Company tenants", "Phase 2"),
    ])

    h2("6.14 Owners abroad and banking")
    features([
        ("Foreign-currency statements", "Statements shown in a second currency alongside the local one (exchange rates entered by hand until a live rate feed is connected).", "Owners abroad", "Phase 2"),
        ("International card payments", "Owners and tenants abroad can pay or top up by card.", "Owners abroad", "Later"),
        ("Bank payouts", "Rent paid out to local bank accounts as well as mobile money.", "Landlords", "Later"),
        ("Direct bank connections", "Connections to banks that offer them, for payments and statements.", "Landlords, organisations", "Later"),
    ])

    h2("6.15 Utilities")
    features([
        ("Meter readings", "Record readings per unit with photos.", "Staff, landlords", "Phase 2"),
        ("Bill splitting", "Split shared water or electricity bills across units.", "Landlords", "Phase 2"),
        ("Prepaid electricity tokens", "Buy prepaid electricity from the app.", "Tenants", "Later"),
    ])

    h2("6.16 Web app")
    features([
        ("Landlord and agency dashboard", "Full management from a computer: many buildings, bulk actions, reports.", "Landlords, organisations", "Phase 2"),
        ("Subscriptions", "Paid plans for larger landlords and agencies, purchased on the web.", "Organisations", "Later"),
    ])

    h2("6.17 Listings marketplace")
    features([
        ("One-tap listing", "Turn a vacant unit into a public listing using data already on the platform.", "Landlords, agents", "Phase 3"),
        ("Search and map", "Search by area, price, type and features; list and map views.", "Visitors, seekers", "Phase 3"),
        ("Saved searches and alerts", "Get notified when a matching listing appears.", "Seekers", "Phase 3"),
        ("Public web pages", "Each listing has a web page that search engines can find and people can share.", "Visitors", "Phase 3"),
        ("Viewings", "Book a viewing slot with reminders.", "Seekers, landlords", "Phase 3"),
        ("Applications", "Apply with documents; landlord accepts or declines.", "Seekers, landlords", "Phase 3"),
        ("Reviews", "Tenants and landlords review each other after a lease.", "Tenants, landlords", "Phase 3"),
        ("Move-in and move-out inspections", "Room-by-room checklist with photos, agreed by both sides.", "Landlords, tenants", "Phase 3"),
        ("Featured listings", "Paid placement at the top of results.", "Landlords, agents", "Later"),
    ])

    h2("6.18 Trust and safety")
    features([
        ("Identity verification", "National ID checks (NIDA), with ID numbers stored encrypted. Until then, landlords are checked by the platform team before approval.", "Platform", "Later"),
        ("Property ownership verification", "Check the land title or parcel number before a property is marked verified.", "Platform", "Later"),
        ("Fraud reporting", "Report a listing or user; reviewed by the platform team.", "Everyone", "Phase 3"),
        ("Safety prompts", "Warnings such as \"never pay before viewing\" in the right places.", "Seekers", "Phase 3"),
    ])

    h2("6.19 Platform console")
    p("A separate web app for the platform team, with everything needed to run and maintain the platform.")
    features([
        ("Platform team and sign-in", "Platform team accounts only, owners and support, kept apart from landlords and tenants. They sign in with a password and a code sent to their phone or email; the founding owner manages the team, and every action is in the audit log.", "Platform admins", "Available"),
        ("Platform overview", "Sign-ups, organisations, buildings, units and active users, and how they grew month by month.", "Platform admins", "Available"),
        ("Earnings", "Rent recorded through the platform, month by month; platform fees and subscriptions start with online payments.", "Platform admins", "Available"),
        ("Errors and crashes", "Problems on the server and in the apps, recorded by the platform itself so the data stays in Rwanda, without phone numbers or emails, grouped and followed until resolved.", "Platform admins", "Available"),
        ("Performance and failures", "Response times per part of the system, slow requests, database size, failed or late scheduled jobs, undelivered notifications, refused offline changes, backups and server health.", "Platform admins", "Available"),
        ("App versions", "Which app versions are in use, counted weekly, and a minimum version that asks older apps to update while keeping what was changed offline.", "Platform admins", "Available"),
        ("Landlord approvals", "Review landlords' requests for access, approve or reject them with a reason, or register a landlord directly. Automatic identity and property checks come with the outside services that provide them.", "Platform admins", "Available"),
        ("Payment records", "Find recorded payments and charges, and undo a mistaken one after the landlord's 7 days, with the reason; reconciliation results are added once online payments are connected.", "Platform admins", "Available"),
        ("Support tools", "Find people, buildings and payments to help with support requests; phone numbers and emails stay hidden until shown, and showing one is recorded.", "Platform admins", "Available"),
        ("Audit log", "A permanent record of sensitive actions, including every money movement (who changed what, when), with a viewer for the platform team.", "Platform admins", "Available"),
    ])
