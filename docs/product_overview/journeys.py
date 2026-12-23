"""Section 5: user journeys."""

from product_overview.layout import h1, h2, numbered


def add():
    # =====================================================================
    # 5. Journeys
    # =====================================================================
    h1("5. How it works: user journeys")
    h2("5.1 A landlord joins and starts collecting rent")
    numbered([
        "Downloads the app, chooses a language and signs up with a phone number (or an email address); a one-time code confirms it.",
        "Chooses \"I own or manage property\" and verifies their identity.",
        "Adds a building: its location pinned on the map, a landmark description, photos, then its floors and units (residential or commercial).",
        "Brings in current tenants: types them in, imports a spreadsheet, or photographs an existing rent notebook or receipts. "
        "The app reads the photo, fills in names, units, rent amounts and last payments, and the landlord corrects anything before saving.",
        "Enters each lease's key terms, and can upload the existing lease (PDF or photos): the phone reads the rent, deposit, dates and due day for the landlord to confirm.",
        "Tenants receive an invitation code (by SMS once SMS is connected), join in the app and confirm their lease.",
        "From then on, invoices, reminders, receipts and statements run automatically.",
    ])
    h2("5.2 A tenant's monthly cycle")
    numbered([
        "Receives the invoice a few days before the due date (push notification, with SMS as fallback).",
        "Pays by mobile money, card or bank transfer from the app once payment providers are connected; partial payments are allowed if the landlord permits them.",
        "Gets a receipt instantly; the landlord's dashboard updates the unit's status.",
        "If the payment is late, reminders follow automatically according to the landlord's rules.",
        "Rent paid in cash can still be recorded by the landlord, so the history stays complete.",
    ])
    h2("5.3 A maintenance request")
    numbered([
        "The tenant reports a problem with photos, a category and urgency.",
        "The landlord or manager assigns it to a team member or an outside worker; quotes from vendors come with the vendor marketplace.",
        "Status updates (assigned, in progress, done) reach the tenant, who confirms and rates the job.",
        "The cost is recorded as an expense for the building, ready for statements and tax summaries.",
    ])
    h2("5.4 Staff")
    numbered([
        "Invited by the landlord by phone number or email (by SMS once a provider exists), and joins after signing in.",
        "Sees only the buildings and tasks assigned to them.",
        "Updates tasks with photos and logs visitors where the building uses it.",
    ])
    h2("5.5 A Partner Agent")
    numbered([
        "Signs up and is verified, then receives a personal referral code.",
        "Brings landlords onto the platform; each landlord they bring in is linked to them.",
        "Earns a reward when those landlords' tenants pay rent through the app, plus a share of the platform's fee for a set period.",
        "Sees earnings in the app and is paid by mobile money.",
        "In the marketplace phase, lists properties on owners' behalf (the owner confirms) and earns a commission when a lease is signed.",
    ])
    h2("5.6 From seeker to tenant (marketplace phase)")
    numbered([
        "Opens the app without an account and browses listings by area, price, type and features, on a list or a map.",
        "Creates an account only when acting: contacting the owner, booking a viewing, saving a listing or applying.",
        "Chats with the owner and books a viewing slot; gets a reminder before it.",
        "Applies; the landlord accepts.",
        "Acknowledges the landlord's uploaded lease in the app and pays the deposit and first rent.",
        "Completes a move-in checklist with photos signed by both sides, and moves to the monthly tenant cycle.",
        "At the end of the lease: renewal, or notice, move-out inspection, deposit refund, and reviews in both directions.",
    ])
    h2("5.7 An organisation (agency or commercial landlord)")
    numbered([
        "Registers as an organisation and verifies the company.",
        "Invites team members with roles and assigns them buildings.",
        "Sets up buildings, floors and units, including service charges, VAT and commercial lease terms.",
        "Manages company tenants and runs reports across all buildings from the web app.",
    ])
