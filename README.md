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

Then apply Django's built-in migrations to the development database:

```powershell
uv run python manage.py migrate
```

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
| Run every check CI runs | `scripts/check.ps1` |
| Merge a PR (only if all checks are green) | `scripts/merge-pr.ps1 -Number <PR number>` |

`run-app.ps1` uses `adb reverse` so the phone reaches the API at `127.0.0.1:8000` over the cable. Debug builds allow plain HTTP to localhost only; release builds are HTTPS-only.

## Working rules

- `main` only changes through pull requests. One branch and one PR per roadmap step or issue, for example `feat/walking-skeleton`.
- `scripts/check.ps1` must pass locally before a branch is pushed.
- Merge with `scripts/merge-pr.ps1`, never with the GitHub merge button: GitHub Free cannot enforce "green CI before merge" on a private repo, so the script does.
- Squash merge only; the PR title becomes the single commit message on `main`. Branches are deleted after merge.
- No code file may exceed 300 lines.
- Problems found outside the current task become a GitHub issue, not a change in the current PR.
- No iOS builds: the app is tested on Android, and iOS is assumed to behave the same.

## Continuous integration

| Workflow | Runs when | Checks |
|---|---|---|
| `backend` | `backend/` changes | ruff lint and format, pip-audit, pytest against PostGIS |
| `app` | `app/` changes | dart format, flutter analyze, flutter test |
| `repo-checks` | every PR | gitleaks secret scan, 300-line limit |

CI runs on pull requests only, on Linux, with caching and cancellation of superseded runs, to stay within the free plan's minutes. Dependabot opens grouped weekly updates for Python, Dart and GitHub Actions.

## GitHub setup (one time)

```powershell
scripts/github-setup.ps1
gh auth refresh -s project
scripts/github-project.ps1
```

`github-setup.ps1` sets squash-only merging and branch deletion, creates the labels and phase milestones, and opens one issue per ROADMAP.md step. `github-project.ps1` creates the roadmap project board with a Deadline field.
