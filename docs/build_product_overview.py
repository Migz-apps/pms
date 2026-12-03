import sys
from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

OUT = sys.argv[1]
APP = "[App name]"
INK = RGBColor(0x1D, 0x1A, 0x17)
MUTED = RGBColor(0x67, 0x5F, 0x55)
FONT = "Calibri"

doc = Document()

# ---------- page and base styles ----------
sec = doc.sections[0]
sec.page_width, sec.page_height = Cm(21), Cm(29.7)
for side in ("left_margin", "right_margin", "top_margin", "bottom_margin"):
    setattr(sec, side, Cm(2.3))

def set_font(style, size, bold=False, color=INK):
    style.font.name = FONT
    style.font.size = Pt(size)
    style.font.bold = bold
    style.font.color.rgb = color
    rpr = style.element.get_or_add_rPr()
    rfonts = rpr.find(qn("w:rFonts"))
    if rfonts is None:
        rfonts = OxmlElement("w:rFonts")
        rpr.append(rfonts)
    for attr in ("w:ascii", "w:hAnsi", "w:cs", "w:eastAsia"):
        rfonts.set(qn(attr), FONT)

normal = doc.styles["Normal"]
set_font(normal, 11)
normal.paragraph_format.space_after = Pt(6)
normal.paragraph_format.line_spacing = 1.15

for name, size, before, after in (("Heading 1", 18, 18, 8), ("Heading 2", 14, 14, 6), ("Heading 3", 12, 10, 4)):
    st = doc.styles[name]
    set_font(st, size, bold=True)
    st.paragraph_format.space_before = Pt(before)
    st.paragraph_format.space_after = Pt(after)
    st.paragraph_format.keep_with_next = True

for name in ("List Bullet", "List Number"):
    set_font(doc.styles[name], 11)
    doc.styles[name].paragraph_format.space_after = Pt(3)

# ---------- helpers ----------
def h1(text, page_break=True):
    if page_break:
        doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
    return doc.add_heading(text, level=1)

def h2(text):
    return doc.add_heading(text, level=2)

def h3(text):
    return doc.add_heading(text, level=3)

def p(text, bold_lead=None, italic=False, color=None, size=None):
    para = doc.add_paragraph()
    if bold_lead:
        r = para.add_run(bold_lead)
        r.bold = True
    r = para.add_run(text)
    r.italic = italic
    if color:
        r.font.color.rgb = color
    if size:
        r.font.size = Pt(size)
    return para

def bullets(items):
    for it in items:
        para = doc.add_paragraph(style="List Bullet")
        if isinstance(it, tuple):
            r = para.add_run(it[0])
            r.bold = True
            para.add_run(it[1])
        else:
            para.add_run(it)

def numbered(items):
    for i, it in enumerate(items, 1):
        para = doc.add_paragraph()
        para.paragraph_format.left_indent = Cm(0.8)
        para.paragraph_format.first_line_indent = Cm(-0.8)
        para.paragraph_format.space_after = Pt(3)
        r = para.add_run(f"{i}.\t")
        r.bold = True
        para.add_run(it)
        para.paragraph_format.tab_stops.add_tab_stop(Cm(0.8))

def shade(cell, hex_fill):
    tcpr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_fill)
    tcpr.append(shd)

def repeat_header(row):
    trpr = row._tr.get_or_add_trPr()
    el = OxmlElement("w:tblHeader")
    el.set(qn("w:val"), "true")
    trpr.append(el)

def table(headers, rows, widths_cm):
    t = doc.add_table(rows=1, cols=len(headers))
    t.style = "Table Grid"
    t.alignment = WD_TABLE_ALIGNMENT.CENTER
    t.autofit = False
    hdr = t.rows[0]
    repeat_header(hdr)
    for i, h in enumerate(headers):
        c = hdr.cells[i]
        c.width = Cm(widths_cm[i])
        c.text = ""
        r = c.paragraphs[0].add_run(h)
        r.bold = True
        r.font.size = Pt(10)
        shade(c, "E4DFD7")
    for row in rows:
        cells = t.add_row().cells
        for i, val in enumerate(row):
            cells[i].width = Cm(widths_cm[i])
            cells[i].text = ""
            r = cells[i].paragraphs[0].add_run(val)
            r.font.size = Pt(10)
            if headers[i] == "Status":
                r.bold = True
    doc.add_paragraph()
    return t

