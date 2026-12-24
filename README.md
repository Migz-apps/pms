# [App name]

Property management and rentals, built for African cities. Mobile-first (Flutter) with a Django API.

- Roadmap and deadlines: [ROADMAP.md](ROADMAP.md)
- Product overview for investors and partners: [docs/Product-Overview.docx](docs/Product-Overview.docx)

## Repository layout

| Folder | Contents |
|---|---|
| `backend/` | Django API, back-office, and later the public listing pages |
| `app/` | Flutter app: Android (tested), iOS (same code, not built yet), web dashboard |
| `docs/` | Product and technical documents |
| `scripts/` | PowerShell scripts for setup, running, checks and merging |
| `.github/` | CI workflows, Dependabot, issue and PR templates |

## Prerequisites (Windows)

- Python 3.12 and [uv](https://docs.astral.sh/uv/)
- PostgreSQL 17 with PostGIS 3.5 (`psql` on PATH)
- Flutter 3.50 (stable) and the Android command-line tools (no emulator needed)
- gitleaks, pre-commit, GitHub CLI (`gh`)
- GNU gettext (`scoop install gettext`), to compile the backend's translations
- An Android phone with USB debugging enabled
- Git access to GitHub over SSH

## First-time setup

### 1. Database (run in `psql -U postgres -h localhost`)

```sql
CREATE ROLE pms WITH LOGIN CREATEDB;
\password pms
CREATE DATABASE template_postgis;
\c template_postgis
CREATE EXTENSION IF NOT EXISTS postgis;
\c postgres
ALTER DATABASE template_postgis WITH IS_TEMPLATE true;
CREATE DATABASE pms OWNER pms TEMPLATE template_postgis;
```

Installing PostGIS needs a superuser, so it is installed once in `template_postgis`.
The `pms` role clones it for the development database and for the temporary test database (`test_pms`), and is never a superuser.

### 2. Backend

```powershell
cd backend
uv sync
Copy-Item .env.example .env
uv run python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
notepad .env
```

Put the generated key and the `pms` database password in `.env`. It is git-ignored; never commit or share it.

Phone numbers and emails are stored encrypted. Generate the two encryption keys into `.env` (the values are never shown):

```powershell
$enc = uv run python -c "from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())"
$fp = uv run python -c "import secrets; print(secrets.token_urlsafe(32))"
Add-Content .env ""
Add-Content .env "FIELD_ENCRYPTION_KEYS=$enc"
Add-Content .env "FIELD_FINGERPRINT_KEY=$fp"
Remove-Variable enc, fp
```

Keep a copy of both keys outside this machine (a password manager): without them the stored phone numbers and emails cannot be read. Each environment (development, production) has its own keys.

Then create the tables, database functions and triggers, and load Rwanda's country settings:

```powershell
uv run python manage.py migrate
```

Run `migrate` again after pulling changes that add migrations. Some tables are enforced by the database itself (the audit log refuses edits and deletes; sync triggers track every change), so always change the schema through migrations, never by hand.

### 3. App

```powershell
cd app
flutter pub get
```

### 4. Git hooks

```powershell
scripts/setup-hooks.ps1
```

The hooks refuse commits and pushes to `main`, scan staged changes for secrets, check formatting and the 300-line limit.

## Daily commands

| Task | Command |
|---|---|
| Start the API | `scripts/run-backend.ps1` |
| Run the app on the USB-connected phone | `scripts/run-app.ps1` |
| Browse the design system catalogue (development only) | `flutter run -t lib/main_catalogue.dart` in `app/`, add `-d chrome` for the web |
| Run the platform console in Chrome (with the API running) | `flutter run -d chrome -t lib/main_console.dart` in `app/`, then open `http://localhost:5050` |
| Make the founding owner of the platform team (once) | `uv run python manage.py create_platform_owner --phone <number> --name "<name>"` in `backend/` (or `--email`); running it again for the same account resets its sign-in |
| Run every check CI runs | `scripts/check.ps1` |
| Merge a PR (only if all checks are green) | `scripts/merge-pr.ps1 -Number <PR number>` |
| See sign-in codes during development | They are printed in the `run-backend.ps1` window (`One-time code for +250******456: 123456`) |
| Approve landlords, or register one directly | Platform console, Landlord approvals |
| Issue the rent invoices now due, credits and late fees (daily in production) | `uv run python manage.py run_billing` in `backend/` |
| Send today's rent and lease reminders (daily at 09:00 in production) | `uv run python manage.py send_reminders` in `backend/` |
| Send the push notifications now due (every minute in production; `run-backend.ps1` keeps it running) | `uv run python manage.py send_notifications` in `backend/` |
| Delete notifications older than 12 months (daily in production) | `uv run python manage.py purge_notifications` in `backend/` |
| Keep today's platform figures for the console's growth charts (daily, late evening in production) | `uv run python manage.py record_daily_stats` in `backend/` |
| Count the app versions in use (weekly, Monday mornings in production) | `uv run python manage.py summarise_app_versions` in `backend/` |
| Delete old error, timing, job run and backup records (daily in production) | `uv run python manage.py purge_monitoring` in `backend/` |
| Record a database backup (called by the backup script, `--failed` when it failed) | `uv run python manage.py record_backup --size-bytes <bytes>` in `backend/` |

`run-app.ps1` uses `adb reverse` so the phone reaches the API at `127.0.0.1:8000` over the cable. Debug builds allow plain HTTP to localhost only; release builds are HTTPS-only.

### App navigation

Each portal (landlord and manager, tenant, staff) has a sidebar listing every page: its main pages, then the others, then Settings last. On phones the main pages are also in the bottom bar and the sidebar opens from the menu button; tablets show them in a side rail with the same menu button; large screens and the web keep the sidebar open (`app/lib/ui/core/shell/`). A bottom bar has 3 main pages, and a 4th only for a section that is urgent for that portal: tenants have Home, Payments and Inbox; landlords and managers Home, Tenants, Money and Inbox; staff My work (their tasks and repairs), Buildings and Inbox. News on a page reached only from the sidebar (such as Repairs or Tasks) shows as a count on that page in the sidebar and on the menu button. Settings is one page with everything about the person and the phone: account, notifications, language, appearance, sync, devices, roles, sign out and account deletion. When an account has several roles, the top of the sidebar switches between them; a role under another phone number or email belongs to another account, reached by signing out and in. Pages showing online data reload when pulled down.

### Maps, addresses, photos and lease documents

| What | How it works | Settings |
|---|---|---|
| Map in the app | MapLibre draws OpenFreeMap's map: no key, no account, no billing. Screens use only `LocationMap` and `GeoPoint`, so another provider (such as Google Maps) is one new engine in `app/lib/ui/core/ui/maps/`. | `--dart-define=MAP_PROVIDER=openfreemap` (default), `--dart-define=MAP_STYLE_URL=...` |
| "Find" an address or building name | The backend asks OpenStreetMap's search (Nominatim): one request a second for the whole app, answers kept 30 days, 30 searches per person an hour. Production with many users runs its own copy. | `ADDRESS_LOOKUP=nominatim` or `off`, `ADDRESS_LOOKUP_USER_AGENT` in `backend/.env` |
| "Open in Google Maps" | A plain Google Maps link to the coordinates or the address: no key, no cost. | none |
| Property photos (optional) | Uploaded online only, re-saved by the backend without their metadata (no GPS position), in two sizes, and served only to members of the organisation. Development keeps them in the git-ignored `backend/media/`. | `MEDIA_ROOT` in `backend/.env` |
| Lease documents (optional) | A PDF (up to 15 MB and 30 pages) or photos of the pages, uploaded online only. The backend checks each PDF with pypdf and refuses encrypted ones and ones with scripts or attachments, then stores the original unchanged; photos are re-saved without metadata. Files are served only to owners and managers, and to the lease's own tenant. | `MEDIA_ROOT` in `backend/.env` |
| "Read from a document" (lease terms) | Google ML Kit text recognition runs on the phone, with its Latin model inside the app (about 4 MB): no connection, no account, nothing sent anywhere. PDF pages are drawn with Android's own PDF renderer (pdfx). It only suggests the rent, deposit, dates, due day and notice; the landlord ticks what is right. Phone app only: the web console never loads it. | none |

Android builds compile SQLite from source, because the usual prebuilt download comes from github.com, which the development network blocks. `run-app.ps1` runs `scripts/get_sqlite.py` first: it downloads a pinned version from sqlite.org, checks its SHA3-256 hash and saves it in the git-ignored `app/third_party/sqlite/`. Windows test runs use Windows' built-in SQLite; CI uses the normal download.

### Money and the ledger

Every money event is recorded in the double-entry ledger (`backend/ledger/`), on the server only: deposits, invoices, credits and payments, each in the same database transaction as the record that caused it.

| Rule | How it is kept |
|---|---|
| Every transaction balances (debits equal credits) and has at least two lines | Checked by the database when the transaction commits |
| Nothing is changed or deleted | Database triggers refuse UPDATE, DELETE and TRUNCATE (tests that need to empty the tables set `pms.allow_ledger_truncate`) |
| A mistake is undone by a reversal: a new transaction, the exact opposite, dated the day it is made, at most once | Checked by the database; owners only, within 7 days of the record being made. After that, the platform team reverses it from the admin pages ("Deposit entries", "Invoices" or "Payments", superusers, with a reason) |
| A money event is never recorded twice | Each ledger transaction names the record that caused it (unique), and entries made offline keep the phone's own ID (unique) |
| Every money event is in the audit log | With its amount, its status (recorded or reversed) and its ledger transaction |

Balances (what tenants owe, deposits held) per tenant, unit, building or organisation: `GET /api/v1/balances?by=tenant|unit|building|organisation`, for owners and managers. Ledger pages in the admin are read only.

### Billing

Billing lives in `backend/billing/` and, on the phone, in `app/lib/ui/money/`. Invoices, payments, receipts and reversals are never changed or deleted (the database refuses it).

| What | How it works |
|---|---|
| Rent invoices | Issued by the server ahead of each due date (15 days for monthly rent, 30 quarterly, 45 half-yearly, 60 yearly), one per rent period, from the lease's billing start: its start date for a new lease, its next due day for one already running when it was recorded. Partial first and last periods are charged by day, rounded up to a whole franc (every amount billing works out is). Issued when a lease is saved and by the daily `run_billing` command, which can run any number of times |
| Ending a lease early | Rent already invoiced for the days after its last day is given back as a credit |
| Other charges | Service charges, utilities, other charges and what was owed before (opening balance, kept out of income) are added by owners and managers, also offline |
| Payments | Cash, bank or mobile money paid outside the app, recorded by owners and managers, also offline (the phone's ID keeps a payment from being recorded twice). Each pays the charges due first; money paid beyond them is the tenant's credit |
| Receipts | Made by the server with each payment, numbered per organisation and year (`RCT-2027-000001`). The PDF (`GET /api/v1/receipts/<id>/pdf`) is made with fpdf2 in the language the app asks for (`Accept-Language`) and says it is not an EBM tax invoice |
| What tenants see | Online only, in the tenant portal: Home (what is owed or late, the next charge, a lease to confirm), Payments (the charges still unpaid, oldest first, or the payments and settled charges, newest first, with receipts to open or share) and Lease (the terms with the late fee, and the deposit held). Served by `GET /api/v1/my-billing?organisation=<id>` and `GET /api/v1/my-receipts/<id>/pdf`, for the tenant's own leases only; a landlord's notes on payments and who recorded a record are never sent |
| Late fees | Only when a lease sets one: once per late charge after its grace days, a fixed amount or a percentage of what is unpaid (rounded up to a whole franc), added by `run_billing`. An owner waives one by reversing it |
| Same rules on the phone | The schedule and how payments are matched to charges are written twice (`backend/billing/schedule.py`, `allocation.py`; `app/lib/data/models/rent_schedule.dart`, `allocation.dart`) and both are tested with the cases in `backend/billing/tests/*_cases.json`: change both together |

In development nothing runs `run_billing` daily: run it after `migrate`, or edit a lease, to see the invoices now due.

### Bulk onboarding (importing tenants)

Owners and managers bring in the tenants they already have from Tenants, then Import tenants (`backend/imports/`; on the phone, `app/lib/ui/bulk_import/`). Online only.

| What | How it works |
|---|---|
| Reading a spreadsheet | On the phone: CSV (comma, semicolon or tab; UTF-8 or the Windows encoding older Excel saves with) and Excel `.xlsx` (the first sheet), with the app's own small readers (`csv_reader.dart`, `xlsx_reader.dart`, built on the `archive` and `xml` packages). Old `.xls` files are refused: save them as `.xlsx` or CSV. Up to 5 MB |
| Reading photos of a register | The same on-device text recognition as for leases (ML Kit, nothing sent anywhere). Words are put back into rows and columns from where they sit on the photo (`register_layout.dart`); values the phone was unsure of are marked. Printed registers read best; handwriting often reads poorly and is then typed during the review. The reader is a connector (`RegisterPhotoReader`), so a cloud reader for handwriting can replace it later without changing the screens |
| Matching the columns | Headings are recognised from one list of words in English, French and Kinyarwanda (`import_fields.dart`), never from fixed positions; the landlord confirms or changes each column, and the choices are remembered on the phone for the next document with the same headings |
| What a row makes | A building (found by name, or the one chosen for every row; a new one needs an address), a unit (found by name in its building, otherwise made), a tenant (a contact already used by another tenant is refused until the landlord links the row to that tenant), a lease, the deposit received (dated the lease start) and what was owed before (an opening balance, due on the import day unless the row says otherwise). Floors, late fees, payment history, credits and lease documents are not imported |
| Review | Nothing is saved until the landlord imports. `POST /api/v1/imports/check` runs the whole import in one transaction and cancels it, so it reports exactly what saving would do, row by row. Importing needs a check with nothing to fix and every unsure value confirmed |
| Saving | `POST /api/v1/imports` (with an `Idempotency-Key`) makes every record through the same services as by hand (audit, change events, ledger, rent invoices) in one transaction: all rows or none. The records reach phones through sync. Up to 100 rows per import (about a tenth of a second a row on the server); larger registers are imported in parts |

### Notifications

Notifications live in `backend/notifications/` and, on the phone, in `app/lib/ui/notifications/`. The server makes every notification and keeps the proof of its delivery; the phone only writes its text, in the app's language.

| What | How it works |
|---|---|
| Who is told | Changes already recorded as change events (payments, charges, reversals, deposits, leases, requests to join, landlord decisions, memberships) go through one rules file (`rules.py`): a lease's tenant and the organisation's owners and managers hear what concerns them, never about their own action. Rent invoices and late fees made by the server reach the tenant only; edits to properties and tenant records reach nobody; an import notifies nobody |
| Rent reminders | `send_reminders`, once a day: on the due date, then while something is late every 3 days for 30 days and weekly after that, one message per lease, never once it is paid. Each weekly reminder also tells the owners and managers, who also hear once when a tenant becomes late and when a lease's end or notice deadline comes near (the same lead days as the app's "Needs attention"). Running it twice sends nothing twice; a missed day is caught up |
| Inbox | Each person's notifications reach their phones through sync and read offline; read on one phone is read on all. The next pull confirms the phone received them. Kept 12 months |
| Pushes | `send_notifications` sends each new notification to the person's signed-in phones through Firebase Cloud Messaging (HTTP v1 API, addressed by the phone's Firebase installation ID), retrying up to 5 times. The push only says what kind of news it is ("Rent reminder"), in the person's language, never names, amounts or places: they pass through Google. Signing out of a phone stops its pushes |
| Permission | The first time a person reaches their portal, a card explains why before Android asks. While notifications or an essential category (all but announcements) are off, a banner on Home and the inbox offers to turn them on; Settings shows the state. Landlords see on a tenant's page when the tenant's phone has them off |
| Announcements | Owners and managers write to the tenants of one building or of all their buildings (`POST /api/v1/announcements`, online, with the number of people it reaches shown first). Tenants with the app and a running lease receive it; it is never edited afterwards |
| Offline changes not saved | When the server refuses an offline edit (someone changed the same field later), its author is told and sees what they typed, kept encrypted for 50 days, with "Apply again". Superusers see these in the admin pages ("Refused changes") |
| SMS and WhatsApp | Each notification is delivered per channel (`NotificationDelivery`): the inbox and pushes now; SMS and WhatsApp are added as channels once a provider exists |

