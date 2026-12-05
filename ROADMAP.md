# Roadmap

Implementation roadmap for [App name]: property management first, then the web app, then the listings marketplace.

- ❌ Not done
- ✅ Implemented and checked

A step is marked ✅ only when all of its items are ✅.

**Working rules**
- Before a feature starts: briefing, research on the best way to build it, and an agreed approach.
- When a feature is finished and checked: it is announced as done, marked ✅ here with its finish date, and its status is updated in [docs/Product-Overview.docx](docs/Product-Overview.docx).
- Anything that needs an outside party is in [Later](#later-needs-other-parties) and is built behind replaceable connectors until then.

**Deadline rules**
- Every step has a deadline (end of the working day, Kigali time).
- When a step finishes before its deadline, every later deadline moves earlier by the same number of working days.
- When a step finishes after its deadline, every later deadline moves later by the same number of working days, and the cause is noted under the step.
- Holiday breaks stay fixed: deadlines move around them, never into them.

**Schedule assumptions**
- Start: Monday 7 December 2026. Full-time work, Monday to Friday.
- Each duration includes a buffer of about 15% for public holidays and surprises.
- Holiday breaks: 21 December 2026 to 1 January 2027, and 20 December 2027 to 31 December 2027.

Last updated: 5 December 2026 (design system templates, catalogue and screenshot tests added; step 2 money and sync decisions)

---

## Schedule

| Step | Duration | Deadline | Finished |
|---|---|---|---|
| ✅ 1. Walking skeleton | 1 week | Fri 11 Dec 2026 | Sat 5 Dec 2026 |
| ❌ 2. Groundwork that is costly to add later | 3 weeks | Fri 8 Jan 2027 | |
| ❌ 3. Design system | 2 weeks | Fri 22 Jan 2027 | |
| ❌ 4. Accounts and access | 2 weeks | Fri 5 Feb 2027 | |
| ❌ 5. Properties and units | 2 weeks | Fri 19 Feb 2027 | |
| ❌ 6. Tenants and leases | 3 weeks | Fri 12 Mar 2027 | |
| ❌ 7. Ledger | 2 weeks | Fri 26 Mar 2027 | |
| ❌ 8. Billing | 3 weeks | Fri 16 Apr 2027 | |
| ❌ 9. Tenant view | 1 week | Fri 23 Apr 2027 | |
| ❌ 10. Bulk onboarding | 2 weeks | Fri 7 May 2027 | |
| ❌ 11. Notifications | 2 weeks | Fri 21 May 2027 | |
| ❌ 12. Maintenance | 2 weeks | Fri 4 Jun 2027 | |
| ❌ 13. Staff and tasks | 1 week | Fri 11 Jun 2027 | |
| ❌ 14. Dashboard and reports | 2 weeks | Fri 25 Jun 2027 | |
| ❌ 15. Back-office | 1 week | Fri 2 Jul 2027 | |
| ❌ 16. Hardening | 2 weeks | Fri 16 Jul 2027 | |
| ❌ 17. Web dashboard | 3 weeks | Fri 6 Aug 2027 | |
| ❌ 18. Organisations and teams | 1 week | Fri 13 Aug 2027 | |
| ❌ 19. Commercial property | 3 weeks | Fri 3 Sep 2027 | |
| ❌ 20. Tax reports | 1 week | Fri 10 Sep 2027 | |
| ❌ 21. Owners abroad | 1 week | Fri 17 Sep 2027 | |
| ❌ 22. Utilities | 1 week | Fri 24 Sep 2027 | |
| ❌ 23. Vendors | 2 weeks | Fri 8 Oct 2027 | |
| ❌ 24. Visitor log | 1 week | Fri 15 Oct 2027 | |
| ❌ 25. Listings | 2 weeks | Fri 29 Oct 2027 | |
| ❌ 26. Browsing and search | 3 weeks | Fri 19 Nov 2027 | |
| ❌ 27. Contact and applications | 3 weeks | Fri 10 Dec 2027 | |
| ❌ 28. Trust and reviews | 2 weeks | Fri 7 Jan 2028 | |

Milestones: Phase 0 by Fri 22 Jan 2027 · Phase 1 by Fri 16 Jul 2027 · Phase 2 by Fri 15 Oct 2027 · Phase 3 by Fri 7 Jan 2028.

---

## Phase 0: Foundations

### ✅ 1. Walking skeleton
Deadline: Fri 11 Dec 2026 · Finished: Sat 5 Dec 2026 (5 working days early)
- ✅ Project structure for the Flutter app, Django backend and docs
- ✅ Django API with PostgreSQL and PostGIS running locally
- ✅ Flutter app with one screen reading data from the API end-to-end
- ✅ Automated tests running for backend and app
- ✅ Local checks (lint, format, tests) and scripts to run everything

### ❌ 2. Groundwork that is costly to add later
Deadline: Fri 8 Jan 2027
- ❌ Organisations and memberships (users, organisations, membership with role)
- ❌ Data scoped to the organisation in every query
- ❌ Country settings: currency, administrative areas, phone number format, languages
- ❌ Money stored exactly with up to 2 decimal places, always with its currency
- ❌ Audit log of sensitive actions
- ❌ API conventions: errors, pagination, idempotency keys
- ❌ Offline-first data layer in the app (local database, sync, conflict rules: the server wins for money)
- ❌ Change events recorded on sync for everyone involved in a change or transaction (delivered in step 11)
- ❌ Translations set up: English, French, Kinyarwanda

### ❌ 3. Design system
Deadline: Fri 22 Jan 2027

One shared UI layer for the phone and web apps: every portal is built from the same tokens, components and page templates, so a UI change is made in one place instead of on every screen.
- ❌ Colour tokens: Indigo & Amber, light and dark mode
- ❌ Typography: Plus Jakarta Sans, bundled in the app
- ❌ Core components: buttons, inputs, cards, badges, lists, dialogs, empty states
- ❌ Rent status styles: paid, partial, late, vacant
- ❌ Page templates (list, detail, form, dashboard, settings) that adapt to phone and web screen sizes
- ❌ Portal shells with their navigation for every portal (landlord and manager, tenant, staff, back-office); later portals reuse the same templates
- ❌ Catalogue screen (development builds only) showing every component and template in light and dark mode, in all three languages, at phone and web widths
- ❌ Screenshot tests for the templates, so an unintended UI change fails the checks

---

## Phase 1: Property management

### ❌ 4. Accounts and access
Deadline: Fri 5 Feb 2027
- ❌ Phone sign-up and login with one-time code (code in server log during development)
- ❌ Roles and role switching
- ❌ Profile and identity details stored encrypted
- ❌ Permissions per role
- ❌ Account deletion from inside the app

### ❌ 5. Properties and units
Deadline: Fri 19 Feb 2027
- ❌ Buildings, floors and units
- ❌ Unit types (residential and commercial) with their own fields
- ❌ Location: map pin (OpenStreetMap), landmark description, administrative area
- ❌ Photos, compressed automatically

### ❌ 6. Tenants and leases
Deadline: Fri 12 Mar 2027
- ❌ Tenant records and profiles
- ❌ Invite tenants by code or link
- ❌ Lease upload (PDF or photos)
- ❌ Key terms entered with help from on-device text recognition
- ❌ Tenant acknowledgment of the lease
- ❌ Deposit records
- ❌ Renewal and notice reminders

### ❌ 7. Ledger
Deadline: Fri 26 Mar 2027
- ❌ Double-entry entries enforced by the database
- ❌ Append-only: corrections by reversing entries
- ❌ Duplicate protection on every money event
- ❌ Balances per tenant, unit, building and owner

### ❌ 8. Billing
Deadline: Fri 16 Apr 2027
- ❌ Automatic invoices from leases (monthly, quarterly, several months upfront)
- ❌ Charge types: rent, service charges, utilities, penalties
- ❌ Partial payments and credit
- ❌ Late fee rules
- ❌ Recording payments made by cash, bank or mobile money
- ❌ Receipts (in app and PDF)
- ❌ Arrears tracking

### ❌ 9. Tenant view
Deadline: Fri 23 Apr 2027
- ❌ Invoices and balance
- ❌ Receipts and payment history
- ❌ Lease and documents

### ❌ 10. Bulk onboarding
Deadline: Fri 7 May 2027
- ❌ Spreadsheet import (CSV and Excel) of tenants and opening balances
- ❌ Photo capture import with on-device text recognition
- ❌ Review screen: uncertain fields highlighted, nothing saved until confirmed

### ❌ 11. Notifications
Deadline: Fri 21 May 2027
- ❌ In-app notification inbox
- ❌ Push notifications (Firebase Cloud Messaging)
- ❌ Reminder rules: before due date, on due date, when late
- ❌ Building announcements
- ❌ Everyone involved in a change or transaction is notified (for example both the payer and the receiver)
- ❌ Delivery channels pluggable for SMS and WhatsApp later

### ❌ 12. Maintenance
Deadline: Fri 4 Jun 2027
- ❌ Repair requests with photos, category and urgency
- ❌ Assignment and status tracking
- ❌ Tenant confirmation and rating
- ❌ Costs recorded as building expenses

### ❌ 13. Staff and tasks
Deadline: Fri 11 Jun 2027
- ❌ Staff invitations and permissions
- ❌ Building assignments
- ❌ Task lists with photo proof

### ❌ 14. Dashboard and reports
Deadline: Fri 25 Jun 2027
- ❌ Landlord dashboard: collected, expected, arrears, occupancy, items needing attention
- ❌ Building status grid
- ❌ Expense tracking
- ❌ Income and expenses report
- ❌ Owner statements (PDF)

### ❌ 15. Back-office
Deadline: Fri 2 Jul 2027
- ❌ Manual identity review queue
- ❌ Audit log viewer
- ❌ Support search (users, buildings, payments)

### ❌ 16. Hardening
Deadline: Fri 16 Jul 2027
- ❌ Tested on a low-end Android phone with poor and no connection
- ❌ Performance and app size checks
- ❌ Security review
- ❌ Accessibility review
- ❌ App store compliance features (privacy details, account deletion)

---

## Phase 2: Web app and business features

### ❌ 17. Web dashboard
Deadline: Fri 6 Aug 2027
- ❌ Flutter Web dashboard for landlords and agencies
- ❌ Bulk actions and exports

### ❌ 18. Organisations and teams
Deadline: Fri 13 Aug 2027
- ❌ Team management screens
- ❌ Roles and building assignments for team members

### ❌ 19. Commercial property
Deadline: Fri 3 Sep 2027
- ❌ Price per square metre
- ❌ Service charges split across tenants
- ❌ VAT on commercial charges
- ❌ Commercial lease terms: multi-year, yearly increases, rent-free periods
- ❌ Company tenants with several users

### ❌ 20. Tax reports
Deadline: Fri 10 Sep 2027
- ❌ Annual rental income summary, configurable per country
- ❌ VAT reports

### ❌ 21. Owners abroad
Deadline: Fri 17 Sep 2027
- ❌ Statements in a second currency (rates entered by hand)

### ❌ 22. Utilities
Deadline: Fri 24 Sep 2027
- ❌ Meter readings with photos
- ❌ Splitting shared bills across units

### ❌ 23. Vendors
Deadline: Fri 8 Oct 2027
- ❌ Vendor accounts and verification (manual)
- ❌ Quotes and job approvals
- ❌ Ratings
- ❌ Preventive maintenance schedules

### ❌ 24. Visitor log
Deadline: Fri 15 Oct 2027
- ❌ Visitor records at the gate

---

## Phase 3: Listings marketplace

### ❌ 25. Listings
Deadline: Fri 29 Oct 2027
- ❌ Publish a vacant unit as a listing in one tap
- ❌ Public listing web pages that search engines can find

### ❌ 26. Browsing and search
Deadline: Fri 19 Nov 2027
- ❌ Browsing without an account
- ❌ Search and filters
- ❌ Map search (PostGIS)
- ❌ Saved searches and alerts

### ❌ 27. Contact and applications
Deadline: Fri 10 Dec 2027
- ❌ In-app chat
- ❌ Viewing bookings with reminders
- ❌ Applications with documents
- ❌ Move-in and move-out inspections

### ❌ 28. Trust and reviews
Deadline: Fri 7 Jan 2028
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
- ❌ WhatsApp messages
- ❌ Cloud text recognition for handwritten notebooks
- ❌ Automatic national ID checks (NIDA)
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
- ❌ Terms of use and privacy policy (lawyer)
- ❌ Data protection registration (NCSA)
- ❌ Payment licensing review (BNR)
- ❌ Production hosting on Stretch Cloud
- ❌ Landlord interviews and pilot
- ❌ App store publishing
- ❌ Launch marketing and influencer campaign