FEAT_W = (3.6, 7.5, 2.6, 2.7)

def features(rows):
    # rows: (feature, description, users, phase); every feature starts as Planned
    table(["Feature", "What it does", "Used by", "Status"],
          [(f, d, u, f"Planned · {ph}") for f, d, u, ph in rows], FEAT_W)

def add_page_number_footer(section):
    para = section.footer.paragraphs[0]
    para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = para.add_run(f"{APP} · Product Overview · page ")
    r.font.size = Pt(9)
    r.font.color.rgb = MUTED
    run = para.add_run()
    run.font.size = Pt(9)
    run.font.color.rgb = MUTED
    for kind, text in (("begin", None), (None, "PAGE"), ("end", None)):
        if kind:
            fc = OxmlElement("w:fldChar")
            fc.set(qn("w:fldCharType"), kind)
            run._r.append(fc)
        else:
            it = OxmlElement("w:instrText")
            it.set(qn("xml:space"), "preserve")
            it.text = text
            run._r.append(it)

add_page_number_footer(sec)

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
for line in ("Document version 0.2 · 3 December 2026",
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
    ("Built for many countries. ", "Currencies, administrative areas, taxes and payment providers are configurable per country."),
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

# =====================================================================
# 5. Journeys
# =====================================================================
h1("5. How it works: user journeys")
h2("5.1 A landlord joins and starts collecting rent")
numbered([
    "Downloads the app and signs up with a phone number; a one-time SMS code confirms it.",
    "Chooses \"I own or manage property\" and verifies their identity.",
    "Adds a building: location pin, a landmark description, the administrative area, photos, then its floors and units (residential or commercial).",
    "Brings in current tenants: types them in, imports a spreadsheet, or photographs an existing rent notebook or receipts. "
    "The app reads the photo, fills in names, units, rent amounts and last payments, and the landlord corrects anything before saving.",
    "Uploads each tenant's existing lease (PDF or photos). The app reads the key terms (rent, deposit, start date, due day) to set up billing.",
    "Tenants receive an SMS invitation and get access to their own tenant view.",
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
    "The landlord or manager assigns it to a staff member or a vendor; the vendor can send a quote for approval.",
    "Status updates (assigned, in progress, done) reach the tenant, who confirms and rates the job.",
    "The cost is recorded as an expense for the building, ready for statements and tax summaries.",
])
h2("5.4 Staff")
numbered([
    "Invited by the landlord by SMS.",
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

# =====================================================================
# 6. Feature catalogue
# =====================================================================
h1("6. Feature catalogue")
p("Every feature below starts as Planned. Its status changes to In progress and then Available as it is built and checked. "
  "The phase shows when it is scheduled (see section 12).")

h2("6.1 Accounts and access")
features([
    ("Phone sign-up", "Sign up and log in with a phone number and a one-time SMS code. No password to forget.", "Everyone", "Phase 1"),
    ("One account, several roles", "Switch between landlord, tenant, agent or staff views without a second account.", "Everyone", "Phase 1"),
    ("Profile and identity verification", "Name, photo, ID details stored encrypted; verification badge once checked.", "Landlords, agents, vendors", "Phase 1"),
    ("Permissions", "Each role sees only what it needs; staff see only assigned buildings.", "Landlords, staff", "Phase 1"),
    ("Languages", "Kinyarwanda, English and French at launch; per-user choice.", "Everyone", "Phase 1"),
    ("Account deletion", "Users can delete their account and personal data from inside the app.", "Everyone", "Phase 1"),
    ("Organisations and teams", "Companies with several members, roles and building assignments.", "Agencies, commercial landlords, company tenants", "Phase 2"),
])

h2("6.2 Properties and units")
features([
    ("Buildings, floors and units", "Describe any property as building, floors and units; one building can mix flats and shops.", "Landlords", "Phase 1"),
    ("Unit types", "Apartment, house, room, office, shop, market stall, warehouse, parking space. Each type has its own fields.", "Landlords", "Phase 1"),
    ("Location", "Map pin, landmark description and administrative area (configurable per country).", "Landlords", "Phase 1"),
    ("Photos", "Photos compressed automatically to save data.", "Landlords", "Phase 1"),
    ("Building status grid", "Each unit shown as a tile marked paid, partly paid, late or vacant.", "Landlords, managers", "Phase 1"),
])

h2("6.3 Tenants and onboarding")
features([
    ("Invite tenants", "Tenants join their unit with an invitation code or link. Delivery by SMS is added later.", "Landlords, tenants", "Phase 1"),
    ("Spreadsheet import", "Import tenants and balances from a CSV or Excel file.", "Landlords", "Phase 1"),
    ("Photo capture import", "Photograph a rent notebook, receipts or a tenant list. The app reads the text, fills the fields and highlights uncertain ones; nothing is saved until the landlord confirms or corrects it.", "Landlords", "Phase 1"),
    ("Tenant profile and documents", "Contact details, ID copy, lease, payment history and notes in one place.", "Landlords, tenants", "Phase 1"),
])

h2("6.4 Leases")
features([
    ("Lease upload", "Landlords upload their own lease as a PDF or photos. The platform provides no lease templates.", "Landlords", "Phase 1"),
    ("Key term reading", "Rent, deposit, start and end dates and due day are read from the document and confirmed by the landlord.", "Landlords", "Phase 1"),
    ("Tenant acknowledgment", "The tenant confirms the lease in the app; the date and time are recorded.", "Tenants", "Phase 1"),
    ("Renewal and notice reminders", "Reminders before a lease ends or a notice period starts.", "Landlords, tenants", "Phase 1"),
    ("Deposit tracking", "Deposit received, held and refunded, with any deductions explained.", "Landlords, tenants", "Phase 1"),
])

h2("6.5 Billing and the ledger")
features([
    ("Automatic invoices", "Generated per lease: monthly, quarterly or several months upfront.", "Landlords, tenants", "Phase 1"),
    ("Charge types", "Rent, service charges, utilities, penalties and other charges on the same invoice.", "Landlords", "Phase 1"),
    ("Partial payments and credit", "Part payments reduce the balance; overpayments become credit for the next invoice.", "Tenants, landlords", "Phase 1"),
    ("Late fee rules", "Optional penalties the landlord defines.", "Landlords", "Phase 1"),
    ("Record cash or bank payments", "Payments made outside the app are recorded so the history stays complete.", "Landlords", "Phase 1"),
    ("Arrears tracking", "Who owes what and for how long, per unit, building and owner.", "Landlords", "Phase 1"),
    ("Double-entry ledger", "Every amount is recorded twice (where it came from, where it went), so every balance can be proven.", "Platform", "Phase 1"),
])

h2("6.6 Payments")
features([
    ("Instant receipts", "Receipt in the app after every payment, downloadable as PDF.", "Tenants, landlords", "Phase 1"),
    ("Mobile money payments", "Pay rent from the app with a mobile money prompt on the phone.", "Tenants", "Later"),
    ("Card and bank transfer", "Alternatives for tenants and owners who prefer them.", "Tenants", "Later"),
    ("Direct payout to landlords", "Payments go through a licensed payment provider straight to the landlord's account; the platform does not hold rent money.", "Landlords", "Later"),
    ("Daily reconciliation", "Every payment is matched against the provider's records each day; mismatches are flagged.", "Platform", "Later"),
])

h2("6.7 Notifications and communication")
features([
    ("Rent reminders", "Before the due date, on the day and when late, following the landlord's rules.", "Tenants", "Phase 1"),
    ("In-app inbox", "Every notification kept in the app, readable offline.", "Everyone", "Phase 1"),
    ("Push notifications", "Notifications on the phone even when the app is closed.", "Everyone", "Phase 1"),
    ("Building announcements", "Messages to all tenants of a building (water cut, cleaning day, meeting).", "Landlords, managers", "Phase 1"),
    ("In-app chat", "Conversations tied to a lease or a listing, with photos and voice notes.", "Landlords, tenants, seekers", "Phase 3"),
    ("SMS messages", "SMS when the phone is offline or the person has no app installed.", "Everyone", "Later"),
    ("WhatsApp messages", "Receipts and reminders by WhatsApp where users prefer it.", "Everyone", "Later"),
])

h2("6.8 Maintenance")
features([
    ("Repair requests", "Tenant reports a problem with photos, category and urgency.", "Tenants", "Phase 1"),
    ("Assignment and status", "Assign to staff or a vendor; track assigned, in progress, done, confirmed.", "Landlords, staff", "Phase 1"),
    ("Costs to expenses", "Repair costs are recorded against the building automatically.", "Landlords", "Phase 1"),
    ("Preventive schedules", "Recurring jobs such as tank cleaning, pest control or generator servicing.", "Landlords, staff", "Phase 2"),
    ("Vendor marketplace", "Verified tradespeople receive jobs, send quotes and are rated. Paying vendors in the app comes with the payment providers.", "Vendors, landlords", "Phase 2"),
])

h2("6.9 Staff and operations")
features([
    ("Staff accounts", "Caretakers, security, accountants and managers with their own permissions.", "Landlords, staff", "Phase 1"),
    ("Task lists", "Assigned tasks with due dates and photo proof.", "Staff", "Phase 1"),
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
    ("Landlord dashboard", "Collected this month, expected, arrears, occupancy and items needing attention.", "Landlords", "Phase 1"),
    ("Owner statements", "Monthly statement per owner and building, as PDF.", "Landlords, owners abroad", "Phase 1"),
    ("Income and expenses", "Income against costs per building and period.", "Landlords", "Phase 1"),
    ("Exports", "Export data to spreadsheet.", "Landlords, organisations", "Phase 2"),
])

h2("6.12 Accounting and tax")
features([
    ("Expense tracking", "Record repairs, staff, cleaning and other costs with receipts.", "Landlords", "Phase 1"),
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
    ("Identity verification", "National ID or passport reviewed by the platform team for landlords and vendors. Automatic national ID checks come later.", "Platform", "Phase 1"),
    ("Property ownership verification", "Check the land title or parcel number before a property is marked verified.", "Platform", "Later"),
    ("Fraud reporting", "Report a listing or user; reviewed by the platform team.", "Everyone", "Phase 3"),
    ("Safety prompts", "Warnings such as \"never pay before viewing\" in the right places.", "Seekers", "Phase 3"),
])

h2("6.19 Back-office")
features([
    ("Verification queue", "Review identity and property checks.", "Platform admins", "Phase 1"),
    ("Payment records", "See recorded payments; reconciliation results are added once online payments are connected.", "Platform admins", "Phase 1"),
    ("Support tools", "Find users, buildings and payments to help with support requests.", "Platform admins", "Phase 1"),
    ("Audit log", "A record of sensitive actions (who changed what, when).", "Platform admins", "Phase 1"),
])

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
    ("Administrative areas: ", "each country's own hierarchy (for example Province, District, Sector, Cell, Village in Rwanda)."),
    ("Languages: ", "translations added per country."),
    ("Taxes: ", "tax rules and electronic invoicing connected per country."),
    ("Payment providers: ", "mobile money, card and bank providers connected per country through the same connector design."),
    ("Phone numbers and SMS: ", "international number format; SMS provider per country."),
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
    ("Phase 0", "Foundations: a thin end-to-end version of the app, groundwork that is costly to add later (organisations, money model, offline support, country settings, languages), design system", "Planned"),
    ("Phase 1", "Property management: accounts, properties, tenants and leases, ledger, billing with recorded payments, tenant view, bulk import, notifications, maintenance, staff, dashboards, back-office, hardening", "Planned"),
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
], (2.0, 3.6, 10.8))

import os
os.makedirs(os.path.dirname(OUT), exist_ok=True)
doc.save(OUT)
print("saved", OUT)