Pushes need a Firebase project. In development, keep its two files outside the repo (they are secrets): the app reads `app/firebase.json` (git-ignored, made from the project's `google-services.json`; `run-app.ps1` passes it when present) and the backend reads the service account file named by `FCM_SERVICE_ACCOUNT_FILE`, with `PUSH_SENDER=fcm`, in `backend/.env`. Without them the app runs with its inbox only and the backend writes pushes to its log.

### Maintenance (repairs)

Repairs live in `backend/maintenance/`, their costs in `backend/expenses/`; on the phone, in `app/lib/ui/maintenance/` (members) and `app/lib/ui/tenant_portal/` (tenants).

| What | How it works |
|---|---|
| Reporting | Tenants report online, for the unit of their running lease (`/api/v1/my-repairs`); the lease links them to the repair. Owners, managers and staff report for any unit or a building's common areas, also offline. Each repair has a category, an urgency, a description and the tenant's access wishes |
| Steps | Reported, assigned, in progress, done, confirmed; "not fixed" sends it back to in progress; cancelled needs a reason. Who may do what is one table, written twice (`backend/maintenance/workflow.py`, `app/lib/data/models/repair.dart`): change both together. Owners and managers do everything; staff act on what they reported or were assigned; tenants add notes, cancel before work starts, then confirm (with an optional 1 to 5 rating and comment, once) or say it is not fixed |
| Assigning | To a member of the organisation, or to an outside worker by name and optional phone. The tenant sees the name only |
| Photos | Up to 5 of the problem and 5 of the work done, online only, re-saved without metadata like property photos |
| Who is told | Every step reaches the tenant, the person assigned, the reporter and the owners and managers (never the one who acted), in the inbox and as a push in the "Repairs" category. A landlord's repair news shows as a badge on the menu button and on Repairs in the sidebar. An offline step the server refuses (someone else moved the repair first) is told to its author |
| Costs | Owners and managers record what a repair cost, also offline. Each cost is an expense in the ledger (`repair_costs`), against the building and unit; a mistake is undone by a reversal, by the owner within 7 days, then by the platform team ("Expenses" in the admin pages). Places and leases with repairs cannot be deleted |

### Staff and tasks

The team lives in `backend/organisations/` (invitations, building assignments) and tasks in `backend/tasks/`; on the phone, in `app/lib/ui/staff/`, `app/lib/ui/tasks/` and `app/lib/ui/work/`.

| What | How it works |
|---|---|
| Invitations | Owners and managers invite by phone number (as typed) or email, as an owner (owners only), a manager or staff with a job (caretaker, security, cleaner, accountant, other) and the buildings they work in. An invitation lasts 7 days and can be cancelled; a new one for the same contact replaces it; 30 a day per organisation. The person answers on the welcome screen or in Settings after signing in with that phone number or email (`my-invitations`), which proves it is theirs. Creating one never says whether an account exists, and the audit log never keeps the contact. People only join through invitations: members are no longer added directly |
| Roles and jobs | Owner, manager and staff, as before (`organisations/roles.py`). A job title is shown on the team list only: every staff member has the same permissions. Finer permissions and managers' buildings come with step 18 |
| Staff buildings | Staff see only the buildings assigned to them (`organisations/buildings.py`): their floors, units, photos and tenants' names, the repairs there and the ones involving them, in sync and in the API; they report problems only there. Changing someone's buildings or role counts as a change to their membership: the next pull tells their phone to drop that organisation's data and pull everything again (`reset` in `sync/pull.py`) |
| Tasks | Owners and managers give a task (a title, details, a building or unit, the person, an optional due date, "photo needed"), also offline. Whoever it is given to marks it done, which needs a photo of the work when asked; owners and managers reopen or cancel it with a reason. Photos are online only, up to 5. Who may do what is one table, written twice (`backend/tasks/workflow.py`, `app/lib/data/models/task.dart`) and tested with `backend/tasks/tests/workflow_cases.json`: change both together. Staff see the tasks given to them now or before |
| Notifications | A "Tasks" category: the person given a task hears when it is given, changed, reopened or cancelled; who gave it and the owners and managers hear when it is done. `send_reminders` reminds the person on the due day, then once when it becomes overdue (also who gave it), catching up missed days for a week |
| Pages | Staff: My work (their tasks and repairs, open first), Buildings, Inbox. Owners and managers: Tasks and Staff (the team, invitations, each person's role, job and buildings) in the sidebar |

### Dashboard, expenses and reports

The landlord's Home lives in `app/lib/ui/dashboard/`, expenses in `backend/expenses/` and `app/lib/ui/expenses/`, reports in `backend/reports/` and `app/lib/ui/reports/`. Owners and managers only.

| What | How it works |
|---|---|
| Home | Worked out on the phone from the synced records, so it shows offline (`app/lib/data/models/dashboard.dart`): this month's charges (opening balances left out) and how much of them is paid, all money received this month, what is late, and the units let. "Needs attention": late rent, repairs nobody is assigned to (most urgent first), overdue tasks, leases ending and notice deadlines, then requests to join (online). Each building shows its units by status and opens its grid |
| Building grid | The units section of a building: one tile per unit with its tenant and badge (paid, partly paid, late, vacant, or "Let" with nothing due). Staff see let or vacant only |
| Expenses | A category (repairs, staff wages, cleaning, security, utilities, insurance, taxes and fees, other), each its own ledger account, for one building, one unit or every building. Recorded offline-first, undone by a reversal like repair costs. Up to 5 receipt photos each, online only, re-saved without metadata. The Money page shows what was paid out this month and leads to Expenses |
| Income and expenses report | `GET /api/v1/reports/income-expenses?from=&to=[&building=]` (up to a year), summed from the ledger: charges by kind on the day they were issued, less credits and reversals; deposit deductions kept count as income, deposits and opening balances never do; money received from tenants; money paid out by category; the net. One building leaves out the costs of every building |
| Statement | `GET /api/v1/reports/statement?...` with the same choice: a PDF (fpdf2, A4, in the language the app asks for) with each lease's owed at the start, invoiced, paid and owed at the end, the deposits held, the income and expenses and the list of money paid out. The Reports page opens or shares it |

### Platform console

The platform team's web app, in English only: `app/lib/console/`, `app/lib/ui/console/` and `app/lib/data/services/console_*.dart`; on the server, `backend/console/` (the team, sign-in and the pages) and `backend/monitoring/` (what the platform records about itself).

| What | How it works |
|---|---|
| Who gets in | Platform team accounts only, owners and support, kept apart from landlords, tenants and staff (such an account cannot join an organisation, and an account in one cannot join the team). The founding owner, made by `create_platform_owner`, is the only one who adds, changes and removes members; others see the team |
| Signing in | The phone number or email with the password, then the code sent to that same phone or email. A new member (or one whose sign-in was reset) proves the phone or email with a code and chooses a password of 12 characters or more. Five wrong passwords make the account wait 15 minutes. The session is a cookie the page cannot read (HttpOnly, SameSite=Strict, with a CSRF token on every change); it ends after 30 minutes unused and 12 hours after signing in. Phone tokens never reach the console's API |
| The Django admin | Its own sign-in page is switched off and sends people to the console: a session from the console's two steps is the only way in, for the founding owner, and it ends after 12 hours there too |
| Pages | Overview (figures now and 12 months of growth), Earnings (rent recorded; platform fees start with online payments), Errors, Performance, Failures, App versions, Landlord approvals, Support search (people, buildings, payments and charges, with owners reversing money records after the landlord's 7 days), Audit log, Team, Settings. Every action is in the audit log, and so are support searches (their kind, never the words) and each contact shown in full |
| Errors and crashes | Server errors logged with their exception are written over a second database connection (`DATABASES["monitoring"]`), so the record survives the rollback of what failed; the phone app and the console send theirs to `POST /api/v1/app-errors`, kept on the device until a connection allows (at most 20). Grouped by kind and place in our code, open until resolved, open again if they come back. Phone numbers and emails are removed before anything is stored; request bodies never are |
| Performance and failures | Every API request adds to its endpoint's hourly totals (with time bands for the 50th and 95th percentiles); requests of a second or more are kept with their request ID. Each scheduled command records its runs, so a failed or late job shows; backups are reported by the backup script (`record_backup`); disk, memory, load and uptime are read from the server when the page opens |
| App versions | The phone app tells its version when it changes and at least weekly, never with every request; `summarise_app_versions` counts the versions in use each week. Owners set the oldest build allowed per platform (never above the newest one in use): older apps get `426 app_update_required` and show only "Update the app", keeping what was changed offline until they are updated |
| Kept for | Errors, timings and job runs 90 days (open errors stay), slow requests 30 days (`purge_monitoring`); the audit log for ever |
| Development | `app/web_dev_config.yaml` serves the console on `http://localhost:5050` and passes `/api/`, `/admin/` and `/static/` on to the backend, so the session cookie stays on one address. Should the backend refuse the console's address, add `DJANGO_CSRF_TRUSTED_ORIGINS=http://localhost:5050` to `backend/.env`. Tests switch recording off (`MONITORING_ENABLED`), except the monitoring tests |

### Generated code and translations

| Change | Then run (in `app/` or `backend/`) |
|---|---|
| App texts (`app/lib/l10n/*.arb`) | `flutter gen-l10n` (also runs on `flutter pub get`) |
| Phone database tables (`app/lib/data/local/tables.dart`) | `dart run build_runner build` |
| Backend messages (`_("...")` in Python) | `uv run python manage.py makemessages -l fr -l rw --ignore=.venv --ignore="*/tests/*" --ignore="*/migrations/*" --no-location`, translate the `.po` files, then `uv run python manage.py compilemessages --ignore=.venv` |
| An intended change to how the UI looks | `flutter test --update-goldens --tags golden`, then review the changed screenshots in `app/test/ui/core/goldens/ci/` |
| Product overview (`docs/product_overview/`) | `uv run --with python-docx python docs/build_product_overview.py docs/Product-Overview.docx` (from the repo root) |

Generated files are committed, so CI and other machines do not need the generators. They are exempt from the 300-line limit and from analysis.

## Working rules

- `main` only changes through pull requests. One branch and one PR per roadmap step or issue, for example `feat/walking-skeleton`.
- `scripts/check.ps1` must pass locally before a branch is pushed.
- Merge with `scripts/merge-pr.ps1`, never with the GitHub merge button: GitHub Free cannot enforce "green CI before merge" on a private repo, so the script does.
- Squash merge only; the PR title becomes the single commit message on `main`. Branches are deleted after merge.
- No code file may exceed 300 lines (generated code excepted).
- Problems found outside the current task become a GitHub issue, not a change in the current PR.
- No iOS builds: the app is tested on Android, and iOS is assumed to behave the same.

## Continuous integration

| Workflow | Runs when | Checks |
|---|---|---|
| `backend` | `backend/` changes | ruff lint and format, pip-audit, pytest against PostGIS |
| `app` | `app/` changes | dart format, flutter analyze, flutter test, the platform console's web build |
| `repo-checks` | every PR | gitleaks secret scan, 300-line limit |

CI runs on pull requests only, on Linux, with caching and cancellation of superseded runs, to stay within the free plan's minutes. Dependabot opens grouped weekly updates for Python, Dart and GitHub Actions. Django is kept on its LTS line (5.2): Dependabot proposes its patch releases but not new major versions, so moving to the next LTS is a planned change.

## GitHub setup (one time)

```powershell
scripts/github-setup.ps1
gh auth refresh -s project
scripts/github-project.ps1
```

`github-setup.ps1` sets squash-only merging and branch deletion, creates the labels and phase milestones, and opens one issue per ROADMAP.md step. `github-project.ps1` creates the roadmap project board with a Deadline field.
