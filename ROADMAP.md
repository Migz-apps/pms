# Roadmap

Implementation roadmap for [App name]: property management first, then the web app, then the listings marketplace.

- ❌ Not done
- ✅ Implemented and checked

A step is marked ✅ only when all of its items are ✅.

**Working rules**
- Before a feature starts: briefing, research on the best way to build it, and an agreed approach.
- When a feature is finished and checked: it is announced as done, marked ✅ here with its finish date, and its status is updated in [docs/Product-Overview.docx](docs/Product-Overview.docx).
- Anything that needs an outside party is in [Later](#later-needs-other-parties) and is built behind replaceable connectors until then.
- One place for all UI pieces: every shared UI piece lives in `app/lib/ui/core/`: colours, text styles and spacing (`themes/`), components (`ui/`), page templates (`templates/`) and portal shells (`shell/`). This applies to this step and every later one. The phone app, the web app and the platform console all use them from there. Screens in `app/lib/ui/<feature>/` only combine these pieces and never define their own colours, text styles or spacing. A new component goes into `app/lib/ui/core/` and into the catalogue, even if only one screen uses it at first.

- Navigation: every page of a portal is in its sidebar, with Settings last and only there; the bottom bar (phones) and side rail (tablets) show the main pages: 3, and a 4th only for a section that is urgent for that portal. A new page is added to its portal in `app/lib/ui/core/shell/portal.dart`, in the sidebar unless it replaces a main page.

**Deadline rules**
- Every step has a deadline (end of the working day, Kigali time).
- When a step finishes before its deadline, every later deadline moves earlier by the same number of working days.
- When a step finishes after its deadline, every later deadline moves later by the same number of working days, and the cause is noted under the step.
- Holiday breaks stay fixed: deadlines move around them, never into them.

**Schedule assumptions**
- Start: Monday 7 December 2026. Full-time work, Monday to Friday.
- Each duration includes a buffer of about 15% for public holidays and surprises.
- Holiday breaks: 21 December 2026 to 1 January 2027, and 20 December 2027 to 31 December 2027.

Last updated: 24 December 2026 (step 15 finished 15 working days early, moving all later deadlines 15 working days earlier)

---

## Schedule

| Step | Duration | Deadline | Finished |
|---|---|---|---|
| ✅ 1. Walking skeleton | 1 week | Fri 11 Dec 2026 | Sat 5 Dec 2026 |
| ✅ 2. Groundwork that is costly to add later | 3 weeks | Fri 8 Jan 2027 | Mon 7 Dec 2026 |
| ✅ 3. Design system | 2 weeks | Mon 4 Jan 2027 | Mon 7 Dec 2026 |
| ✅ 4. Accounts and access | 2 weeks | Mon 4 Jan 2027 | Wed 9 Dec 2026 |
| ✅ 5. Properties and units | 2 weeks | Wed 6 Jan 2027 | Fri 11 Dec 2026 |
| ✅ 6. Tenants and leases | 3 weeks | Fri 15 Jan 2027 | Mon 14 Dec 2026 |
| ✅ 7. Ledger | 2 weeks | Mon 11 Jan 2027 | Wed 16 Dec 2026 |
| ✅ 8. Billing | 3 weeks | Wed 20 Jan 2027 | Thu 17 Dec 2026 |
| ✅ 9. Tenant view | 1 week | Thu 7 Jan 2027 | Thu 17 Dec 2026 |
| ✅ 10. Bulk onboarding | 2 weeks | Thu 14 Jan 2027 | Sat 19 Dec 2026 |
| ✅ 11. Notifications | 2 weeks | Fri 15 Jan 2027 | Sun 20 Dec 2026 |
| ✅ 12. Maintenance | 2 weeks | Fri 15 Jan 2027 | Tue 22 Dec 2026 |
| ✅ 13. Staff and tasks | 1 week | Fri 8 Jan 2027 | Wed 23 Dec 2026 |
| ✅ 14. Dashboard and reports | 2 weeks | Fri 15 Jan 2027 | Thu 24 Dec 2026 |
| ✅ 15. Platform console | 3 weeks | Fri 22 Jan 2027 | Thu 24 Dec 2026 |
| ❌ 16. Hardening | 2 weeks | Fri 15 Jan 2027 | |
| ❌ 17. Web dashboard | 3 weeks | Fri 5 Feb 2027 | |
| ❌ 18. Organisations and teams | 1 week | Fri 12 Feb 2027 | |
| ❌ 19. Commercial property | 3 weeks | Fri 5 Mar 2027 | |
| ❌ 20. Tax reports | 1 week | Fri 12 Mar 2027 | |
| ❌ 21. Owners abroad | 1 week | Fri 19 Mar 2027 | |
| ❌ 22. Utilities | 1 week | Fri 26 Mar 2027 | |
| ❌ 23. Vendors | 2 weeks | Fri 9 Apr 2027 | |
| ❌ 24. Visitor log | 1 week | Fri 16 Apr 2027 | |
| ❌ 25. Listings | 2 weeks | Fri 30 Apr 2027 | |
| ❌ 26. Browsing and search | 3 weeks | Fri 21 May 2027 | |
| ❌ 27. Contact and applications | 3 weeks | Fri 11 Jun 2027 | |
| ❌ 28. Trust and reviews | 2 weeks | Fri 25 Jun 2027 | |

Milestones: Phase 0 by Mon 4 Jan 2027 · Phase 1 by Fri 15 Jan 2027 · Phase 2 by Fri 16 Apr 2027 · Phase 3 by Fri 25 Jun 2027.

---

## Phase 0: Foundations

### ✅ 1. Walking skeleton
Deadline: Fri 11 Dec 2026 · Finished: Sat 5 Dec 2026 (5 working days early)
- ✅ Project structure for the Flutter app, Django backend and docs
- ✅ Django API with PostgreSQL and PostGIS running locally
- ✅ Flutter app with one screen reading data from the API end-to-end
- ✅ Automated tests running for backend and app
- ✅ Local checks (lint, format, tests) and scripts to run everything

### ✅ 2. Groundwork that is costly to add later
Deadline: Fri 8 Jan 2027 · Finished: Mon 7 Dec 2026 (14 working days early)
- ✅ Organisations and memberships (users signing in by phone or email, organisations, membership with role)
- ✅ Data scoped to the organisation in every query
- ✅ Country settings: currency, phone number rules, languages, time zone, date format
- ✅ Money stored exactly with up to 2 decimal places, always with its currency
- ✅ Audit log of sensitive actions
- ✅ API conventions: errors, pagination, idempotency keys
- ✅ Offline-first data layer in the app (local database, sync, conflict rules: the server wins for money)
- ✅ Change events recorded on sync for everyone involved in a change or transaction (delivered in step 11)
- ✅ Translations set up: English, French, Kinyarwanda

### ✅ 3. Design system
Deadline: Mon 4 Jan 2027 · Finished: Mon 7 Dec 2026 (10 working days early)

One shared UI layer for the phone and web apps: every portal is built from the same tokens, components and page templates, so a UI change is made in one place instead of on every screen.
- ✅ Colour tokens: Indigo & Amber, light and dark mode
- ✅ Typography: Plus Jakarta Sans, bundled in the app
- ✅ Core components: buttons, inputs, cards, badges, lists, dialogs, empty states
- ✅ Rent status styles: paid, partial, late, vacant
- ✅ Page templates (list, detail, form, dashboard, settings) that adapt to phone and web screen sizes
- ✅ Portal shells with their navigation for every portal (landlord and manager, tenant, staff, platform console); later portals reuse the same templates
- ✅ Platform console web app started: its own entry point and shell, built from the same design system
- ✅ Catalogue screen (development builds only) showing every component and template in light and dark mode, in all three languages, at phone and web widths
- ✅ Screenshot tests for the templates, so an unintended UI change fails the checks

---

## Phase 1: Property management

### ✅ 4. Accounts and access
Deadline: Mon 4 Jan 2027 · Finished: Wed 9 Dec 2026 (8 working days early)
- ✅ Sign-up and login with a one-time code: phone by default, or email (codes in the server log during development)
- ✅ Landlord access requested in the app and approved by the platform team; the team can also register a landlord directly
- ✅ Tenants ask their landlord to accept them, and the landlord accepts or declines
- ✅ Roles and role switching
- ✅ Phone numbers and emails stored encrypted
- ✅ Permissions per role
- ✅ Account deletion from inside the app (erased after 30 days; signing in again before then cancels it)

### ✅ 5. Properties and units
Deadline: Wed 6 Jan 2027 · Finished: Fri 11 Dec 2026 (8 working days early)
- ✅ Buildings, floors and units, kept offline; archived or deleted when no longer let
- ✅ Unit types (residential and commercial) with their own fields
- ✅ Location: street address or well-known building name, map pin with coordinates (free OpenStreetMap maps, address search), landmark description, link to Google Maps
- ✅ Photos (optional), compressed automatically, without the phone's location data

### ✅ 6. Tenants and leases
Deadline: Fri 15 Jan 2027 · Finished: Mon 14 Dec 2026 (14 working days early)
- ✅ Tenant records and profiles
- ✅ Invite tenants by code (by link once the website exists)
- ✅ Lease upload (PDF or photos)
- ✅ Key terms entered with help from on-device text recognition
- ✅ Tenant acknowledgment of the lease
- ✅ Deposit records
- ✅ Renewal and notice reminders

### ✅ 7. Ledger
Deadline: Mon 11 Jan 2027 · Finished: Wed 16 Dec 2026 (8 working days early)
- ✅ Double-entry entries enforced by the database
- ✅ Append-only: corrections by reversing entries
- ✅ Duplicate protection on every money event
- ✅ Every money event (payment, reversal, payout) written to the audit log
- ✅ Balances per tenant, unit, building and owner

### ✅ 8. Billing
Deadline: Wed 20 Jan 2027 · Finished: Thu 17 Dec 2026 (14 working days early)
- ✅ Automatic invoices from leases (monthly, quarterly, several months upfront)
- ✅ Charge types: rent, service charges, utilities, penalties
- ✅ Partial payments and credit
- ✅ Late fee rules
- ✅ Recording payments made by cash, bank or mobile money
- ✅ Receipts (in app and PDF)
- ✅ Arrears tracking

### ✅ 9. Tenant view
Deadline: Thu 7 Jan 2027 · Finished: Thu 17 Dec 2026 (5 working days early)
- ✅ Invoices and balance
- ✅ Receipts and payment history
- ✅ Lease and documents

### ✅ 10. Bulk onboarding
Deadline: Thu 14 Jan 2027 · Finished: Sat 19 Dec 2026 (9 working days early)
- ✅ Spreadsheet import (CSV and Excel) of tenants and opening balances
- ✅ Photo capture import with on-device text recognition
- ✅ Review screen: uncertain fields highlighted, nothing saved until confirmed

### ✅ 11. Notifications
Deadline: Fri 15 Jan 2027 · Finished: Sun 20 Dec 2026 (10 working days early)
- ✅ In-app notification inbox
- ✅ Push notifications (Firebase Cloud Messaging)
- ✅ Reminder rules: before due date, on due date, when late
- ✅ Building announcements
- ✅ Everyone involved in a change or transaction is notified (for example both the payer and the receiver)
- ✅ Delivery channels pluggable for SMS and WhatsApp later

### ✅ 12. Maintenance
Deadline: Fri 15 Jan 2027 · Finished: Tue 22 Dec 2026 (10 working days early)
- ✅ Repair requests with photos, category and urgency
- ✅ Assignment and status tracking
- ✅ Tenant confirmation and rating
- ✅ Costs recorded as building expenses

### ✅ 13. Staff and tasks
Deadline: Fri 8 Jan 2027 · Finished: Wed 23 Dec 2026 (5 working days early)
- ✅ Staff invitations and permissions
- ✅ Building assignments
- ✅ Task lists with photo proof

Managers' building assignments and finer staff permissions (such as accountants seeing money) stay in step 18.

### ✅ 14. Dashboard and reports
Deadline: Fri 15 Jan 2027 · Finished: Thu 24 Dec 2026 (10 working days early)
- ✅ Landlord dashboard: collected, expected, arrears, occupancy, items needing attention
- ✅ Building status grid
- ✅ Expense tracking
- ✅ Income and expenses report
- ✅ Owner statements (PDF)

### ✅ 15. Platform console
Deadline: Fri 22 Jan 2027 · Finished: Thu 24 Dec 2026 (15 working days early)

A separate web app for the platform owner and the platform team, with everything needed to run and maintain the platform.
- ✅ Platform staff accounts only, two-step sign-in, every action in the audit log
- ✅ Overview: sign-ups, organisations, buildings, units, active users and their growth
- ✅ Earnings: platform fees and subscriptions (filled once online payments exist) and rent recorded through the platform
- ✅ Errors and crashes from the server and the phones, recorded by our own backend (data stays in Rwanda), grouped and marked as resolved
- ✅ Performance: response times per endpoint, slow requests, database size
- ✅ Failures: refused sync changes, failed background jobs and notifications, backup status, server health
- ✅ App versions in use, with a minimum supported version that asks older apps to update
- ✅ Landlord approval queue (manual review; automatic identity checks stay in Later)
- ✅ Audit log viewer
- ✅ Support search (users, buildings, payments)

### ❌ 16. Hardening
Deadline: Fri 15 Jan 2027
- ❌ Tested on a low-end Android phone with poor and no connection
- ❌ Performance and app size checks
- ❌ Security review
- ❌ Accessibility review
- ❌ App store compliance features (privacy details, account deletion)
- ❌ Database-level organisation isolation (PostgreSQL row-level security)
- ❌ Encrypted database on the phone
- ❌ Sync while the app is closed (background sync)
- ❌ Generated API documentation

---

## Phase 2: Web app and business features

### ❌ 17. Web dashboard
Deadline: Fri 5 Feb 2027
- ❌ Flutter Web dashboard for landlords and agencies
- ❌ Bulk actions and exports
- ❌ Offline data layer on the web build

### ❌ 18. Organisations and teams
Deadline: Fri 12 Feb 2027
- ❌ Team management screens
- ❌ Roles and building assignments for team members

### ❌ 19. Commercial property
Deadline: Fri 5 Mar 2027
- ❌ Price per square metre
- ❌ Service charges split across tenants
- ❌ Repeating extra charges on each rent invoice (for example a monthly security fee), and invoices combining several charges
- ❌ VAT on commercial charges
- ❌ Commercial lease terms: multi-year, yearly increases, rent-free periods
- ❌ Company tenants with several users

### ❌ 20. Tax reports
Deadline: Fri 12 Mar 2027
- ❌ Annual rental income summary, configurable per country
- ❌ VAT reports

### ❌ 21. Owners abroad
Deadline: Fri 19 Mar 2027
- ❌ Statements in a second currency (rates entered by hand)

### ❌ 22. Utilities
Deadline: Fri 26 Mar 2027
- ❌ Meter readings with photos
- ❌ Splitting shared bills across units

### ❌ 23. Vendors
Deadline: Fri 9 Apr 2027
- ❌ Vendor accounts and verification (manual)
- ❌ Quotes and job approvals
- ❌ Ratings
- ❌ Preventive maintenance schedules

### ❌ 24. Visitor log
Deadline: Fri 16 Apr 2027
- ❌ Visitor records at the gate

---

## Phase 3: Listings marketplace

### ❌ 25. Listings
Deadline: Fri 30 Apr 2027
- ❌ Publish a vacant unit as a listing in one tap
- ❌ Public listing web pages that search engines can find

### ❌ 26. Browsing and search
Deadline: Fri 21 May 2027
- ❌ Browsing without an account
- ❌ Search and filters
- ❌ Map search (PostGIS)
- ❌ Saved searches and alerts

### ❌ 27. Contact and applications
Deadline: Fri 11 Jun 2027
- ❌ In-app chat
- ❌ Viewing bookings with reminders
- ❌ Applications with documents
- ❌ Move-in and move-out inspections

### ❌ 28. Trust and reviews
Deadline: Fri 25 Jun 2027
- ❌ Reviews in both directions
- ❌ Reporting and moderation
- ❌ Safety prompts

---

## Later (needs other parties)

These have no deadline yet. Each one gets a deadline when the outside party it depends on is confirmed.

### Payments and money
- ❌ Mobile money (MTN MoMo, Airtel Money) through an aggregator: "Pay now" for tenants
- ❌ Direct payouts to landlords
- ❌ Daily reconciliation against the payment provider
- ❌ Card payments, including international cards for owners abroad
- ❌ Bank payouts and direct bank connections
- ❌ Live exchange rates
- ❌ Subscriptions and featured listings purchase on the web

### Partner Agents
- ❌ Referral codes and attribution
- ❌ Commission calculated from rent paid online
- ❌ Earnings screen and payouts
- ❌ Agent listings with commission on signed leases

### Messaging and identity
- ❌ SMS provider (one-time codes, reminders, invitations)
- ❌ Email provider (one-time codes, receipts)
- ❌ WhatsApp messages
- ❌ Cloud text recognition for handwritten notebooks
- ❌ Automatic national ID checks (NIDA), with ID numbers stored encrypted
- ❌ Property ownership checks (land registry)

### Tax and utilities
- ❌ Electronic invoicing (EBM)
- ❌ Prepaid electricity tokens (Cash Power)

### Partnerships
- ❌ Rent guarantee and deposit cover (insurers)
- ❌ Monthly rent financing (lenders)

### Company, legal and launch
- ❌ Company registration (RDB) and D-U-N-S number
- ❌ Apple and Google developer accounts
- ❌ Web page to request account deletion without the app (required by Google Play before publishing)
- ❌ Terms of use and privacy policy (lawyer)
- ❌ Data protection registration (NCSA)
- ❌ Payment licensing review (BNR)
- ❌ Production hosting on Stretch Cloud
- ❌ Google Maps on a company Google Cloud account (map and address search), replacing the free development maps
- ❌ Landlord interviews and pilot
- ❌ App store publishing
- ❌ Launch marketing and influencer campaign
